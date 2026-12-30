"""Offline checks for migration list extraction and checked-in SQL snapshots."""
import hashlib
import json
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest

HERE = Path(__file__).resolve().parent
DOCS = HERE.parents[1] / "docs" / "sql"
NAME = "20300101000000_fixture"
SQL = b"SELECT 1;\n"


class MigrationFixtureTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.scripts = self.root / "scripts"
        self.scripts.mkdir()
        self.migration = self.root / "prisma" / "migrations" / NAME / "migration.sql"
        self.migration.parent.mkdir(parents=True)
        self.migration.write_bytes(SQL)
        self.git("init", "--quiet", "--template=")
        self.git("-c", "user.name=Fixture", "-c", "user.email=fixture@example.invalid",
                 "-c", "commit.gpgSign=false", "-c", "core.hooksPath=/dev/null",
                 "commit", "--allow-empty", "--quiet", "-m", "Synthetic fixture")

    def git(self, *args):
        return subprocess.check_output(["git", *args], cwd=self.root, text=True).strip()

    def extract(self, restored):
        code = f'''
throw new Error("This fixture must only be parsed");
const TARGET_MIGRATION = "{NAME}";
const TARGET_SUPABASE_HISTORY_NAMES = ["example"];
const RECONCILE_MIGRATIONS = ["{NAME}"];
const APPROVED_DEPLOY_MIGRATIONS = new Set(["{NAME}"]);
'''
        if restored:
            code += '// const KNOWN_PRODUCTION_ONLY_MIGRATIONS = ["ignored"];'
            (self.scripts / "restored-production-migrations.mjs").write_text(
                f'export const restoredMigrations = Object.freeze(["{NAME}"]);')
        else:
            code += f'const KNOWN_PRODUCTION_ONLY_MIGRATIONS = ["{NAME}"];'
        (self.scripts / "reconcile-production-migrations.mjs").write_text(code)
        out = self.root / "lists.json"
        result = subprocess.run([sys.executable, HERE / "extract_lists.py", self.root, out],
                                capture_output=True, text=True)
        return result, out

    def test_both_ledger_formats(self):
        for restored in (False, True):
            with self.subTest(restored=restored):
                result, out = self.extract(restored)
                self.assertEqual(result.returncode, 0, result.stderr)
                data = json.loads(out.read_text())
                self.assertEqual(data["source_sha"], self.git("rev-parse", "HEAD"))
                self.assertEqual(data["target"], NAME)
                self.assertEqual(data["target_history_names"], ["example"])
                for key in ("repo", "approved", "reconcile"):
                    self.assertEqual(data[key], [NAME])
                self.assertEqual(data["prod_only"], [] if restored else [NAME])
                key = "prod_only_repo_sha256"
                if restored:
                    self.assertEqual(data["gate"], "restored")
                    self.assertEqual(data["restored"], [NAME])
                    key = "restored_repo_sha256"
                self.assertEqual(data[key], {NAME: hashlib.sha256(SQL).hexdigest()})

    def test_missing_restored_migration_fails(self):
        self.migration.unlink()
        result, out = self.extract(True)
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("a restored migration has no folder", result.stderr)
        self.assertFalse(out.exists())


class SnapshotTests(unittest.TestCase):
    def test_regenerated_sql(self):
        with tempfile.TemporaryDirectory() as tmp:
            audit = Path(tmp) / "tools" / HERE.name
            generated = Path(tmp) / "docs" / "sql"
            generated.mkdir(parents=True)
            for folder in ("expected", "expected_p1a"):
                shutil.copytree(HERE / folder, audit / folder)
            for script in ("gen_audit.py", "gen_p1a_checks.py"):
                shutil.copyfile(HERE / script, audit / script)
                subprocess.run([sys.executable, audit / script], check=True)
            subprocess.run([sys.executable, audit / "gen_p1a_checks.py", "lists_after_pr594",
                            "p1a_preflight_readonly_after_pr594.sql"], check=True)
            self.assertEqual(len(list(generated.glob("*.sql"))), 4)
            for path in generated.glob("*.sql"):
                with self.subTest(file=path.name):
                    self.assertEqual(path.read_bytes(), (DOCS / path.name).read_bytes())


if __name__ == "__main__":
    unittest.main()

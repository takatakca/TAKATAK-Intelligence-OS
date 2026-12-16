#!/usr/bin/env python3
"""Build the migration lists used by gen_p1a_checks.py from a takatak-v1 checkout.

Usage: extract_lists.py CHECKOUT_DIR OUT.json [SOURCE_REF]

Reads scripts/reconcile-production-migrations.mjs (TARGET_MIGRATION,
TARGET_SUPABASE_HISTORY_NAMES, RECONCILE_MIGRATIONS, APPROVED_DEPLOY_MIGRATIONS and,
before takatak-v1 PR #575/#594, KNOWN_PRODUCTION_ONLY_MIGRATIONS), the restored list in
scripts/restored-production-migrations.mjs when it exists, and the folders of
prisma/migrations. The gate is "prod_only" when KNOWN_PRODUCTION_ONLY_MIGRATIONS exists,
"restored" otherwise. Nothing is executed from the checkout: the JavaScript is only parsed.
Prepared by Taktak, 2026-12-16.
"""
import hashlib, json, os, re, subprocess, sys

root, out = sys.argv[1], sys.argv[2]
source_ref = sys.argv[3] if len(sys.argv) > 3 else None
script = open(os.path.join(root, "scripts", "reconcile-production-migrations.mjs"), encoding="utf-8").read()
# drop // comments so commented-out names are not picked up
code = "\n".join(re.sub(r"//.*$", "", line) for line in script.splitlines())


def block(name):
    m = re.search(r"const\s+" + name + r"\s*=\s*(?:new Set\(\s*)?\[(.*?)\]", code, re.S)
    return re.findall(r'"([^"]+)"', m.group(1)) if m else None


target = re.search(r'const\s+TARGET_MIGRATION\s*=\s*"([^"]+)"', code).group(1)
mig = os.path.join(root, "prisma", "migrations")
repo = sorted(d for d in os.listdir(mig) if os.path.isfile(os.path.join(mig, d, "migration.sql")))
sha = lambda n: hashlib.sha256(open(os.path.join(mig, n, "migration.sql"), "rb").read()).hexdigest()
prod_only = block("KNOWN_PRODUCTION_ONLY_MIGRATIONS")
lists = {
    "target": target,
    "target_history_names": sorted(block("TARGET_SUPABASE_HISTORY_NAMES")),
    "reconcile": block("RECONCILE_MIGRATIONS"),
    "approved": block("APPROVED_DEPLOY_MIGRATIONS"),
    "repo": repo,
    "source_sha": subprocess.run(["git", "rev-parse", "HEAD"], cwd=root, capture_output=True, text=True, check=True).stdout.strip(),
}
if source_ref:
    lists["source_ref"] = source_ref
if prod_only is not None:
    lists["prod_only"] = prod_only
    lists["prod_only_repo_sha256"] = {n: sha(n) for n in prod_only if n in repo}
else:
    restored_src = open(os.path.join(root, "scripts", "restored-production-migrations.mjs"), encoding="utf-8").read()
    restored_code = "\n".join(re.sub(r"//.*$", "", line) for line in restored_src.splitlines())
    m = re.search(r"restoredMigrations\s*=\s*(?:Object\.freeze\(\s*)?\[(.*?)\]", restored_code, re.S)
    restored = re.findall(r'"([^"]+)"', m.group(1))
    assert all(n in repo for n in restored), "a restored migration has no folder"
    lists.update(gate="restored", prod_only=[], restored=restored, restored_repo_sha256={n: sha(n) for n in restored})
for key in ("reconcile", "approved"):
    assert lists[key], f"{key} list not found in the reconcile script"
json.dump(lists, open(out, "w"), indent=1)
print(f"{out}: gate={lists.get('gate', 'prod_only')} source={lists['source_sha'][:8]} repo={len(repo)} "
      f"approved={len(lists['approved'])} reconcile={len(lists['reconcile'])} "
      f"{'restored' if 'restored' in lists else 'prod_only'}={len(lists.get('restored', lists['prod_only']))}")

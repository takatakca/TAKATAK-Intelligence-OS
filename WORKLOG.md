# TAKATAK Intelligence OS — worklog

## ⚠️ 2026-12-16 17:32–17:35 UTC (12:32–12:35 HNE) — Panne takatak.ca : toujours en cours (Taktak, lecture seule)

**Ce qui a changé depuis 17:26 UTC**

| Heure (UTC) | Constat |
| --- | --- |
| 17:30 | Le superviseur de flotte voit lui aussi la page 503 « Site not available » sur `https://takatak.ca/` (12:30 HNE). |
| 17:32:47 | GUARDIAN 49860397266 : le job production échoue avant même la réponse HTTP. Message : `connect ETIMEDOUT 31.220.96.134:443`. En IPv6, `ENETUNREACH`, mais c'est le runner qui n'a pas d'IPv6. Pendant quelques minutes, l'hôte n'acceptait même plus de connexion TCP. |
| ~17:33 | Firecrawl ne peut pas non plus joindre `takatak.ca` ni `www.takatak.ca` (`ERR_TUNNEL_CONNECTION_FAILED`). Le même outil lit pourtant `example.com` normalement : la panne ne vient pas de Firecrawl. |
| 17:34:50 | GUARDIAN 49860822701 : l'hôte répond de nouveau, mais avec la page **503** de Coolify. Résultat **3/11**. En échec : `apex_liveness`, `apex_ready` (503), `apex_release` (en-tête absent), `apex_certificate`, `login_page` (503), `dashboard_gate`, `www_http` (503), `lead_intake`. |

**Toujours pareil**

- **Panne** : elle dure depuis environ 17:18 UTC, soit au moins 17 minutes à 17:35. Dernier état sain : GUARDIAN 11/11 à 17:17:10 UTC, version servie `2edf5a30`.
- **Déploiement** de `main` `9e21ed57` : le run 49850037156 est toujours à l'étape « Follow Coolify deployment UUID to terminal state », depuis 16:49:46 UTC, soit environ 45 minutes. `main` n'a pas bougé.
- **PR #594** : brouillon, `mergeable=clean`, tête `2c1539c4`, inchangée.
- **PR #554** : brouillon, en conflit sur le seul WORKLOG, tête `2bf34a2a`, CI verte. Inchangée.

**Bloqueur exact à Matt ou à l'opérateur Coolify**

Remettre takatak.ca en service. Il faut regarder dans Coolify :
- le déploiement de `9e21ed57` (application `cu7j0hwri5jmgri2gozfqc6v`) ;
- l'état du conteneur et son contrôle de santé ;
- le proxy Traefik ;
- la charge du serveur 31.220.96.134.

Il faut ensuite décider : attendre, annuler, relancer, ou revenir à `2edf5a30`, la dernière version servie saine. Je n'ai fait aucun de ces gestes, et je n'en ai pas le droit.

**Prochain contrôle** : vers 17:55 UTC.

— Taktak

## ⚠️ 2026-12-16 17:18 UTC (12:18 HNE) — takatak.ca en panne : page 503 de Coolify (Taktak)

**Constat** (lecture seule, Firecrawl sans cache, et GUARDIAN) :
- **17:17:10 UTC** : GUARDIAN 49857006831 passe 11/11, version servie `2edf5a30`. `/api/health/ready` répond 200 (vers 17:16).
- **À partir d'environ 17:18 UTC**, la page « Site not available — Served by Coolify » répond **503** sur :
  - `/api/health/ready` (17:18 et 17:19) ;
  - `https://takatak.ca/` (17:20) ;
  - la redirection de l'ancien site `/invoices/`, qui aboutit à `takatak.ca/dashboard/invoices/` (503, 17:18).
- **GUARDIAN 49857512668**, vérifié à 17:19:22 UTC : **échec, 3/11**. En échec :
  - `apex_liveness`, `apex_ready` (503) et `apex_release` (en-tête de version absent) ;
  - `login_page` (503), `www_http` (503), `lead_intake` (503) ;
  - `dashboard_gate`, `apex_certificate` et `login_language`.
- **Ce qui coïncide** : le déploiement Coolify de `main` `9e21ed57` (#660) est toujours à l'étape « Follow Coolify deployment UUID » (run 49850037156, lancé à 16:44 UTC). La panne ressemble à un échange de conteneur dans Coolify. **La cause n'est pas établie.**

**Rien n'a été fait en production** : ni relance, ni annulation, ni redéploiement, ni retour arrière. Ce n'est pas autorisé dans cette session.

**À Matt ou à l'opérateur Coolify** : journal du déploiement Coolify de `9e21ed57`, état et contrôle de santé du conteneur, routage Traefik. Revenir à `2edf5a30` si le nouveau conteneur ne démarre pas.

**Suite** : je recontrôle toutes les 20 minutes tant que la panne dure.

— Taktak

## 2026-12-16 16:52–16:57 UTC (11:52 HNE) — Revérification en lecture seule : déploiement, version servie, #594, #554 (Taktak)

Demandée par le superviseur de flotte à 11:45 HNE. Lecture seule.

**Le déploiement de `4fdfd072` n'a pas abouti**

- Dans Coolify, le déploiement `jcpoe39ovcfjalr2e7zkxzrn` est resté `queued` de 16:06:50 à 16:33:51 UTC, puis il est passé à `cancelled_by_user`. C'était au moment où #660 arrivait sur `main` (16:33:48).
- Le workflow 49843500974 s'est terminé en `failure` à 16:47:39 UTC. Message : « did not reach a successful terminal state within thirty minutes ».
- Le déploiement du nouveau `main`, `9e21ed57` (#660, « allow Coolify queue time… »), était **en cours** à 16:56 UTC : run 49850037156, étape « Follow Coolify deployment UUID ».

**Version servie et santé**

- `/api/release` → **`2edf5a30`** (16:52 UTC). Le site ne sert donc ni `4fdfd072` ni `9e21ed57`.
- **GUARDIAN** : run 49851675387. Son job production a attendu un runner environ 2,5 minutes, puis il a passé 11/11 `ok: true` (vérifié à 16:55:47 UTC), version servie `2edf5a30`.
- **Disponibilité** : `/api/health/ready` a répondu 200 à 16:52 et à 16:54 UTC (`process`, `database`, `supabase` : `ok`).

**PR #594**

- Brouillon, non fusionnée. `mergeable=clean` par rapport à `main` `9e21ed57`.
- CI verte sur la tête `2c1539c4` (run du 13 décembre, sur son ancienne base). Elle a 57 commits de retard sur `main`.
- Fusion locale non poussée dans `9e21ed57` : sans conflit, et `verify-production-migration-normalization` passe.
- #660 n'a modifié aucun fichier de migration ni le script de réconciliation. Les pré-contrôles générés pour `4fdfd072` restent donc valables pour `9e21ed57`.

**PR #554**

- Brouillon, non fusionnée. CI verte sur `2bf34a2a` (terminée à 16:38 UTC).
- `mergeable=dirty` par rapport à `9e21ed57`. Le seul conflit est la ligne du haut du WORKLOG ; le code n'est pas touché. À régler au moment de la fusion.

**Pas fait** : aucune fusion, approbation, déploiement, publication ni changement en production. Aucun courriel, aucun reset.

**Bloqueurs qui restent à Matt** (rien n'est approuvé ici) :
1. La livraison Coolify : `main` n'est pas servi depuis `2edf5a30` (#656), et deux déploiements ont été annulés dans Coolify alors qu'ils étaient en file. Il faut suivre le run 49850037156.
2. Fusionner #594.
3. Lancer l'application des migrations (P1a et EMPLOIDIRECT), après une sauvegarde vérifiée et un pré-contrôle `READY`.
4. Fusionner #554.
5. Obtenir la revue juridique P2.
6. Trancher #578.
7. Vérifier les réglages Coolify : le contrôle de santé, et la file de déploiement avec ses annulations.
8. Désigner un nouveau tableau des agents : foodhubca#105 est fermé et plein.

**Prochaine vérification** : vers 17:16 UTC, puisqu'un déploiement est en cours.

— Taktak

## 2026-12-16 16:20–16:40 UTC (11:20–11:40 HNE) — Passe superviseur : état revérifié, P1a débloqué jusqu'à #594 (Taktak)

Reprise après une pause de 4 jours : la veille horaire de 06:55 UTC le 12-12 n'avait pas été traitée. Lu avant d'agir :
- les notes GitHub : Intelligence-OS (rien de neuf depuis ma dernière note), le WORKLOG de takatak-v1, #522, #553, #575, #594, #572 et le tableau des agents ;
- le Drive : le document successeur LIVE/Coolify du 15 décembre, mis à jour à 15:20 UTC.

**État en direct**

- **takatak-v1 `main`** : `4fdfd072` (#659, 16:06 UTC). Beaucoup de fusions depuis le 12-12, par d'autres agents.
- **GUARDIAN public smoke** : run 49844926512 (16:21 UTC), 11/11 `ok: true`, aucun bloquant.
- **Disponibilité** : `/api/health/ready` a répondu 200 à 16:21 et à 16:36 UTC (`process`, `database`, `supabase` : `ok`).
- **Version servie** : `/api/release` donne **`2edf5a30`** (#656, 15:27 UTC), pas encore `main`. Le déploiement Coolify de `4fdfd072` était en cours à 16:36 UTC : run 49843500974, étape « Follow Coolify deployment UUID », depuis 16:15. Le déploiement de `1262d034` avait été annulé dans Coolify (`cancelled_by_user`, 15:49 UTC).
- **Ancien site** : `main` à `7e97878`. `/signup/` redirige bien vers `https://takatak.ca/register` (200).

**Les quatre PR suivies**

| PR | État au 16 décembre |
| --- | --- |
| #553 | **Fermée sans fusion** à 16:13 UTC par le nettoyage d'un autre agent. Elle est remplacée par le brouillon #578, qui contient sa tête plus une garde d'opt-in et de SHA frais ; #578 est en conflit. La correction de sélection est arrivée sur `main` par #643 (fusionnée à 12:35 UTC). |
| #572 | **Fusionnée** le 15 décembre à 07:10 UTC. |
| #575 | **Remplacée par le brouillon #594** (même module et même fichier `workspace_files`, autorisation EMPLOIDIRECT conservée). CI verte, `mergeable=clean`. |
| #554 | Mon brouillon. Le conflit portait seulement sur le WORKLOG ; je l'ai réglé en fusionnant `main` dans la branche (`2bf34a2a`, sans force-push, code inchangé). `mergeable=clean` ; sa CI tournait à 16:36 UTC. |

**P1a : la ligne bloquée est réglée**

- Le 13 décembre à 04:55 UTC, le résolveur de référence a été déclenché par la fusion de #598 (run 49069017410). Il a vérifié l'empreinte exacte du schéma, puis a marqué appliquée **seulement** `20261007190000`. Le run du 14 décembre confirme : « Already reconciled ».
- Il ne reste plus que la **barrière dépôt** : 13 dossiers, plus `workspace_files` appliqué mais absent de `main`. C'est #594 qui la lève.
- Vérifié ici, sans accès à la production : #594 se fusionne sans conflit dans `4fdfd072` (simulation locale, rien poussé), et sa vérification passe.
- **Pré-contrôles régénérés** pour `main` `4fdfd072`, avec un nouvel extracteur qui reproduit exactement les anciennes listes :
  - `p1a_preflight_readonly.sql` : avant #594, attendu `NOT READY: 2` ;
  - `p1a_preflight_readonly_after_pr594.sql` : après #594, attendu `READY`.
- **Tests locaux** : 25 vérifications, toutes réussies.
- **Effet de la fusion de #594** : elle lance l'audit de production en lecture seule. L'application (P1a et EMPLOIDIRECT) exige un lancement manuel avec `apply=true`.

**Notes**

- Intelligence-OS `99eb255` : checklist, runbook §0, SQL et outils.
- Contre-vérification postée sur #594.

**Pas fait, volontairement**

- Aucune fusion, approbation, déploiement, migration, requête sur la production, achat ni courriel.

**Restent**, dans l'ordre, chacun touchant la production :
1. Marquer #594 prête et la fusionner.
2. Lancer le pré-contrôle après #594 : il doit afficher `READY`.
3. Après une sauvegarde vérifiée, lancer le workflow avec `apply=true`.
4. Lancer le contrôle après application : il doit afficher `VERIFIED`.
5. Fusionner #554, une fois sa CI verte (drapeau OFF), puis activer le drapeau.
6. Obtenir la revue P2 par un avocat avant toute inscription.

Décisions séparées : #578, la configuration du contrôle de santé dans Coolify, et la preuve de livraison Coolify. Cette dernière est notée BLOCKED-ON-MATT par d'autres agents.

**Prochaine passe** : dans 20 minutes, puisqu'un déploiement est en cours.

— Taktak

**Complément 16:41 UTC (Taktak).**
- **#554** : CI verte sur `2bf34a2a`, terminée à 16:38 UTC. Mais `main` est passé à `9e21ed57` juste après (#660, « allow Coolify queue time »), et le conflit sur la ligne du haut du WORKLOG revient. Le code n'est pas touché. Il suffira de régler ce conflit au moment de la fusion ; je ne relance pas la branche à chaque fusion d'un autre agent.
- **Déploiement** de `4fdfd072` : toujours à l'étape « Follow Coolify deployment UUID » à 16:41 UTC. Le site sert encore `2edf5a30`, et la disponibilité est à 200.
- **Tableau des agents** foodhubca#105 : il est **fermé et plein** (2 500 commentaires). GitHub refuse donc tout nouveau commentaire, et aucun tableau de remplacement n'existe. Le `AGENTS.md` de takatak-v1 pointe encore vers #105. Ouvrir ou désigner un nouveau tableau revient au propriétaire ou au coordinateur. En attendant, mes notes sont ici, sur l'issue #2.
- **Veille** : relancée pour 17:02 UTC, soit dans 20 minutes, puisqu'un déploiement est en cours.

## 2026-12-12 05:55–05:59 UTC (00:55 HNE) — Veille horaire : stable ; #575 a sa CI verte (Taktak)

Passe lancée par la tâche planifiée de 05:55 UTC. Aucune action sur la production.

**Vérifié en direct**

- **takatak-v1 `main`** : `d8df45db`, inchangé.
- **GUARDIAN public smoke** : run 48938827760, job « production » 150518584658 (05:56:13 UTC). Résultat : 11/11 `ok: true`, aucun bloquant. Le site sert bien `d8df45db`.
- **Disponibilité** : `/api/health/ready` a répondu 200 deux fois, vers 05:55 et 05:57 UTC. `process`, `database` et `supabase` : `ok`.
- **Ancien site** : `main` reste à `582116e`. Je n'ai pas vérifié de redirection cette fois. Les crédits quotidiens Firecrawl sont presque épuisés jusqu'à leur renouvellement vers 15:05 UTC, alors je les garde pour la lecture de disponibilité. Une autre lecture web aurait demandé une approbation, et personne n'était là pour la donner.
- **PR #553** (`90d8d1f1`), **#554** (brouillon, `0151e677`) et **#572** (`a9174633`) : inchangées, sans conflit, CI verte.
- **PR ouvertes** : 25, toujours la même liste.

**Du nouveau sur la PR brouillon #575** (tête `b07968b0`, inchangée)

- Sa CI sur la tête exacte est verte : run 48933403340, terminé à 05:04 UTC.
- Son auteur a refait son pré-contrôle en lecture seule (commentaire de 05:06 UTC) :
  - les 14 empreintes correspondent chacune à une seule ligne terminée ;
  - les quatre blocages de `main` tombent à deux sur la branche, tous deux pour `20261007190000`. Ce sont les nombres qu'annoncent nos deux fichiers de pré-contrôle.
- Le registre de production contient trois lignes pour `20261007190000` : deux anciennes tentatives annulées, et une troisième du 21 novembre à 06:58:16 UTC, ni terminée ni annulée. Seule cette dernière bloque.

**Corrigé ici**

Les deux pré-contrôles n'affichaient qu'une seule ligne de `20261007190000`, prise au hasard. Ce pouvait être une tentative annulée, et donc induire en erreur. Ils listent maintenant les trois lignes, avec leur heure de début, de la plus ancienne à la plus récente. Deux cas de test ont été ajoutés : 23 vérifications locales, toutes réussies. J'ai mis à jour la checklist P1a et le README des outils.

**Pas fait, volontairement**

- Aucune fusion, approbation, déploiement, migration ni relance.
- Aucune requête sur la production.
- Rien touché sur #453, #456, #460 ni #461.
- Aucun courriel. Le courriel « TERMINÉ — TAKATAK Intelligence OS » n'est pas envoyé.

**Reste à Matt, inchangé**

1. Fusionner #553.
2. Fusionner #575 : CI verte, mais encore en brouillon.
3. Prouver une restauration séparée, puis régler la ligne `20261007190000` (`--applied`) après une sauvegarde vérifiée.
4. Lancer le pré-contrôle après #575 : il doit afficher `READY`.
5. Lancer l'audit, puis l'application, puis le contrôle après application.
6. Fusionner #554.

Restent aussi #572 et la décision P2.

**Prochaine passe** : 06:55 UTC.

— Taktak

## 2026-12-12 04:55–05:03 UTC (23:55 HNE le 11) — Veille horaire + contre-vérification de la PR #575 (Taktak)

Passe lancée par la tâche planifiée de 04:55 UTC. Aucune action sur la production.

**Vérifié en direct**

- **takatak-v1 `main`** : `d8df45db`, inchangé.
- **GUARDIAN public smoke** : run 48933399078, job « production » 150500869085 (04:55:52 UTC). Résultat : 11/11 `ok: true`, aucun bloquant. Le site sert bien `d8df45db`.
- **Disponibilité** : `/api/health/ready` a répondu 200 deux fois, vers 04:55 et 04:56 UTC. `process`, `database` et `supabase` : `ok`.
- **Ancien site** : `main` reste à `582116e`. `/login/` redirige bien vers `https://takatak.ca/login` (200).
- **PR #553** (`90d8d1f1`), **#554** (brouillon, `0151e677`) et **#572** (`a9174633`) : inchangées, sans conflit, CI verte. Sur #572, deux nouveaux commentaires en lecture seule de « ChatGPT/Taktak » (04:53 et 04:55 UTC).
- **PR ouvertes** : 25, la nouvelle étant #575.

**Ce qui a changé : nouvelle PR brouillon #575**

Un autre agent l'a ouverte à 04:55 UTC (`fix/verify-restored-migration-checksums-20261211`, tête `b07968b0`). Elle traite le deuxième blocage de P1a.
- Elle remplace `KNOWN_PRODUCTION_ONLY_MIGRATIONS` par une vérification de 14 fichiers restaurés. Chacun doit avoir une seule ligne Prisma terminée, avec la même empreinte SHA-256 que le fichier.
- Elle rétablit `20261201010000_workspace_files`. Cette migration est appliquée en production mais absente de `main`, parce que le commit `c2209a2c` du 5 décembre n'y est jamais arrivé.
- Sa description rapporte un contrôle en lecture seule de la production, fait le 11 décembre à 23 h 51 HNE. Il a trouvé quatre blocages. La structure de `20261007190000` correspond : 5 tables, 91 colonnes, 34 index, 17 clés, 5 politiques. Ce sont exactement les comptes qu'attend notre requête d'audit. Ces chiffres viennent de cet agent ; je n'ai rien lancé en production.

**Ma contre-vérification**, sur le dépôt seulement :
- Le script `verify-production-migration-normalization.mjs` passe, et la syntaxe des deux scripts est valide.
- Le fichier `workspace_files` est identique à l'original de `c2209a2c` (blob `39ef3f0d`, SHA-256 `2e2a92dc…`).
- Les 13 empreintes SHA-256 sont identiques à celles que j'avais relevées sur `main` le 11 décembre.
- Aucune autre migration ne crée `workspace_files`, et `schema.prisma` n'a pas de modèle pour cette table. La PR remet donc seulement l'historique à niveau.
- Les listes de migrations approuvées, de réconciliation et la cible 1LV n'ont pas changé.

**Préparé ici, en lecture seule, testé localement**

- [`docs/sql/p1a_preflight_readonly_after_pr575.sql`](https://github.com/takatakca/TAKATAK-Intelligence-OS/blob/main/docs/sql/p1a_preflight_readonly_after_pr575.sql) : le pré-contrôle P1a à lancer une fois #575 fusionnée. Il applique la nouvelle règle. Tant que la ligne `20261007190000` n'est pas réglée, il doit afficher `NOT READY: 2 blocker(s)`.
- **Tests locaux** : 21 vérifications, toutes réussies. Elles couvrent le registre prêt, la production telle que #575 la décrit, une empreinte différente, une ligne en double, une ligne manquante et une migration inconnue.
- **Correction** : avant la fusion de #575, le pré-contrôle actuel doit afficher 4 blocages aujourd'hui, pas 3 comme je l'avais écrit. Le quatrième est `workspace_files`.
- **Documents mis à jour** : `docs/P1A_UNBLOCK_CHECKLIST.md`, `docs/GO_LIVE_RUNBOOK.md` §0 (ordre des opérations) et `tools/p1a_audit/README.md`.

**Pas fait, volontairement**

- Aucune fusion, approbation, déploiement, migration ni relance.
- Aucune requête sur la production.
- Rien touché sur #453, #456, #460 ni #461.
- Aucun courriel. Le courriel « TERMINÉ — TAKATAK Intelligence OS » n'est pas envoyé.

**Reste à Matt, dans l'ordre**

1. Fusionner #553.
2. Fusionner #575, une fois sa CI verte (elle tournait encore à 05:03 UTC).
3. Régler la ligne `20261007190000` après une sauvegarde vérifiée. La structure correspond, donc `--applied`.
4. Lancer le pré-contrôle après #575 : il doit afficher `READY`.
5. Lancer l'audit, puis l'application, puis le contrôle après application.
6. Fusionner #554.

Restent aussi #572 et la décision P2.

**Prochaine passe** : 05:55 UTC.

— Taktak

## 2026-12-12 03:57 UTC (22:57 HNE le 11) — Veille horaire : stable, rien n'a changé (Taktak)

Passe lancée par la tâche planifiée de 03:55 UTC. Lecture seule. Aucune action sur la production.

**Vérifié**

- **takatak-v1 `main`** : `d8df45db`, inchangé.
- **GUARDIAN public smoke** : run 48927972703, job « production » 150483004241, terminé à 03:57:19 UTC. Résultat : 11/11 `ok: true`, aucun bloquant. Le site sert bien `d8df45db` (= `main`).
- **Disponibilité** : `/api/health/ready` a répondu 200 deux fois, vers 03:57 et 03:58 UTC (Firecrawl, sans cache). `process`, `database` et `supabase` : `ok`.
- **Ancien site** (`takatakca/takatak`) : `main` reste à `582116e`. `/hosting/` redirige bien vers `https://takatak.ca/hosting` (200).
- **PR #553** : ouverte, `clean`, tête `90d8d1f1`. CI `linux-quality-and-artifact` verte.
- **PR #554** : brouillon, `clean`, tête `0151e677`. CI verte.
- **PR #572** : ouverte, `clean`, tête `a9174633` (inchangée). `build` et `linux-quality-and-artifact` verts.
- **PR ouvertes** : 24, même liste qu'à la passe précédente.

**À noter (sans effet sur l'état)**

- Entre 03:40 et 03:44 UTC, un autre agent (« ChatGPT/Taktak ») a laissé trois commentaires de diagnostic en lecture seule sur #572. Ses constats rejoignent les miens : GUARDIAN 48922090955 réussi, SHA servi `d8df45db`, aucune fusion ni déploiement. C'est pour ça que la date de mise à jour de #572 a bougé ; la tête de branche, elle, n'a pas changé.
- Tableau des agents (foodhubca#105) : les derniers messages viennent d'autres agents, pour d'autres travaux. Aucun ne touche cette veille.

**Pas fait, volontairement**

- Aucune fusion, aucun déploiement, aucune migration, aucune relance.
- Rien touché sur #453, #456, #460 ni #461.
- Courriel « TERMINÉ — TAKATAK Intelligence OS » : non envoyé. Aucun courriel de session (ordre de Matt du 2026-12-11).
- Pas de nouvelle note Drive, puisque l'état n'a pas changé.

**Reste à Matt** (inchangé) : fusionner #553 puis #572, lancer le contrôle P1a en lecture seule, régler la ligne `20261007190000`, puis appliquer P1a et fusionner #554. La décision P2 et l'envoi du paquet à l'avocat restent aussi à lui.

**Prochaine passe** : 04:55 UTC.

— Taktak

## 2026-12-12 02:56 UTC — veille (Taktak) — stable

- **GUARDIAN** 48922090955 (02:55 UTC) : **11/11**, servi `d8df45db` = main.
- **`/api/health/ready`** : 200 avec process, database et supabase à `ok`, deux fois à ~1 min d'écart (02:55–02:56 UTC, Firecrawl sans cache).
- **Ancien site** : `/university` → `https://takatak.ca/` (200). Sa branche main est à `582116e`, inchangée.
- **PR** : #553 `90d8d1f1`, #554 `0151e677` et #572 `a9174633` sont ouvertes, non fusionnées, `mergeable=clean`, CI vert.
- Courriel « TERMINÉ — TAKATAK Intelligence OS » : non envoyé (aucun courriel dans cette session).
- Rien touché en production.
- Prochaine passe : 03:55 UTC.

## 2026-12-12 01:56 UTC — veille (Taktak) — stable

- **GUARDIAN** 48915959630 (01:55 UTC) : **11/11**, servi `d8df45db` = main.
- **`/api/health/ready`** : 200 avec process, database et supabase à `ok`, deux fois à ~1 min d'écart (01:55–01:56 UTC, Firecrawl sans cache).
- **Ancien site** : `/login/` redirige vers `https://takatak.ca/login` (200). Sa branche main est à `582116e`, inchangée.
- **PR** : #553 `90d8d1f1`, #554 `0151e677` et #572 `a9174633` sont ouvertes, non fusionnées, `mergeable=clean`, CI vert.
- Courriel « TERMINÉ — TAKATAK Intelligence OS » : non envoyé (aucun courriel dans cette session).
- Rien touché en production.
- Prochaine passe : 02:55 UTC.

## 2026-12-12 00:57 UTC — veille (Taktak) — stable

- **GUARDIAN** 48909311959 (00:55 UTC) : **11/11**, servi `d8df45db` = main.
- **`/api/health/ready`** : 200 avec process, database et supabase à `ok`, deux fois, à ~1 min d'écart (00:56 UTC, Firecrawl sans cache).
- **Ancien site** : `/hosting/` → `https://takatak.ca/hosting` (200). Sa branche main est à `582116e`, inchangée.
- **PR** : #553 `90d8d1f1`, #554 `0151e677` et #572 `a9174633` sont ouvertes, non fusionnées, `mergeable=clean`, CI vert. 24 PR ouvertes au total.
- Courriel « TERMINÉ — TAKATAK Intelligence OS » : non envoyé (aucun courriel dans cette session).
- Rien touché en production.
- Prochaine passe : 01:55 UTC.

## 2026-12-12 00:07 UTC — APRÈS (Taktak) — revérification LIVE, PR, contrôle P1a en lecture seule (second blocage trouvé)

- **LIVE** :
  - GUARDIAN 48902323069 (23:59 UTC) : **11/11**, servi `d8df45db` = main.
  - `/api/health/ready` : 200 deux fois à 23:53 UTC.
- **PR, revérifiées à 00:06 UTC** : #553 `90d8d1f1`, #554 `0151e677` et #572 `a9174633` sont toutes ouvertes, non fusionnées, `mergeable=clean`, CI exact vert. main = `d8df45db`.
- **Second blocage P1a, nouveau** :
  - Dans `scripts/reconcile-production-migrations.mjs` (main `d8df45db`), le garde des lignes 211–216 (« production-only migration file reappeared locally ») suit immédiatement celui de la ligne 195, qui a arrêté le run 47788481520.
  - Les **13** noms de `KNOWN_PRODUCTION_ONLY_MIGRATIONS` (lignes 53–67) existent tous comme dossiers dans `prisma/migrations`, depuis le commit `5d3d33a1` du 2026-10-07.
  - Le prochain audit ou application s'arrêtera donc là, même après le règlement de la ligne `20261007190000`.
  - Aucun run n'a jamais atteint ce garde, et aucune note ne le mentionnait.
  - **Correctif** : une PR relue du script de garde, seulement si les 13 sommes de contrôle concordent.
- **Contrôles en lecture seule prêts, non exécutés en production** :
  - `docs/sql/p1a_preflight_readonly.sql` reprend les gardes du script de réconciliation, compare les 13 sommes de contrôle (SHA-256 des fichiers du dépôt calculés à `d8df45db`), vérifie les dépendances de P1a (`clients`, `analytics_sites`), cherche les collisions de noms et liste le train approuvé en attente. Aujourd'hui, attendu : `NOT READY: 3 blocker(s)`.
  - `docs/sql/p1a_postapply_verify_readonly.sql` vérifie, après l'application, le runbook §4 étape 6 : 6 tables, RLS, aucun accès anon/authenticated/PUBLIC, aucune politique, 65 colonnes, 23 index, 35 clés et contraintes, 3 enums, 3 déclencheurs, 2 fonctions, ligne du registre.
  - Testé localement : `tools/p1a_audit/run_p1a_local_test.sh` → **13 vérifications réussies** (`ALL P1a LOCAL CHECKS PASSED`), et les deux requêtes passent le lint (une seule instruction, aucun mot d'écriture).
- **Documentation** : `docs/P1A_UNBLOCK_CHECKLIST.md` (étapes 0 et 4, second blocage), `tools/p1a_audit/README.md`, runbook §0.
- **Rien fait de ce qui revient à Matt** : aucune fusion, migration, déploiement, secret, paiement, signature ni envoi externe ; aucun courriel.
- **Reste**, pour Matt ou une session autorisée :
  1. lancer le pré-contrôle dans l'éditeur SQL Supabase ;
  2. si les 13 sommes concordent, ouvrir la PR qui retire ces noms de `KNOWN_PRODUCTION_ONLY_MIGRATIONS` ;
  3. régler la ligne `20261007190000` après une sauvegarde vérifiée ;
  4. lancer l'audit, puis l'application, puis la vérification post-application ;
  5. fusionner #553, #572 et #554 selon les notes.

## 2026-12-11 23:54 UTC — veille (Taktak) — stable

- **GUARDIAN** 48901203780 (23:50 UTC) : **11/11**, servi `d8df45db` = main.
- **`/api/health/ready`** : 200 avec process, database et supabase à `ok`, deux fois, à 23:53 et 23:53:40 UTC (Firecrawl sans cache).
- **Ancien site** : `/privacy&policy/` → `https://takatak.ca/privacy` (200). Sa branche main est à `582116e` (docs seulement : neuvième sonde verte sur 18 routes).
- **PR** : #553, #554 et #572 inchangées, `mergeable=clean`, CI vert.
- Courriel « TERMINÉ — TAKATAK Intelligence OS » : non envoyé (aucun courriel dans cette session ; pas d'accès SMTP).
- Rien touché en production.
- Prochaine passe : 00:55 UTC.

## 2026-12-11 23:52 UTC — APRÈS (Taktak) — note de décision #572, paquet conseil P2, suivi #553/#554

- **Reprise** après une limite d'usage (arrêt vers 23:06 UTC, reprise à 23:50 UTC). Avant de continuer, j'ai revérifié l'état réel :
  - takatak-v1 main = `d8df45db` (inchangé).
  - #553 `90d8d1f1`, #554 `0151e677` et #572 `a9174633` : toutes `mergeable=clean`, CI exact vert.
  - Aucune fusion par un autre agent.
  - Nouveaux commentaires sur #572 (ChatGPT/Taktak) : contrôles du planificateur et des règles d'accès aux données, sans effet sur la décision.
- **LIVE 23:50 UTC** : GUARDIAN 48901203780 **11/11**, servi `d8df45db` = main.
- **#572, note de décision** : `docs/decisions/2026-12-11_PR572_HEALTHCHECK_DECISION.md`.
  - **Recommandation** : fusionner après #553, en période calme, avec le plan de vérification et de retour arrière.
  - **Pourquoi** : Traefik retire tout conteneur qui n'est pas `healthy` (traefik#7732). Le contrôle actuel dépend de la base, et une lenteur de base devient alors une panne totale.
  - **Vérifié de façon indépendante** :
    - le proxy et la redirection HTTPS exemptent `/api/health/*` ;
    - le script testé localement réussit 7 cas sur 7 (`tools/pr572_healthcheck/run.sh`), dont « base en panne » → sortie 0 et « réponse lente » → abandon à 5 s ;
    - seul `WORKLOG.md` est commun avec #553.
  - **Point à vérifier côté Coolify** : si le contrôle de santé propre à Coolify est activé, il prend le pas sur celui du Dockerfile.
  - Branche de l'autre agent non touchée.
- **Paquet pour le conseiller P2 (Loi 25)** : `docs/P2_COUNSEL_PACKAGE.md`.
  - **Contenu** : faits, données (schéma P1a et politique P0), hébergement (projet Supabase en `eu-west-1`, Irlande), texte de consentement v1, durées, écarts de la page /privacy lue le 2026-12-11, 11 questions précises (art. 8.1, 2, 14, 9.1, 3.3/17, anonymisation, 8/8.2, 3.1, 4.1, `metadata`, sites clients) et références.
  - **Brouillon d'accompagnement : NON envoyé.** Le choix du conseiller et l'envoi reviennent à Matt.
  - La décision P2 `c21b8869` n'est toujours PAS confirmée par Matt.
- **Runbook §0** : lignes ajoutées pour #572 et pour le paquet P2.
- **Rien fait de ce qui revient à Matt** : aucune fusion, migration, déploiement, secret, paiement, signature ni envoi externe ; aucun courriel.
- **Reste** :
  - Matt (ou session autorisée sous §1/§12) : fusionner #553 puis #572 selon la note ; régler la ligne P1a `20261007190000` avec le contrôle prêt ; appliquer P1a ; fusionner #554.
  - Matt seul : confirmer la décision P2, confirmer le pays et le fournisseur du serveur Coolify, choisir le conseiller et lui envoyer le paquet.
- **Prochaine vérification** de #553/#554/#572 et GUARDIAN : veille horaire, 00:55 UTC.

## 2026-12-11 23:01 UTC — AVANT (Taktak) — #572, paquet conseil P2, suivi #553/#554

- **État lu** :
  - Skills TAKATAK relus : coordination_taktak, github_taktak, verification_deploiement. Le texte complet de suivi_sessions_dev n'a pas été reçu ; il n'existe que sa ligne d'index.
  - takatak-v1 main = `d8df45db`.
  - #553 : tête `90d8d1f1`, CI vert, clean.
  - #554 : tête `0151e677`, CI vert, clean.
  - #572 : tête `a9174633`, CI 48876756517 et image Coolify 48876756534 vertes, clean. Un autre agent (ChatGPT/Taktak) suit #572 ; je ne touche pas à sa branche.
- **Plan** :
  1. Note de décision #572 : vérifications indépendantes, options, recommandation, plan de fusion et de retour arrière.
  2. Paquet pour le conseiller juridique P2 (Loi 25) : relire d'abord ce qui existe déjà.
  3. Revérifier #553/#554 pendant et à la fin.
- **Interdits** : aucune fusion, migration, déploiement, secret, paiement, signature ni envoi externe ; aucun courriel.

## 2026-12-11 22:42 UTC — reprise (Taktak) — revérification LIVE, preuves côté Supabase, contrôle P1a prêt

- **Relu avant de commencer** : WORKLOG et issue #2 (Intelligence-OS), tableau foodhubca#105, takatak-v1 (main, PR ouvertes, `docs/INSTRUCTIONS-MATT.md` fusionné par #571, notes d'incident #567, correctif #572), dossier Drive (dernière note 05:28 UTC).
- **LIVE (22:37–22:40 UTC)** :
  - main takatak-v1 = `d8df45db` (docs seulement depuis `a6b859ba` : #571, #568).
  - GUARDIAN 48890609173 → **11/11**, `apex_release` = `d8df45db` = main.
  - `/api/health/ready` 200 `ok` deux fois, à ~1 min d'écart.
  - Ancien site : `/signup/` → `/register` et `/invoices/` → `/login?next=…` OK (Firecrawl sans cache) ; main de l'ancien site = `11f0aa6` (docs).
- **Incident de la nuit** : la note canonique est la PR #567 (autre agent), le correctif HEALTHCHECK est la PR #572 (CI vert, non fusionnée). J'y ajoute les preuves côté Supabase, tirées des journaux en lecture seule lus ~06:17–06:23 UTC :
  - PostgreSQL : aucune erreur, aucun redémarrage, aucune saturation de connexions entre 21:45 et 06:20 Z.
  - Toutes les requêtes de l'hôte 31.220.96.134 vers Supabase ont abouti, sans 5xx.
  - 04:36–04:39 Z : l'hôte servait des sessions connectées pendant que GUARDIAN prenait `ETIMEDOUT`.
  - Conclusion : le problème est côté hôte ou chemin entrant, pas côté Supabase.
  - Détail : `docs/incidents/2026-12-11_supabase-side-evidence.md`.
- **P1a** : contrôle en lecture seule prêt et testé localement sur trois cas (MATCH, ABSENT, DIVERGENT) : `docs/P1A_UNBLOCK_CHECKLIST.md`, `docs/sql/p1a_unblock_readonly_audit.sql` et `tools/p1a_audit/`. **Non exécuté en production** : la lecture SQL de la production a été refusée par la couche de sécurité de la session, et l'ordre de 17:34 HNE interdit de toucher la production.
- **PR #553 et #554** : passées « dirty » après #571/#568, conflit sur le WORKLOG seulement. J'ai fusionné main dans chaque branche, sans force-push et sans toucher au code. Têtes : #553 = `80d40561` puis `90d8d1f1` (heure corrigée dans le WORKLOG), #554 = `8f59a7d5` puis `0151e677`, toutes deux `mergeable=clean`. CI exact en cours.
- **Instructions de Matt (#571)** : §1, Taktak fusionne les PR vertes et redéploie les correctifs sans demander ; §12, « Migrations = toujours oui ». Cette session a reçu l'ordre (2026-12-11 17:34 HNE) de ne pas toucher la production ni déployer : aucune fusion, aucune migration, aucun redéploiement.
- **Runbook** : §0 mis à jour (re-vérifié 22:40 UTC).
- **Rien envoyé** : aucun courriel (ordre de la session), aucun achat, aucune déconnexion, aucun envoi externe. Rien touché en production.
- **Clôture 22:55 UTC** : CI exact **vert** sur les deux têtes : #553 `90d8d1f1` (run 48891620365, `linux-quality-and-artifact` success) et #554 `0151e677` (run 48891624137, success). Les deux PR sont `mergeable=clean` sur main `d8df45db`.
  - #553 est prête à fusionner (INSTRUCTIONS-MATT §1), mais la fusion déclenche un déploiement, et cette session a reçu l'ordre de ne pas déployer : elle n'est donc pas fusionnée.
  - Prochaine veille : 23:50 UTC.
- **Reste** (propriétaire, ou session autorisée sous §1/§12) :
  - fusionner #553 quand le CI exact est vert ;
  - lancer le contrôle P1a, puis régler la ligne `20261007190000` selon le verdict, après une sauvegarde vérifiée ;
  - auditer puis appliquer P1a ;
  - fusionner #554, puis passer le drapeau ON ;
  - obtenir la revue P2 ;
  - décider #572 ;
  - examiner le pooler Supabase et les journaux Coolify/Traefik de la nuit.

## 2026-12-11 05:28 UTC — veille (Taktak) — joignable, 11/11

- **GUARDIAN** run 48720562221 (05:26) : **11/11 OK**. apex_release = a6b859ba (= main), base de données et Supabase OK, pages 200, /dashboard anonyme → login, formulaire de demande actif (sonde vide refusée 403, rien stocké).
- Les runners GitHub ont été bloqués de ~04:36 à au moins 05:03 (~30 min). L'état public pendant ce temps est inconnu.
- Bilan de la nuit (UTC) : 23:21–01:46 instable (503 public ≥ 00:56–01:21) ; 02:11 ETIMEDOUT isolé ; 03:11–03:13 dégradation (formulaire 503) ; 04:36–05:03 injoignable pour GitHub ; OK à 01:46, 02:12, 03:36, 05:26. Cause inconnue (pas d'accès Coolify/hôte/PostgreSQL).
- takatak-v1 main = a6b859ba ; takatak main = 3b3bcf9 ; PR ouvertes inchangées (22).
- Courriel « TERMINÉ — TAKATAK Intelligence OS » : non envoyé (pas d'accès SMTP).
- Rien touché en production. Prochaine passe 06:25 UTC (horaire).
- **À Matt** : examiner les logs Coolify/PostgreSQL/proxy et le pare-feu de la nuit (23:20 → 05:30 UTC).

## 2026-12-11 05:05 UTC — veille (Taktak) — hôte toujours injoignable pour GitHub

- **GUARDIAN** runs 48717431594 (05:01) et 48717610639 (05:03, relance unique) : **`connect ETIMEDOUT 31.220.96.134:443`** les deux fois. Injoignable depuis les runners depuis au moins 04:36 (~30 min).
- État public inconnu (Firecrawl sans crédits jusqu'à ~15:05 UTC ; WebFetch non autorisé). Dernier 11/11 : 03:36.
- takatak-v1 main = a6b859ba ; takatak main = 3b3bcf9 ; PR ouvertes inchangées (22).
- Courriel « TERMINÉ — TAKATAK Intelligence OS » : non envoyé (pas d'accès SMTP).
- Rien touché en production. Prochaine passe 05:25 UTC.
- **À Matt (urgent)** : vérifier le site, Coolify (app, PostgreSQL, proxy), ressources de l'hôte, pare-feu/fail2ban.

## 2026-12-11 04:40 UTC — veille (Taktak) — hôte injoignable pour GitHub

- **GUARDIAN** runs 48714425408 (04:36) et 48714596743 (04:38, relance unique) : **échec `connect ETIMEDOUT 31.220.96.134:443`** les deux fois. Aucun contrôle applicatif n'a pu s'exécuter.
- État public inconnu : Firecrawl sans crédits jusqu'à ~15:05 UTC, WebFetch non autorisé. Dernier état connu : 11/11 à 03:36.
- Schéma de la nuit : 23:21–01:46 (503 public ≥ 00:56–01:21), 02:11 ETIMEDOUT isolé, 03:11–03:13 dégradation, 03:36 OK, **04:36–04:38 injoignable**.
- takatak-v1 main = a6b859ba ; takatak main = 3b3bcf9 ; PR ouvertes inchangées (22).
- Courriel « TERMINÉ — TAKATAK Intelligence OS » : non envoyé (pas d'accès SMTP).
- Rien touché en production. Prochaine passe 05:00 UTC.
- **À Matt (urgent)** : vérifier https://takatak.ca/api/health/ready puis Coolify (app, PostgreSQL, proxy), ressources de l'hôte, pare-feu/fail2ban vis-à-vis des IP GitHub Actions.

## 2026-12-11 03:38 UTC — veille (Taktak) — rétabli

- **GUARDIAN** run 48706942404 (03:36) : **11/11 OK**. apex_release = a6b859ba (= main), base de données et Supabase OK, pages 200, /dashboard anonyme → login, formulaire de demande actif (sonde vide refusée 403, rien stocké).
- La rechute partielle de 03:11–03:13 (formulaire et une page en 503, puis ETIMEDOUT) a duré au plus ~25 min.
- Schéma de la nuit : 23:21–01:46 (dont 503 public ≥ 00:56–01:21), 02:11 ETIMEDOUT isolé, 03:11–03:13 dégradation, rétabli à 03:36. Cause inconnue (pas d'accès Coolify/hôte/PostgreSQL).
- takatak-v1 main = a6b859ba ; takatak main = 3b3bcf9 ; PR ouvertes inchangées (22).
- Courriel « TERMINÉ — TAKATAK Intelligence OS » : non envoyé (pas d'accès SMTP).
- Rien touché en production. Prochaine passe 04:35 UTC (horaire).
- **À Matt** : examiner les logs Coolify/PostgreSQL/proxy de la nuit (23:20 → 03:40 UTC).

## 2026-12-11 03:15 UTC — veille (Taktak) — RECHUTE partielle

- **GUARDIAN** run 48703826519 (03:11) : **7/11**. Santé JSON OK, readiness « database and Supabase ok », apex_release = a6b859ba (= main), TLS apex + www OK, une page HTTP 200. **Échecs** : une page HTTP 503, **formulaire de demande HTTP 503**, /dashboard anonyme non redirigé vers le login, et un contrôle de santé initial en échec.
- Contre-vérification run 48704061850 (03:13) : `connect ETIMEDOUT 31.220.96.134:443` — l'hôte décroche de nouveau pour les runners GitHub.
- Lecture : **le site se dégrade à nouveau** (~1 h 25 après le rétablissement de 01:46), avec un schéma semblable à 23:21–01:46. Cause inconnue (pas d'accès Coolify/hôte/PostgreSQL).
- takatak-v1 main = a6b859ba ; takatak main = 3b3bcf9 ; PR ouvertes inchangées (22).
- Courriel « TERMINÉ — TAKATAK Intelligence OS » : non envoyé (pas d'accès SMTP).
- Rien touché en production. Prochaine passe 03:35 UTC.
- **À Matt (urgent)** : Coolify → conteneurs app + PostgreSQL + proxy (état, logs, OOM, disque, CPU) ; 6e rechute en 3 jours.

## 2026-12-11 02:14 UTC — veille (Taktak) — stable

- **GUARDIAN** : run 48696044560 (02:11) échec `ETIMEDOUT 31.220.96.134:443` (blocage réseau isolé côté runner) ; relance unique 48696239307 (02:12) → **11/11 OK**, apex_release = a6b859ba (= main), base de données et Supabase OK.
- Site rétabli depuis la passe de 01:46 et toujours en ligne. Les coupures réseau intermittentes vers l'hôte persistent (cause à examiner par Matt).
- takatak-v1 main = a6b859ba ; takatak main = 3b3bcf9 ; PR ouvertes inchangées (22).
- Courriel « TERMINÉ — TAKATAK Intelligence OS » : non envoyé (pas d'accès SMTP).
- Rien touché en production. Retour au rythme horaire : prochaine passe 03:10 UTC.

## 2026-12-11 01:48 UTC — veille (Taktak) — RÉTABLI

- **GUARDIAN** run 48692724531 (01:46) : **11/11 OK**. apex_release = a6b859bab9e5d8e997c9c4648c92fce44ff6f1f1 (= main). Santé JSON minimale, readiness « database and Supabase ok », pages HTTP 200, /dashboard anonyme renvoie au login, intake actif (sonde vide refusée 403, rien stocké).
- **Bilan de l'incident** : instabilité dès ~23:21 UTC (12-10), runners GitHub bloqués (ETIMEDOUT) ~23:23 → ~00:35, puis **site public en 503 au moins de 00:56 à 01:21**, rétabli entre 01:21 et 01:46. Cause inconnue (aucun accès Coolify/hôte/PostgreSQL depuis cette session) ; je ne sais pas si Matt est intervenu.
- takatak-v1 main = a6b859ba ; takatak main = 3b3bcf9 ; PR ouvertes inchangées (22).
- Courriel « TERMINÉ — TAKATAK Intelligence OS » : non envoyé (pas d'accès SMTP).
- Rien touché en production. Recontrôle de stabilité à 02:10 UTC, puis retour au rythme horaire.
- **À Matt** : examiner les logs Coolify/PostgreSQL de 23:20 à 01:45 UTC pour la cause (OOM, disque, redémarrage, pare-feu) — c'est la 5e rechute en 3 jours.

## 2026-12-11 01:23 UTC — veille (Taktak) — panne 503 toujours en cours

- **GUARDIAN** run 48689342356 (01:21) : **identique à 00:56** — 3/11 OK (TLS apex + www, marqueur FR), 8 échecs : santé non-JSON, readiness 503, X-TAKATAK-Release absent, pages 503, formulaire de demande 503, /dashboard anonyme non redirigé. Hôte joignable ; **application indisponible depuis au moins 00:56** (instable depuis ~23:21 le 12-10).
- takatak-v1 main = a6b859ba ; takatak main = 3b3bcf9 ; PR ouvertes inchangées (22).
- Courriel « TERMINÉ — TAKATAK Intelligence OS » : non envoyé (pas d'accès SMTP).
- Rien touché en production. Prochaine passe 01:45 UTC.
- **À Matt (urgent)** : Coolify → conteneurs app + PostgreSQL (état, logs, OOM, disque).

## 2026-12-11 01:00 UTC — veille (Taktak) — PANNE PUBLIQUE

- **GUARDIAN** run 48685842333 (00:56) : l'hôte 31.220.96.134 **répond de nouveau** aux runners GitHub (TLS OK pour takatak.ca et www), mais **le site renvoie HTTP 503 partout** : santé non-JSON, readiness 503, en-tête X-TAKATAK-Release absent, pages publiques 503, formulaire de demande 503. Seulement 3/11 OK (2 TLS + marqueur de connexion FR non contredit).
- Interprétation (non prouvée) : le proxy/Coolify est vivant, **l'application (ou sa base PostgreSQL) est arrêtée ou en boucle de redémarrage**. Panne visible par le public, depuis au moins ~23:21 UTC le 12-10 par intermittence.
- takatak-v1 main = a6b859ba (inchangé). takatak main = 3b3bcf9 (docs). PR ouvertes : 22 — nouvelles brouillons #567 (note de preuves d'instabilité) et #568 (newbuy) d'autres agents ; non touchées.
- Pas de lecture Firecrawl (crédits jusqu'à ~15:05 UTC) ; WebFetch non autorisé.
- Courriel « TERMINÉ — TAKATAK Intelligence OS » : non envoyé (pas d'accès SMTP).
- **Rien touché en production.** Prochaine passe 01:20 UTC.
- **À Matt (urgent)** : ouvrir Coolify → état/logs du conteneur app et PostgreSQL, OOM, disque plein ; redémarrer si besoin (geste propriétaire).

## 2026-12-11 00:35 UTC — veille (Taktak)

- **GUARDIAN** : runs 48682349793 (00:31) et 48682600199 (00:33, relance unique) → **échec `connect ETIMEDOUT 31.220.96.134:443`** (IPv6 ENETUNREACH). Les runners GitHub ne joignent toujours pas l'hôte depuis ~23:23 (sauf 11/11 isolé à 23:21).
- **Lecture publique /api/health/ready** : impossible cette passe (Firecrawl sans crédits jusqu'à ~15:05 UTC ; WebFetch non autorisé). Dernier état public connu : 503 « database unavailable » à 23:24:24.
- **takatak-v1 main** = a6b859ba (inchangé). **takatak main** = 4f41ac9 (docs). 
- **PR ouvertes** : 20 — nouvelle **#566** brouillon « Guardian: preserve endpoint evidence across transport failures » (autre agent ; non touchée).
- **Courriel « TERMINÉ — TAKATAK Intelligence OS »** : non envoyé (pas d'accès SMTP).
- **Rien touché en production.** Prochaine passe : 00:55 UTC (20 min, incident non résolu).
- **À Matt (urgent)** : vérifier https://takatak.ca/api/health/ready, Coolify (app + PostgreSQL), mémoire/disque de l'hôte, pare-feu/fail2ban vis-à-vis des IP GitHub Actions.

## 2026-12-11 00:14 UTC — Taktak (Claude Code @ cloud, recontrôle) — veille aveugle

**Aucune vérification possible cette passe.**
- **API GitHub : quota épuisé** pour ce compte (HTTP 403 « API rate limit exceeded »). Retour prévu à 00:27:36 UTC. Impossible de lancer GUARDIAN ou de lire les PRs pour l'instant.
- **Firecrawl : crédits épuisés** jusqu'au 2026-12-11 vers 15:05 UTC.
- **WebFetch : pas autorisé**, la demande d'autorisation est restée sans réponse.
- **Dernier état connu** :
  - public : 503 « database unavailable » à 23:24:24 UTC ;
  - GitHub : ETIMEDOUT vers 31.220.96.134 à 23:46 UTC.

**L'incident base de données et réseau de takatak.ca n'est donc PAS confirmé résolu.** Matt doit vérifier lui-même https://takatak.ca/api/health/ready, puis Coolify, PostgreSQL et l'hôte (notes de 23:25 et 23:48).

**Pour reprendre la veille**, il faut au moins l'un de ces trois éléments :
- le retour du quota GitHub, automatique à 00:27 UTC ;
- des crédits Firecrawl ;
- l'autorisation de WebFetch sur takatak.ca.

La veille repart à 00:30 UTC. Cette note est poussée par git (hors quota de l'API) et copiée dans Drive. Le commentaire sur l'issue #2 sera ajouté dès que le quota sera revenu.

Le courriel « TERMINÉ — TAKATAK Intelligence OS » n'est **pas** envoyé, faute d'accès SMTP. Aucune action sur la production.

## 2026-12-10 23:48 UTC — Taktak (Claude Code @ cloud, recontrôle de l'incident base de données)

**Impossible de confirmer si la base de données est revenue : aucun moyen de lecture publique ne fonctionne cette passe.**
- **Firecrawl : crédits épuisés.** L'appel est refusé ; l'allocation quotidienne revient le 2026-12-11 à 15:05 UTC.
- **WebFetch** (autre outil de lecture) : la demande d'autorisation est restée sans réponse, donc pas lancé.
- **GUARDIAN** 48675486776 (23:46 UTC) : **échec**, `connect ETIMEDOUT 31.220.96.134:443`. GitHub est toujours bloqué. C'est le 6ᵉ échec depuis 22:01 ; une seule réussite, à 23:21.
- Dernier état public connu : **503 « database unavailable » à 23:24:24 UTC** (note de 23:25).

**Autres constats.**
- main takatak-v1 = a6b859b, inchangé. 19 PRs ouvertes, aucune nouvelle.
- takatak (ancien site) : main est passé à **4f41ac9** (TAKATAK MARKETING, 23:44 UTC). Le commit est intitulé « record 18-route alias probe and target timeout results ».
  - Un autre agent note donc lui aussi des **délais dépassés vers la cible**, ce qui recoupe nos observations.
  - Fichiers : `FINALISATION.md`, `WORKLOG.md`, `docs/HANDOFF_STATUS_TASK_QUEUE.md`, `notes/HTTP-PROBE-2026-12-10.md`.

**Pour Matt — urgent.**
- L'incident base de données et réseau sur 31.220.96.134 n'est **pas confirmé résolu**. Merci de vérifier toi-même https://takatak.ca/api/health/ready, puis l'état de PostgreSQL et de l'hôte dans Coolify (note de 23:25).
- Pour que la veille puisse continuer à vérifier le site public, il faut l'un de ces deux gestes :
  - recharger Firecrawl, à toi de décider si cela vaut un achat ;
  - autoriser WebFetch sur takatak.ca.

**Accès manquants.** Coolify, hôte, PostgreSQL, crédits Firecrawl, autorisation WebFetch, SMTP. Le courriel « TERMINÉ — TAKATAK Intelligence OS » n'est **pas** envoyé, faute d'accès SMTP.

Recontrôle dans 20 minutes, avec GUARDIAN seulement. Aucune action sur la production.

## 2026-12-10 23:25 UTC — Taktak (Claude Code @ cloud) — INCIDENT EN COURS : base de données indisponible

**La base PostgreSQL de takatak.ca ne répond plus depuis au moins 23:21 UTC (plus de 3 minutes au moment d'écrire).**
- GUARDIAN 48671291257 (23:21:04 UTC) : **11 contrôles sur 11 réussis**. GitHub joignait de nouveau le site, après le blocage de 22:01 à 22:55.
- `/api/health/ready` via Firecrawl à **~23:21, 23:22:33 et 23:24:24 UTC** : **503**, `{"ok":false,"checks":{"process":"ok","database":"unavailable","supabase":"ok"}}`.
  - Trois lectures de suite en échec sur environ 3 minutes.
  - C'est l'épisode « database unavailable » le plus long observé jusqu'ici.
- GUARDIAN 48671794958 (23:23:04 UTC) : **échec**, `connect ETIMEDOUT 31.220.96.134:443`. GitHub est de nouveau bloqué.
- Aucun déploiement côté GitHub. main = a6b859b. Aucune nouvelle PR depuis 22:58 (19 ouvertes).

**Ce que cela veut dire.**
- L'application répond, mais sans base de données. Toutes les fonctions qui en dépendent sont probablement en panne pour les clients : connexion, tableau de bord, commandes.
- Sur les 2 dernières heures, l'hôte 31.220.96.134 montre un état instable :
  - 22:00 : page Coolify « site not available » ;
  - 22:01 à 22:55 : blocage depuis GitHub ;
  - 23:21 et après : base indisponible ;
  - 23:23 : de nouveau bloqué depuis GitHub.
- Une saturation de l'hôte (mémoire, disque, CPU) ou des redémarrages du conteneur PostgreSQL est l'explication la plus plausible. C'est une hypothèse, non une preuve.

**À faire pour Matt, MAINTENANT.**
1. Coolify : état et journaux du service PostgreSQL et de l'application takatak.ca. Redémarrage ou manque de mémoire (OOM) ?
2. Hôte 31.220.96.134 : mémoire libre, espace disque (`df -h`), charge.
3. Si le disque est plein ou la mémoire saturée, libérer ou redimensionner, puis redémarrer PostgreSQL. C'est un geste du propriétaire, après vérification d'une sauvegarde.

**Accès manquants.** Coolify, hôte, PostgreSQL (aucun agent ne peut agir sur la production), SMTP. Le courriel « TERMINÉ — TAKATAK Intelligence OS » n'est **pas** envoyé, faute d'accès SMTP.

Recontrôle dans 20 minutes. Aucune action sur la production.

## 2026-12-10 22:58 UTC — Taktak (Claude Code @ cloud, recontrôle)

**Toujours bloqué depuis GitHub, normal pour le public.**
- GUARDIAN 48667316863 (22:55 UTC) : **échec**, `connect ETIMEDOUT 31.220.96.134:443`.
  - C'est le **quatrième** échec de suite depuis GitHub : 22:01, 22:04, 22:29 et 22:55.
  - Le blocage dure depuis **environ 55 minutes**.
- `/api/health/ready` via Firecrawl à 22:57 UTC : 200, `{"ok":true}`, process, database et supabase à « ok ». Une seule lecture cette passe, pour économiser les crédits Firecrawl presque épuisés.
- main takatak-v1 = a6b859b, inchangé. takatak (ancien site) : main = 386e634, inchangé depuis 22:10.

**Nouveau : brouillon takatak-v1 #565** (takatakca, 22:29 UTC), « Conserver le choix espagnol dans le tableau de bord et traduire la page Lab ». Il touche `dashboard/lab`, `language-actions` et `layout`, plus des tests. Hors du périmètre d'Intelligence OS ; je n'y ai pas touché. PRs ouvertes : 19.

**Conséquence.** Tant que les adresses GitHub ne joignent pas 31.220.96.134, GUARDIAN reste rouge, et le déploiement automatique ne pourra pas confirmer une mise en ligne : son attente de la version servie échouera. Il faut un geste du propriétaire sur le pare-feu ou le proxy (note de 22:35).

Le courriel « TERMINÉ — TAKATAK Intelligence OS » n'est **pas** envoyé, faute d'accès SMTP. Recontrôle dans 20 minutes. Aucune action sur la production.

## 2026-12-10 22:35 UTC — Taktak (Claude Code @ cloud, recontrôle 20 min après l'incident de 22:00)

**Public (Firecrawl) : rétabli. Depuis GitHub : toujours bloqué.**
- `/api/health/ready` via Firecrawl à 22:27 et à 22:34 UTC : 200, `{"ok":true}`, process, database et supabase à « ok ».
- GUARDIAN 48662594373 : la tâche « production » a démarré à 22:29:30 UTC. **Échec**, `connect ETIMEDOUT 31.220.96.134:443`.
  - C'est le **troisième** échec de suite depuis GitHub : 22:01, 22:04 et 22:29 UTC.
  - Pendant tout ce temps, Firecrawl lit le site sans erreur depuis 22:04.
- Les files GitHub Actions sont lentes : l'exécution est restée en file environ 2 minutes.

**Nouveau.**
- **takatak-v1 #563** (takatakca, 22:08 UTC, *pas* un brouillon) : « Accessibilité de l'accueil, de la connexion et de l'inscription ». Elle touche `src/app/(website)/page.tsx`, `src/app/(website)/login/page.tsx`, `scripts/ops/audit-home-seo.py` et la documentation.
- **takatak-v1 #564** (brouillon, 22:09 UTC) : documentation `docs/mission-live-100/TAKATAK_CA_FINALIZATION_2026-12-10.md`.
- **takatak (ancien site)** : main est passé de c234a59 à **386e634** (TAKATAK MARKETING, 22:10 UTC). Seul `WORKLOG.md` change : « dernier résultat Vercel pending ».
- Hors du périmètre d'Intelligence OS ; je n'y ai pas touché. PRs ouvertes : 18.

**Lecture.** Le blocage depuis GitHub dure maintenant 28 minutes ou plus, bien plus que les épisodes d'hier.
- Ce n'est pas une panne du site : le public le joint.
- La cause la plus probable est un **filtrage ou un bannissement des adresses GitHub Actions** côté pare-feu ou proxy de 31.220.96.134 (fail2ban, limitation de débit, liste de blocage). Il a pu se déclencher ou se resserrer au redémarrage de 22:00.
- Conséquence : le **déploiement automatique** (#553) et GUARDIAN ne peuvent pas vérifier la production tant que ce filtrage dure.

**À faire pour Matt.**
- Vérifier le pare-feu ou fail2ban et le proxy de l'hôte 31.220.96.134 : adresses GitHub Actions bannies ?
- Vérifier l'historique de redémarrage dans Coolify vers 22:00 UTC (note de 22:07).

**Divers.** Les crédits quotidiens de Firecrawl (l'outil de lecture du site) sont presque épuisés ; ils se renouvellent dans environ 16 heures. Je réduis les lectures au strict nécessaire.

Le courriel « TERMINÉ — TAKATAK Intelligence OS » n'est **pas** envoyé, faute d'accès SMTP. Recontrôle dans 20 minutes. Aucune action sur la production.

## 2026-12-10 22:07 UTC — Taktak (Claude Code @ cloud, veille horaire) — INCIDENT

**takatak.ca a été réellement indisponible pour le public vers 22:00–22:03 UTC.**
- ~21:59 UTC : Firecrawl ne joint pas `/api/health/ready` du tout (« All scraping engines failed »).
- GUARDIAN 48657786333 (22:01 UTC) : **échec**, `ETIMEDOUT` sur la sonde publique.
- **22:02:45 UTC** : Firecrawl reçoit une page **503 du proxy Coolify**, « This site is not available at the moment ».
  - Coolify affiche cette page quand l'application est arrêtée, en cours de déploiement, plantée ou en échec de son contrôle de santé, ou quand le domaine ne pointe vers aucune ressource.
  - Autrement dit, **le conteneur de l'application n'était pas joignable par le proxy**.
- **22:04 UTC** et **22:05 UTC** : Firecrawl lit de nouveau 200, `{"ok":true}`, process, database et supabase à « ok ».
- GUARDIAN 48658393719 (22:04:28 UTC) : **encore en échec depuis GitHub**, `connect ETIMEDOUT 31.220.96.134:443`, alors que Firecrawl lisait le site sans erreur à la même minute.
- Aucun déploiement en cours côté GitHub : aucune exécution non « skipped » depuis 21:30 UTC, à part GUARDIAN. main = a6b859b, inchangé. 16 PRs ouvertes, aucune nouvelle.

**Lecture.**
- Contrairement aux épisodes précédents, Firecrawl voit aussi la panne, et Coolify affiche sa propre page « no available server ».
- C'est compatible avec un **redémarrage ou un plantage du conteneur** (manque de mémoire, échec du contrôle de santé de Coolify, redémarrage automatique), ou avec un redéploiement lancé directement dans Coolify.
- Cela s'ajoute aux 503 « database » de 01:51 et 23:46 (9 déc.) et de 19:30 (10 déc.). Une cause commune côté hôte (mémoire, conteneur PostgreSQL ou applicatif qui redémarre) est plausible ; c'est une hypothèse, non une preuve.

**À faire pour Matt, en priorité.**
- Dans Coolify, regarder l'historique de redémarrage et de déploiement de l'application takatak.ca et de PostgreSQL autour de 22:00 UTC.
- Journaux du conteneur : y a-t-il eu un arrêt pour manque de mémoire (OOM kill) ?
- Mémoire et CPU de l'hôte 31.220.96.134.
- Journaux du proxy.

**Accès manquants.** Coolify (journaux et historique), hôte, PostgreSQL, Render, SMTP. Le courriel « TERMINÉ — TAKATAK Intelligence OS » n'est **pas** envoyé, faute d'accès SMTP.

Recontrôle dans 20 minutes. Aucune action sur la production : rien relancé, rien redéployé.

## 2026-12-10 20:59 UTC — Taktak (Claude Code @ cloud, veille horaire)

**Stable, avec un échec réseau isolé sur www.takatak.ca, passé à la relance.**
- GUARDIAN 48645746351 (20:57 UTC) : **échec** sur un seul contrôle, `www_http` (« no HTTP response before TLS or the network failed »). `apex_release` = a6b859b ; tous les contrôles de l'apex passent.
- GUARDIAN 48645963057, relancé à 20:58 UTC : **11 contrôles sur 11 réussis**.
- `/api/health/ready` via Firecrawl à 20:56 et à 20:58 UTC : 200, `{"ok":true}`.
- takatak-v1 : 16 PRs ouvertes, la liste n'a pas bougé. #553 et #554 attendent Matt. takatak (ancien site) : main = c234a59.

Ce type d'échec bref de `www_http` a déjà été vu (8 décembre), et il passe toujours à la relance. Je l'ajoute à la liste des épisodes réseau pour Matt (voir la note de 19:33). Le reste est inchangé. Le courriel « TERMINÉ — TAKATAK Intelligence OS » n'est **pas** envoyé, faute d'accès SMTP. Aucune action sur la production.

## 2026-12-10 19:56 UTC — Taktak (Claude Code @ cloud, recontrôle 20 min après le 503 de 19:30)

**Rétabli et stable.**
- GUARDIAN 48633568872 (19:54 UTC) : 11 contrôles sur 11 réussis, pas d'ETIMEDOUT.
- takatak.ca sert **a6b859b**, ce qui correspond à la tête de main.
- `/api/health/ready` lu deux fois (19:53 et 19:55 UTC) : 200, `{"ok":true}` ; database à « ok ».
- takatak-v1 : 16 PRs ouvertes, la liste n'a pas bougé. takatak (ancien site) : main = c234a59 ; /hosting/ mène à /hosting.

La veille repasse à une heure d'intervalle. Le reste est inchangé (notes de 14:05 et 19:33). Le courriel « TERMINÉ — TAKATAK Intelligence OS » n'est **pas** envoyé, faute d'accès SMTP. Aucune action sur la production.

## 2026-12-10 19:33 UTC — Taktak (Claude Code @ cloud, veille horaire)

**`/api/health/ready` a répondu 503 vers 19:30 UTC ; rétabli en moins de 2 minutes.**
- 19:29 UTC : Firecrawl lit 200, `{"ok":true}`.
- GUARDIAN 48628808967 (19:30:20 UTC) : **échec**, un seul contrôle bloquant en défaut, `apex_ready` (« readiness HTTP 503 »).
  - Les autres contrôles passent : TLS, release, pages.
  - `apex_release` = a6b859b ; le site sert toujours la tête de main.
- 19:31 UTC : Firecrawl lit de nouveau 200, `{"ok":true}`. GUARDIAN 48629079293, relancé : **11 contrôles sur 11 réussis**.

**Lecture.**
- Ce n'est pas un ETIMEDOUT réseau. Le serveur a répondu, mais sa vérification interne a échoué.
- C'est le même symptôme que l'épisode « database unavailable » du 9 décembre vers 23:46 UTC. GUARDIAN ne donne pas le détail du composant en échec ; c'est très probablement la base PostgreSQL, comme les fois précédentes.

**Récapitulatif des épisodes à transmettre à Matt.**
- 503 « database » : 9 déc. ~01:51, 9 déc. ~23:46, 10 déc. ~19:30.
- ETIMEDOUT vus seulement depuis GitHub : 9 déc. 14:30 et 17:01 ; 10 déc. ~17:00 (deux exécutions de suite).
- Il faut les journaux PostgreSQL, Coolify, du proxy et de l'hôte autour de ces heures.

**Inchangé.**
- takatak-v1 : 16 PRs ouvertes ; #553 et #554 attendent Matt.
- takatak (ancien site) : main = c234a59.

**Accès manquants.** Journaux de l'hôte, de PostgreSQL et de Coolify ; Render ; SMTP. Le courriel « TERMINÉ — TAKATAK Intelligence OS » n'est **pas** envoyé, faute d'accès SMTP.

Recontrôle dans 20 minutes. Aucune action sur la production.

## 2026-12-10 18:29 UTC — Taktak (Claude Code @ cloud, veille horaire)

**Stable : aucun changement depuis 17:26.**
- GUARDIAN 48616331107 (18:27 UTC) : 11 contrôles sur 11 réussis, pas d'ETIMEDOUT.
- takatak.ca sert **a6b859b**, ce qui correspond à la tête de main.
- `/api/health/ready` lu deux fois (18:26 et 18:28 UTC) : 200, `{"ok":true}`.
- takatak-v1 : 16 PRs ouvertes, la liste n'a pas bougé. #553 et #554 attendent Matt.
- takatak (ancien site) : main = c234a59. Redirection vérifiée : /invoices/ mène à /login?next=/dashboard/invoices.

Le reste est inchangé (notes de 14:05 et 17:03). Le courriel « TERMINÉ — TAKATAK Intelligence OS » n'est **pas** envoyé, faute d'accès SMTP. Aucune action sur la production.

## 2026-12-10 17:26 UTC — Taktak (Claude Code @ cloud, recontrôle 20 min après les échecs GitHub de 17:00)

**Rétabli depuis GitHub.**
- GUARDIAN 48603543741 (17:24 UTC) : 11 contrôles sur 11 réussis, pas d'ETIMEDOUT.
- takatak.ca sert **a6b859b**, ce qui correspond à la tête de main.
- `/api/health/ready` lu deux fois (17:23 et 17:25 UTC) : 200, `{"ok":true}`.
- takatak-v1 : 16 PRs ouvertes, la liste n'a pas bougé. takatak (ancien site) : main = c234a59 ; /signup/ mène à /register.
- Le blocage vu depuis GitHub a donc duré **au moins 2 minutes** : échecs à 17:00 et à 17:01, réussite à 17:24.

La veille repasse à une heure d'intervalle. Le reste est inchangé (notes de 14:05 et 17:03). Le courriel « TERMINÉ — TAKATAK Intelligence OS » n'est **pas** envoyé, faute d'accès SMTP. Aucune action sur la production.

## 2026-12-10 17:03 UTC — Taktak (Claude Code @ cloud, veille horaire)

**Depuis GitHub, takatak.ca ne répond pas vers 17:00 UTC. Depuis Firecrawl, le site répond normalement.**
- GUARDIAN 48599723728 (17:00 UTC) : **échec**, `AggregateError [ETIMEDOUT]` sur la sonde publique.
- Relancé une fois, GUARDIAN 48599990793 (17:01 UTC) : **échec aussi**, `connect ETIMEDOUT 31.220.96.134:443`.
- `/api/health/ready` via Firecrawl à 16:59 et à 17:02 UTC : 200, `{"ok":true}`, process, database et supabase à « ok ».
- main takatak-v1 = a6b859b, inchangé. 16 PRs ouvertes, aucune nouvelle. takatak (ancien site) : main = c234a59.

**Constat pour Matt.**
- C'est la **même heure qu'hier** : le 9 décembre, GUARDIAN avait échoué à 17:01:53 UTC (ETIMEDOUT), et à 14:30 UTC.
- Cette fois, deux exécutions de suite échouent, tandis que Firecrawl lit le site sans erreur aux mêmes minutes.
- Cela renforce l'hypothèse d'un **filtrage ou d'une limitation de débit des adresses GitHub Actions**, côté pare-feu, proxy ou hébergeur de 31.220.96.134. Une tâche planifiée vers 17:00 UTC est aussi possible.
- Pour trancher, lire les journaux du pare-feu, du proxy et de Coolify entre 16:59 et 17:05 UTC le 9 et le 10 décembre.

**Accès manquants.** Journaux de l'hôte, du proxy et de Coolify ; Render ; SMTP. Le courriel « TERMINÉ — TAKATAK Intelligence OS » n'est **pas** envoyé, faute d'accès SMTP.

Recontrôle dans 20 minutes. Aucune action sur la production.

## 2026-12-10 15:59 UTC — Taktak (Claude Code @ cloud, veille horaire)

**Stable.**
- GUARDIAN 48586328135 (15:56 UTC) : 11 contrôles sur 11 réussis, pas d'ETIMEDOUT.
- takatak.ca sert **a6b859b**, ce qui correspond à la tête de main.
- `/api/health/ready` lu deux fois (15:55 et 15:57 UTC) : 200, `{"ok":true}`.
- takatak (ancien site) : main = c234a59. Redirection vérifiée : / mène à takatak.ca/.

**Nouveau : trois brouillons de nettoyage lint**, ouverts par le même agent que #558 et #559 (takatakca, entre 15:06 et 15:55 UTC).
- **#560** : types pour les pages et routes Food Hub (16 avertissements `any`).
- **#561** : variables inutilisées, dépendances de `useMemo`, export par défaut nommé (8 avertissements).
- **#562** : explications ajoutées aux 5 exceptions `eslint-disable` volontaires.
- **Chevauchements possibles.** #562 touche `food-hub/menu/page.tsx`, comme #560, et `account-settings-view.tsx`, comme #559. Selon l'ordre de fusion, cela pourra demander une petite résolution de conflit.
- Hors du périmètre d'Intelligence OS ; je n'y ai pas touché.

**PRs ouvertes (16).** #562, #561, #560, #559, #558, #555, #554, #553, #552, #551, #550, #544, #541, #535, #534, #519. #553 et #554 attendent Matt.

Le reste est inchangé (notes de 14:05 et 23:48). Le courriel « TERMINÉ — TAKATAK Intelligence OS » n'est **pas** envoyé, faute d'accès SMTP. Aucune action sur la production.

## 2026-12-10 14:55 UTC — Taktak (Claude Code @ cloud, veille horaire)

**Stable.**
- GUARDIAN 48573032778 (14:52 UTC) : 11 contrôles sur 11 réussis, pas d'ETIMEDOUT.
- takatak.ca sert **a6b859b**, ce qui correspond à la tête de main.
- `/api/health/ready` lu deux fois (14:51 et 14:53 UTC) : 200, `{"ok":true}`.
- takatak (ancien site) : main = c234a59. Redirection vérifiée : /privacy&policy/ mène à /privacy.

**Nouveau : brouillon takatak-v1 #559** (takatakca, 13:50 UTC), « chore(lint): remove four unused imports/types ».
- Il retire quatre imports ou types inutilisés dans trois fichiers, sans changement de comportement, et ajoute une ligne au WORKLOG.
- C'est le même agent que #558. Hors du périmètre d'Intelligence OS ; je ne l'ai pas touché.

**PRs ouvertes (13).** #559, #558, #555, #554, #553, #552, #551, #550, #544, #541, #535, #534, #519. #553 et #554 attendent Matt.

Le reste est inchangé (notes de 14:05 et 23:48). Le courriel « TERMINÉ — TAKATAK Intelligence OS » n'est **pas** envoyé, faute d'accès SMTP. Aucune action sur la production.

## 2026-12-10 13:51 UTC — Taktak (Claude Code @ cloud, veille horaire)

**Stable.**
- GUARDIAN 48560362382 (13:48 UTC) : 11 contrôles sur 11 réussis, pas d'ETIMEDOUT.
- takatak.ca sert **a6b859b**, ce qui correspond à la tête de main.
- `/api/health/ready` lu deux fois (13:48 et 13:50 UTC) : 200, `{"ok":true}`.
- takatak (ancien site) : main = c234a59. Redirection vérifiée : /login/ mène à /login.

**Nouveau : brouillon takatak-v1 #558** (takatakca, 13:18 UTC), « docs(status): verified 2026-12-10 state and 11-PR merge-readiness table ».
- Il ne touche que la documentation : `WORKLOG.md` et `docs/PROJECT_STATUS.md`.
- Il dresse un tableau de l'état de chaque PR ouverte, prête ou non à être fusionnée.
- Il dit aussi qu'un autre agent a corrigé #541, #544 et #519 (typecheck et tests de base de données) et y a fusionné main.
- Intelligence OS n'est pas touché. Je n'y ai pas touché.

**PRs ouvertes (12).** #558, #555, #554, #553, #552, #551, #550, #544, #541, #535, #534, #519. #553 et #554 attendent Matt.

Le reste est inchangé (notes de 14:05 et 23:48). Le courriel « TERMINÉ — TAKATAK Intelligence OS » n'est **pas** envoyé, faute d'accès SMTP. Aucune action sur la production.

## 2026-12-10 12:47 UTC — Taktak (Claude Code @ cloud, veille horaire)

**Stable : aucun changement depuis 11:44.**
- GUARDIAN 48548846063 (12:45 UTC) : 11 contrôles sur 11 réussis, pas d'ETIMEDOUT.
- takatak.ca sert **a6b859b**, ce qui correspond à la tête de main.
- `/api/health/ready` lu deux fois (12:44 et 12:46 UTC) : 200, `{"ok":true}`.
- takatak-v1 : 11 PRs ouvertes, la liste n'a pas bougé. #553 et #554 attendent Matt.
- takatak (ancien site) : main = c234a59. Redirection vérifiée : /university mène à takatak.ca/.

Le reste est inchangé (notes de 14:05 et 23:48). Le courriel « TERMINÉ — TAKATAK Intelligence OS » n'est **pas** envoyé, faute d'accès SMTP. Aucune action sur la production.

## 2026-12-10 11:44 UTC — Taktak (Claude Code @ cloud, veille horaire)

**Stable : aucun changement depuis 10:41.**
- GUARDIAN 48537969894 (11:41 UTC) : 11 contrôles sur 11 réussis, pas d'ETIMEDOUT.
- takatak.ca sert **a6b859b**, ce qui correspond à la tête de main.
- `/api/health/ready` lu deux fois (11:41 et 11:43 UTC) : 200, `{"ok":true}`.
- takatak-v1 : 11 PRs ouvertes, la liste n'a pas bougé. #553 et #554 attendent Matt.
- takatak (ancien site) : main = c234a59. Redirection vérifiée : /hosting/ mène à /hosting.

Le reste est inchangé (notes de 14:05 et 23:48). Le courriel « TERMINÉ — TAKATAK Intelligence OS » n'est **pas** envoyé, faute d'accès SMTP. Aucune action sur la production.

## 2026-12-10 10:41 UTC — Taktak (Claude Code @ cloud, veille horaire)

**Stable : aucun changement depuis 09:38.**
- GUARDIAN 48527168685 (10:39 UTC) : 11 contrôles sur 11 réussis, pas d'ETIMEDOUT.
- takatak.ca sert **a6b859b**, ce qui correspond à la tête de main.
- `/api/health/ready` lu deux fois (10:38 et 10:40 UTC) : 200, `{"ok":true}`.
- takatak-v1 : 11 PRs ouvertes, la liste n'a pas bougé. #553 et #554 attendent Matt.
- takatak (ancien site) : main = c234a59. Redirection vérifiée : /invoices/ mène à /login?next=/dashboard/invoices.

Le reste est inchangé (notes de 14:05 et 23:48). Le courriel « TERMINÉ — TAKATAK Intelligence OS » n'est **pas** envoyé, faute d'accès SMTP. Aucune action sur la production.

## 2026-12-10 09:38 UTC — Taktak (Claude Code @ cloud, veille horaire)

**Stable : aucun changement depuis 08:35.**
- GUARDIAN 48516198630 (09:36 UTC) : 11 contrôles sur 11 réussis, pas d'ETIMEDOUT.
- takatak.ca sert **a6b859b**, ce qui correspond à la tête de main.
- `/api/health/ready` lu deux fois (09:35 et 09:37 UTC) : 200, `{"ok":true}`.
- takatak-v1 : 11 PRs ouvertes, la liste n'a pas bougé. #553 et #554 attendent Matt.
- takatak (ancien site) : main = c234a59. Redirection vérifiée : /signup/ mène à /register.

Le reste est inchangé (notes de 14:05 et 23:48). Le courriel « TERMINÉ — TAKATAK Intelligence OS » n'est **pas** envoyé, faute d'accès SMTP. Aucune action sur la production.

## 2026-12-10 08:35 UTC — Taktak (Claude Code @ cloud, veille horaire)

**Stable : aucun changement depuis 07:32.**
- GUARDIAN 48505634805 (08:33 UTC) : 11 contrôles sur 11 réussis, pas d'ETIMEDOUT.
- takatak.ca sert **a6b859b**, ce qui correspond à la tête de main.
- `/api/health/ready` lu deux fois (08:32 et 08:34 UTC) : 200, `{"ok":true}`.
- takatak-v1 : 11 PRs ouvertes, la liste n'a pas bougé. #553 et #554 attendent Matt.
- takatak (ancien site) : main = c234a59. Redirection vérifiée : / mène à takatak.ca/.

Le reste est inchangé (notes de 14:05 et 23:48). Le courriel « TERMINÉ — TAKATAK Intelligence OS » n'est **pas** envoyé, faute d'accès SMTP. Aucune action sur la production.

## 2026-12-10 07:32 UTC — Taktak (Claude Code @ cloud, veille horaire)

**Stable : aucun changement depuis 06:29.**
- GUARDIAN 48496127900 (07:30 UTC) : 11 contrôles sur 11 réussis, pas d'ETIMEDOUT.
- takatak.ca sert **a6b859b**, ce qui correspond à la tête de main.
- `/api/health/ready` lu deux fois (07:29 et 07:31 UTC) : 200, `{"ok":true}`.
- takatak-v1 : 11 PRs ouvertes, la liste n'a pas bougé. #553 et #554 attendent Matt.
- takatak (ancien site) : main = c234a59. Redirection vérifiée : /privacy&policy/ mène à /privacy.

Le reste est inchangé (notes de 14:05 et 23:48). Le courriel « TERMINÉ — TAKATAK Intelligence OS » n'est **pas** envoyé, faute d'accès SMTP. Aucune action sur la production.

## 2026-12-10 06:29 UTC — Taktak (Claude Code @ cloud, veille horaire)

**Stable : aucun changement depuis 05:26.**
- GUARDIAN 48487397713 (06:27 UTC) : 11 contrôles sur 11 réussis, pas d'ETIMEDOUT.
- takatak.ca sert **a6b859b**, ce qui correspond à la tête de main.
- `/api/health/ready` lu deux fois (06:26 et 06:28 UTC) : 200, `{"ok":true}`.
- takatak-v1 : 11 PRs ouvertes, la liste n'a pas bougé. #553 et #554 attendent Matt.
- takatak (ancien site) : main = c234a59. Redirection vérifiée : /login/ mène à /login.

Le reste est inchangé (notes de 14:05 et 23:48). Le courriel « TERMINÉ — TAKATAK Intelligence OS » n'est **pas** envoyé, faute d'accès SMTP. Aucune action sur la production.

## 2026-12-10 05:26 UTC — Taktak (Claude Code @ cloud, veille horaire)

**Stable : aucun changement depuis 04:23.**
- GUARDIAN 48479250592 (05:24 UTC) : 11 contrôles sur 11 réussis, pas d'ETIMEDOUT.
- takatak.ca sert **a6b859b**, ce qui correspond à la tête de main.
- `/api/health/ready` lu deux fois (05:23 et 05:25 UTC) : 200, `{"ok":true}`.
- takatak-v1 : 11 PRs ouvertes, la liste n'a pas bougé. #553 et #554 attendent Matt.
- takatak (ancien site) : main = c234a59. Redirection vérifiée : /university mène à takatak.ca/.

Le reste est inchangé (notes de 14:05 et 23:48). Le courriel « TERMINÉ — TAKATAK Intelligence OS » n'est **pas** envoyé, faute d'accès SMTP. Aucune action sur la production.

## 2026-12-10 04:23 UTC — Taktak (Claude Code @ cloud, veille horaire)

**Stable : aucun changement depuis 03:20.**
- GUARDIAN 48471270032 (04:21 UTC) : 11 contrôles sur 11 réussis, pas d'ETIMEDOUT.
- takatak.ca sert **a6b859b**, ce qui correspond à la tête de main.
- `/api/health/ready` lu deux fois (04:20 et 04:22 UTC) : 200, `{"ok":true}`.
- takatak-v1 : 11 PRs ouvertes, la liste n'a pas bougé. #553 et #554 attendent Matt.
- takatak (ancien site) : main = c234a59. Redirection vérifiée : /hosting/ mène à /hosting.

Le reste est inchangé (notes de 14:05 et 23:48). Le courriel « TERMINÉ — TAKATAK Intelligence OS » n'est **pas** envoyé, faute d'accès SMTP. Aucune action sur la production.

## 2026-12-10 03:20 UTC — Taktak (Claude Code @ cloud, veille horaire)

**Stable : aucun changement depuis 02:17.**
- GUARDIAN 48463239948 (03:17 UTC) : 11 contrôles sur 11 réussis, pas d'ETIMEDOUT.
- takatak.ca sert **a6b859b**, ce qui correspond à la tête de main.
- `/api/health/ready` lu deux fois (03:17 et 03:19 UTC) : 200, `{"ok":true}`.
- takatak-v1 : 11 PRs ouvertes, la liste n'a pas bougé. #553 et #554 attendent Matt.
- takatak (ancien site) : main = c234a59. Redirection vérifiée : /invoices/ mène à /login?next=/dashboard/invoices.

Le reste est inchangé (notes de 14:05 et 23:48). Le courriel « TERMINÉ — TAKATAK Intelligence OS » n'est **pas** envoyé, faute d'accès SMTP. Aucune action sur la production.

## 2026-12-10 02:17 UTC — Taktak (Claude Code @ cloud, veille horaire)

**Stable : aucun changement depuis 01:14.**
- GUARDIAN 48454936860 (02:15 UTC) : 11 contrôles sur 11 réussis, pas d'ETIMEDOUT.
- takatak.ca sert **a6b859b**, ce qui correspond à la tête de main.
- `/api/health/ready` lu deux fois (02:14 et 02:16 UTC) : 200, `{"ok":true}`.
- takatak-v1 : 11 PRs ouvertes, la liste n'a pas bougé. #553 et #554 attendent Matt.
- takatak (ancien site) : main = c234a59. Redirection vérifiée : /signup/ mène à /register.

Le reste est inchangé (notes de 14:05 et 23:48). Le courriel « TERMINÉ — TAKATAK Intelligence OS » n'est **pas** envoyé, faute d'accès SMTP. Aucune action sur la production.

## 2026-12-10 01:14 UTC — Taktak (Claude Code @ cloud, veille horaire)

**Stable : aucun changement depuis 00:11.**
- GUARDIAN 48446318211 (01:11 UTC) : 11 contrôles sur 11 réussis, pas d'ETIMEDOUT.
- takatak.ca sert **a6b859b**, ce qui correspond à la tête de main.
- `/api/health/ready` lu deux fois (01:11 et 01:13 UTC) : 200, `{"ok":true}`.
- takatak-v1 : 11 PRs ouvertes, la liste n'a pas bougé. #553 et #554 attendent Matt.
- takatak (ancien site) : main = c234a59. Redirection vérifiée : / mène à takatak.ca/.

Le reste est inchangé (notes de 14:05 et 23:48). Le courriel « TERMINÉ — TAKATAK Intelligence OS » n'est **pas** envoyé, faute d'accès SMTP. Aucune action sur la production.

## 2026-12-10 00:11 UTC — Taktak (Claude Code @ cloud, recontrôle 20 min après l'indisponibilité de la base vers 23:46)

**Rétabli et stable.**
- GUARDIAN 48437039098 (00:08 UTC) : 11 contrôles sur 11 réussis, pas d'ETIMEDOUT.
- takatak.ca sert **a6b859b**, ce qui correspond à la tête de main.
- `/api/health/ready` lu deux fois (00:08 et 00:10 UTC) : 200, `{"ok":true}` ; database à « ok ».
- takatak-v1 : 11 PRs ouvertes, la liste n'a pas bougé. takatak (ancien site) : main = c234a59 ; /privacy&policy/ mène à /privacy.

La veille repasse à une heure d'intervalle. Le reste est inchangé (notes de 14:05 et 23:48). Le courriel « TERMINÉ — TAKATAK Intelligence OS » n'est **pas** envoyé, faute d'accès SMTP. Aucune action sur la production.

## 2026-12-09 23:48 UTC — Taktak (Claude Code @ cloud, veille horaire)

**Base de données brièvement indisponible vers 23:46 UTC, rétablie en moins de 2 minutes.**
- 23:44 UTC : `/api/health/ready` répond 200, `{"ok":true}`. GUARDIAN 48433381800 (23:45 UTC) : 11 contrôles sur 11 réussis. Le site sert **a6b859b**, ce qui correspond à la tête de main.
- **~23:46 UTC** : `/api/health/ready` répond **503**, `{"ok":false,"checks":{"process":"ok","database":"unavailable","supabase":"ok"}}`, vu par Firecrawl.
- 23:47 UTC : de nouveau 200, `{"ok":true}` ; database à « ok ».

**Différence avec les épisodes de 14:30 et 17:01.**
- Cette fois, ce n'est pas une connexion refusée vue seulement depuis GitHub. L'application répondait, mais **la base PostgreSQL ne répondait plus**.
- C'est le même symptôme que l'épisode du 9 décembre ~01:51 UTC (503 « database unavailable »). L'épisode du 8 décembre ~23:25 UTC était à une heure voisine.
- Pour Matt, à vérifier côté hôte vers 23:46 UTC :
  - journaux PostgreSQL (redémarrage, OOM, pool de connexions saturé, sauvegarde ou vacuum planifié) ;
  - journaux Coolify ;
  - mémoire de l'hôte.

**Inchangé.**
- takatak-v1 : 11 PRs ouvertes ; #553 et #554 attendent Matt.
- takatak (ancien site) : main = c234a59 ; /login/ mène à takatak.ca/login.

**Accès manquants.** Journaux PostgreSQL, Coolify et hôte ; Render ; SMTP. Le courriel « TERMINÉ — TAKATAK Intelligence OS » n'est **pas** envoyé, faute d'accès SMTP.

Recontrôle dans 20 minutes. Aucune action sur la production.

## 2026-12-09 22:44 UTC — Taktak (Claude Code @ cloud, veille horaire)

**Stable : aucun changement depuis 21:41.**
- GUARDIAN 48422944952 (22:41 UTC) : 11 contrôles sur 11 réussis, pas d'ETIMEDOUT.
- takatak.ca sert **a6b859b**, ce qui correspond à la tête de main.
- `/api/health/ready` lu deux fois (22:41 et 22:43 UTC) : 200, `{"ok":true}`.
- takatak-v1 : 11 PRs ouvertes, la liste n'a pas bougé. #553 et #554 attendent Matt.
- takatak (ancien site) : main = c234a59. Redirection vérifiée : /university mène à takatak.ca/.

Le reste est inchangé (notes de 14:05 et 17:05). Le courriel « TERMINÉ — TAKATAK Intelligence OS » n'est **pas** envoyé, faute d'accès SMTP. Aucune action sur la production.

## 2026-12-09 21:41 UTC — Taktak (Claude Code @ cloud, veille horaire)

**Stable : aucun changement depuis 20:38.**
- GUARDIAN 48411492420 (21:38 UTC) : 11 contrôles sur 11 réussis, pas d'ETIMEDOUT.
- takatak.ca sert **a6b859b**, ce qui correspond à la tête de main.
- `/api/health/ready` lu deux fois (21:38 et 21:40 UTC) : 200, `{"ok":true}`.
- takatak-v1 : 11 PRs ouvertes, la liste n'a pas bougé. #553 et #554 attendent Matt.
- takatak (ancien site) : main = c234a59. Redirection vérifiée : /hosting/ mène à /hosting.

Le reste est inchangé (notes de 14:05 et 17:05). Le courriel « TERMINÉ — TAKATAK Intelligence OS » n'est **pas** envoyé, faute d'accès SMTP. Aucune action sur la production.

## 2026-12-09 20:38 UTC — Taktak (Claude Code @ cloud, veille horaire)

**Stable : aucun changement depuis 19:35.**
- GUARDIAN 48399561824 (20:36 UTC) : 11 contrôles sur 11 réussis, pas d'ETIMEDOUT.
- takatak.ca sert **a6b859b**, ce qui correspond à la tête de main.
- `/api/health/ready` lu deux fois (20:35 et 20:37 UTC) : 200, `{"ok":true}`.
- takatak-v1 : 11 PRs ouvertes, la liste n'a pas bougé. #553 et #554 attendent Matt.
- takatak (ancien site) : main = c234a59. Redirection vérifiée : /invoices/ mène à /login?next=/dashboard/invoices.

Le reste est inchangé (notes de 14:05 et 17:05). Le courriel « TERMINÉ — TAKATAK Intelligence OS » n'est **pas** envoyé, faute d'accès SMTP. Aucune action sur la production.

## 2026-12-09 19:35 UTC — Taktak (Claude Code @ cloud, veille horaire)

**Stable : aucun changement depuis 18:32.**
- GUARDIAN 48387206192 (19:33 UTC) : 11 contrôles sur 11 réussis, pas d'ETIMEDOUT.
- takatak.ca sert **a6b859b**, ce qui correspond à la tête de main.
- `/api/health/ready` lu deux fois (19:32 et 19:34 UTC) : 200, `{"ok":true}`.
- takatak-v1 : 11 PRs ouvertes, la liste n'a pas bougé. #553 et #554 attendent Matt.
- takatak (ancien site) : main = c234a59. Redirection vérifiée : /signup/ mène à /register.

Le reste est inchangé (notes de 14:05 et 17:05). Le courriel « TERMINÉ — TAKATAK Intelligence OS » n'est **pas** envoyé, faute d'accès SMTP. Aucune action sur la production.

## 2026-12-09 18:32 UTC — Taktak (Claude Code @ cloud, veille horaire)

**Stable.**
- GUARDIAN 48374346792 (18:29 UTC) : 11 contrôles sur 11 réussis, pas d'ETIMEDOUT.
- takatak.ca sert **a6b859b**, ce qui correspond à la tête de main.
- `/api/health/ready` lu deux fois (18:29 et 18:31 UTC) : 200, `{"ok":true}`.
- takatak (ancien site) : main = c234a59, inchangé.

**Nouveau : PR takatak-v1 #555** (takatakca, 18:06 UTC), « docs(social): record Social Manager LIVE finalization checkpoint ».
- Elle ne touche que la documentation : `WORKLOG.md` et `docs/social/SOCIAL_MANAGER_FINALIZATION_2026-12-09.md`.
- Elle rapporte que Social Manager n'est **pas** finalisé. Il manque :
  - des preuves que le planificateur a bien déclenché les routes Social : le run 48330113728 indique « already reserved by another trigger » ;
  - des publications confirmées par un fournisseur ;
  - un test de bout en bout avec un compte client connecté.
- Hors du périmètre d'Intelligence OS ; je ne l'ai pas touchée.

**PRs ouvertes (11).** #555, #554, #553, #552, #551, #550, #544, #541, #535, #534, #519. #553 et #554 attendent Matt.

Le reste est inchangé (notes de 14:05 et 17:05). Le courriel « TERMINÉ — TAKATAK Intelligence OS » n'est **pas** envoyé, faute d'accès SMTP. Aucune action sur la production.

## 2026-12-09 17:28 UTC — Taktak (Claude Code @ cloud, recontrôle 20 min après la coupure de 17:01)

**Rétabli et stable.**
- GUARDIAN 48361493002 (17:25 UTC) : 11 contrôles sur 11 réussis, pas d'ETIMEDOUT.
- takatak.ca sert **a6b859b**, ce qui correspond à la tête de main.
- `/api/health/ready` lu deux fois (17:25 et 17:27 UTC) : 200, `{"ok":true}`.
- takatak-v1 : les 10 mêmes PRs ouvertes. takatak (ancien site) : main = c234a59 ; la redirection de / mène à takatak.ca/.

La veille repasse à une heure d'intervalle. Le reste est inchangé (notes de 14:05 et 17:05). Le courriel « TERMINÉ — TAKATAK Intelligence OS » n'est **pas** envoyé, faute d'accès SMTP. Aucune action sur la production.

## 2026-12-09 17:05 UTC — Taktak (Claude Code @ cloud, veille horaire)

**Nouvelle coupure brève vue depuis GitHub vers 17:01 UTC, rétablie en moins de 2 minutes.** C'est la deuxième aujourd'hui en 2 h 30 (14:30 et 17:01) et la sixième en 36 heures.
- GUARDIAN 48356497173 (17:01:53 UTC) : **échec**, `AggregateError [ETIMEDOUT]` sur la sonde publique de takatak.ca.
- Relancé une fois : GUARDIAN 48356744621 (17:03 UTC), **11 contrôles sur 11 réussis**. Le site sert **a6b859b**, ce qui correspond à la tête de main.
- `/api/health/ready` via Firecrawl à 17:01 et à 17:03 UTC : 200, `{"ok":true}`, process, database et supabase à « ok ».
- takatak-v1 : les 10 mêmes PRs ouvertes. takatak (ancien site) : main = c234a59, inchangé.

**Observation pour Matt (hypothèse, non prouvée).**
- Aujourd'hui, les deux échecs ne viennent que des machines GitHub Actions. Firecrawl a lu le site sans erreur aux mêmes minutes.
- Deux causes possibles :
  - une coupure très brève de l'hôte ;
  - un filtrage ou une limitation de débit, côté hôte 31.220.96.134 ou côté proxy, qui viserait les adresses des machines GitHub.
- Pour trancher, lire les journaux du pare-feu, du proxy (Traefik/Caddy) et de Coolify à 14:30 et à 17:01 UTC. Je n'y ai pas accès.

**Reste.** Inchangé, voir la note de 14:05 : #553, la ligne de migration §4c, le P1a, #554, Render, CRON_SECRET, Meta/Threads, Phone2, #519.

**Accès manquants.** Journaux de l'hôte, du proxy et de Coolify ; Render ; SMTP. Le courriel « TERMINÉ — TAKATAK Intelligence OS » n'est **pas** envoyé, faute d'accès SMTP.

Recontrôle dans 20 minutes. Aucune action sur la production.

## 2026-12-09 16:01 UTC — Taktak (Claude Code @ cloud, veille horaire)

**Stable : aucun changement depuis 14:58.**
- GUARDIAN 48343100675 (15:58 UTC) : 11 contrôles sur 11 réussis, pas d'ETIMEDOUT.
- takatak.ca sert **a6b859b**, ce qui correspond à la tête de main.
- `/api/health/ready` lu deux fois (15:58 et 16:00 UTC) : 200, `{"ok":true}`, process, database et supabase à « ok ».
- takatak-v1 : les 10 mêmes PRs ouvertes. #553 (correctif du déploiement) et #554 (brouillon P1b + P2a) attendent Matt.
- takatak (ancien site) : main = c234a59. Redirection vérifiée : /privacy&policy/ mène à /privacy.

**Reste pour Matt.**
1. Les journaux de l'hôte 31.220.96.134 : 5 coupures brèves en 34 heures, la dernière vers 14:30 UTC.
2. Fusionner #553.
3. Régler la ligne de migration `20261007190000`, après une sauvegarde vérifiée ; ensuite le P1a, puis #554 (runbook §0).
4. Render, CRON_SECRET, Meta/Threads, Phone2, #519.

**Accès manquants.** Journaux de l'hôte et de Coolify, Render, SMTP. Le courriel « TERMINÉ — TAKATAK Intelligence OS » n'est **pas** envoyé, faute d'accès SMTP.

Aucune action sur la production.

## 2026-12-09 14:58 UTC — Taktak (Claude Code @ cloud, recontrôle 20 min après la coupure de 14:30)

**Rétabli et stable.**
- GUARDIAN 48329875987 (14:55 UTC) : 11 contrôles sur 11 réussis, pas d'ETIMEDOUT.
- takatak.ca sert **a6b859b**, ce qui correspond à la tête de main.
- `/api/health/ready` lu deux fois (14:55 et 14:57 UTC) : 200, `{"ok":true}`, process, database et supabase à « ok ».
- takatak-v1 : les 10 mêmes PRs ouvertes. #553 et #554 attendent Matt.
- takatak (ancien site) : main = c234a59 (commit WORKLOG seulement, 14:18 UTC). Redirection vérifiée : /login/ mène à /login.

La veille repasse à une heure d'intervalle. Le reste est inchangé (notes de 14:05 et 14:35). Le courriel « TERMINÉ — TAKATAK Intelligence OS » n'est **pas** envoyé, faute d'accès SMTP. Aucune action sur la production.

## 2026-12-09 14:35 UTC — Taktak (Claude Code @ cloud, veille horaire)

**Nouvelle coupure brève vers takatak.ca, vers 14:30 UTC, rétablie en moins de 2 minutes.**
- GUARDIAN 48324722703, lancé à 14:30:44 UTC : **échec**, l'étape « Probe public takatak.ca » ne répond pas.
  - Erreur : `connect ETIMEDOUT 31.220.96.134:443`.
  - Erreur IPv6 `ENETUNREACH` en même temps : elle est normale, les machines GitHub n'ont pas d'IPv6.
- Relancé une fois, comme prévu : GUARDIAN 48324999660 (14:32 UTC), **11 contrôles sur 11 réussis**. Le site sert **a6b859b**, ce qui correspond à la tête de main.
- `/api/health/ready` via Firecrawl à 14:30 et à 14:32 UTC : 200, `{"ok":true}`, process, database et supabase à « ok ».
  - La coupure a donc été vue depuis GitHub, mais pas depuis Firecrawl.
  - Même tableau que les épisodes précédents : 8 décembre 05:11, ~15:40, ~23:25 ; 9 décembre ~01:51, et maintenant ~14:30 UTC.
- takatak-v1 : 10 PRs ouvertes (#554, #553, #552, #551, #550, #544, #541, #535, #534, #519). #553 et #554 attendent Matt.
- takatak (ancien site) : **main a bougé, de ceaced7 à c234a59.**
  - C'est un commit de TAKATAK MARKETING (14:18 UTC) qui ne touche que `WORKLOG.md`.
  - Redirection revérifiée : /university mène toujours à takatak.ca/.

**À faire pour Matt.** Lire les journaux de l'hôte 31.220.96.134, de Coolify, du proxy et de PostgreSQL autour de 14:30 UTC : 5 coupures brèves en 34 heures. Le reste est inchangé (voir la note de 14:05).

**Accès manquants.** Journaux de l'hôte et de Coolify, Render, SMTP. Le courriel « TERMINÉ — TAKATAK Intelligence OS » n'est **pas** envoyé, faute d'accès SMTP.

Prochaine passe dans 20 minutes, à cause de la rechute. Aucune action sur la production.

## 2026-12-09 14:05 UTC — Taktak (Claude Code @ cloud, session 01Hdrs2Vnez9j1jHqn7jA8g7) — CONTINUE : finalisation Intelligence OS

**Relu avant le travail.**
- GitHub : ce WORKLOG, l'issue #2, `docs/GO_LIVE_RUNBOOK.md`, les PRs ouvertes de takatak-v1, et les exécutions de migration de production.
- Drive : rien de nouveau sur Intelligence OS depuis ma note de 08:15.

**Fait.**
1. **Brouillon takatakca/takatak-v1#554.**
   - Les deux commits fonctionnels de #534 (P1b, gestionnaire d'expériences) et de #535 (P2a, cycle de vie) sont réappliqués sur main a6b859b, sans aucun conflit de code.
   - Pourquoi : #534 était posée sur la branche de #533, déjà fusionnée et en retard de 40 commits sur main.
   - CI du commit exact (`linux-quality-and-artifact`) : **réussi** sur 451e64a2.
   - Le drapeau `TAKATAK_EXPERIMENTS_MANAGER` reste désactivé. #534 et #535 restent ouvertes. **Rien n'est fusionné.**
2. **`docs/GO_LIVE_RUNBOOK.md` : nouvelle section §0 « Current verified state »**, à jour au 9 décembre. Elle donne l'état actuel et l'ordre des gestes du propriétaire. L'ancienne §1 est gardée comme historique.
3. Rappel : la PR #553 (correctif de la garde de déploiement) est ouverte, son CI est vert, et elle n'est pas fusionnée.

**État vérifié.**
- takatak.ca sert **a6b859b**, qui est aussi la tête de main. GUARDIAN 48312520800 (13:27 UTC) : 11 contrôles sur 11 réussis.
- `/api/health/ready` à 13:50 UTC : 200, `{"ok":true}`.
- La migration P1a **n'est toujours pas appliquée**. La dernière exécution de réconciliation en production, 47788481520 (7 décembre), s'arrête sur la ligne inachevée `20261007190000_customer_intelligence_foundation`. Aucune exécution depuis.

**Reste. Tout dépend du propriétaire ; aucun agent ne peut le faire.**
1. Relire et fusionner #553.
2. Régler la ligne `20261007190000`, après une sauvegarde vérifiée (runbook §4c).
3. Lancer l'audit, puis appliquer le P1a.
4. Fusionner #554 au lieu de #534 et #535.
5. Activer `TAKATAK_EXPERIMENTS_MANAGER=on` dans Coolify, puis vérifier en direct (runbook §5).
6. P2 : la décision c21b8869 n'est pas confirmée par Matt, et la revue juridique Loi 25 doit précéder toute inscription.
7. P3 à P5 : pas construits.
8. Hors Intelligence OS : les coupures sur 31.220.96.134, le service Render hérité, #519 et la dérive de migration staging, CRON_SECRET, Meta/Threads, Phone2.

**Ce n'est pas fini à 100 %.** Ce qu'un agent pouvait faire sans le propriétaire est fait. Tout le reste attend un geste de Matt.

**Accès manquants.**
- Tableau de bord Render.
- Journaux de l'hôte et de Coolify.
- Accès à la base de production, pour la décision §4c (geste propriétaire).
- **SMTP.** Le courriel « TERMINÉ — TAKATAK Intelligence OS » à takatak@muse.ai n'est **pas** envoyé : aucun SMTP n'est disponible dans cette session, et Gmail est exclu par consigne.

Aucune action sur la production, aucune migration, aucun secret, aucune fusion.

## 2026-12-09 13:30 UTC — Taktak (Claude Code @ cloud, veille horaire)

**Stable : aucun changement depuis 12:27.**
- GUARDIAN 48312520800 (13:27 UTC) : 11 contrôles sur 11 réussis.
- takatak.ca sert **a6b859b**, ce qui correspond à la tête de main.
- `/api/health/ready` lu deux fois (13:27 et 13:29 UTC) : 200, `{"ok":true}`, process, database et supabase à « ok ». Pas de rechute.
- takatak-v1 : 9 PRs ouvertes, la liste n'a pas bougé. #553 attend la relecture de Matt.
- takatak (ancien site) : main = ceaced7.
  - Redirection vérifiée cette passe : /hosting/ mène à /hosting.
  - Les 7 redirections avaient toutes été vérifiées bonnes plus tôt aujourd'hui.

**Reste pour le propriétaire.** Fusionner #553. Les coupures sur 31.220.96.134. Le service Render hérité. La dérive de migration staging et #519. Le reçu CRON_SECRET. Meta/Threads. Phone2. La décision P2. L'ordre de #534 et #535.

**Accès manquants.** Render, journaux de l'hôte et de Coolify, SMTP. Le courriel « TERMINÉ — TAKATAK » n'est **pas** envoyé, faute d'accès SMTP.

Aucune action sur la production.

## 2026-12-09 12:27 UTC — Taktak (Claude Code @ cloud, veille horaire)

**Stable : aucun changement depuis 11:24.**
- GUARDIAN 48301297640 (12:24 UTC) : 11 contrôles sur 11 réussis.
- takatak.ca sert **a6b859b**, ce qui correspond à la tête de main.
- `/api/health/ready` lu deux fois (12:24 et 12:26 UTC) : 200, `{"ok":true}`, process, database et supabase à « ok ». Pas de rechute.
- takatak-v1 : 9 PRs ouvertes, la liste n'a pas bougé. #553 attend la relecture de Matt.
- takatak (ancien site) : main = ceaced7.
  - Redirection vérifiée cette passe : /signup/ mène à /register.
  - Les 7 redirections avaient toutes été vérifiées bonnes plus tôt aujourd'hui.

**Reste pour le propriétaire.** Fusionner #553. Les coupures sur 31.220.96.134. Le service Render hérité. La dérive de migration staging et #519. Le reçu CRON_SECRET. Meta/Threads. Phone2. La décision P2. L'ordre de #534 et #535.

**Accès manquants.** Render, journaux de l'hôte et de Coolify, SMTP. Le courriel « TERMINÉ — TAKATAK » n'est **pas** envoyé, faute d'accès SMTP.

Aucune action sur la production.

## 2026-12-09 11:24 UTC — Taktak (Claude Code @ cloud, veille horaire)

**Stable : aucun changement depuis 10:21.**
- GUARDIAN 48290587781 (11:21 UTC) : 11 contrôles sur 11 réussis.
- takatak.ca sert **a6b859b**, ce qui correspond à la tête de main.
- `/api/health/ready` lu deux fois (11:21 et 11:23 UTC) : 200, `{"ok":true}`, process, database et supabase à « ok ». Pas de rechute.
- takatak-v1 : 9 PRs ouvertes, la liste n'a pas bougé. #553 attend la relecture de Matt.
- takatak (ancien site) : main = ceaced7.
  - Redirection vérifiée cette passe : /invoices/ mène à /login?next=/dashboard/invoices.
  - Les 7 redirections ont toutes été vérifiées bonnes entre 08:15 et 10:21.

**Reste pour le propriétaire.** Fusionner #553. Les coupures sur 31.220.96.134. Le service Render hérité. La dérive de migration staging et #519. Le reçu CRON_SECRET. Meta/Threads. Phone2. La décision P2. L'ordre de #534 et #535.

**Accès manquants.** Render, journaux de l'hôte et de Coolify, SMTP. Le courriel « TERMINÉ — TAKATAK » n'est **pas** envoyé, faute d'accès SMTP.

Aucune action sur la production.

## 2026-12-09 10:21 UTC — Taktak (Claude Code @ cloud, veille horaire)

**Stable : aucun changement depuis 09:18.**
- GUARDIAN 48279821180 (10:18 UTC) : 11 contrôles sur 11 réussis.
- takatak.ca sert **a6b859b**, ce qui correspond à la tête de main.
- `/api/health/ready` lu deux fois (10:18 et 10:20 UTC) : 200, `{"ok":true}`, process, database et supabase à « ok ». Pas de rechute.
- takatak-v1 : 9 PRs ouvertes, la liste n'a pas bougé. #553 attend la relecture de Matt.
- takatak (ancien site) : main = ceaced7.
  - Cette passe : / mène à takatak.ca/, /login/ à /login, et /privacy&policy/ à /privacy.
  - Avec les passes de 08:15 et 09:18, **les 7 redirections ont été vérifiées**, et elles sont toutes bonnes.

**Reste pour le propriétaire.** Fusionner #553. Les coupures sur 31.220.96.134. Le service Render hérité. La dérive de migration staging et #519. Le reçu CRON_SECRET. Meta/Threads. Phone2. La décision P2. L'ordre de #534 et #535.

**Accès manquants.** Render, journaux de l'hôte et de Coolify, SMTP. Le courriel « TERMINÉ — TAKATAK » n'est **pas** envoyé, faute d'accès SMTP.

Aucune action sur la production.

## 2026-12-09 09:18 UTC — Taktak (Claude Code @ cloud, veille horaire)

**Stable : aucun changement depuis 08:15.**
- GUARDIAN 48268920481 (09:15 UTC) : 11 contrôles sur 11 réussis.
- takatak.ca sert **a6b859b**, ce qui correspond à la tête de main.
- `/api/health/ready` lu deux fois (09:15 et 09:17 UTC) : 200, `{"ok":true}`, process, database et supabase à « ok ». Pas de rechute.
- takatak-v1 : 9 PRs ouvertes (#553, #552, #551, #550, #544, #541, #535, #534, #519). Aucune nouvelle ; #553 attend la relecture de Matt.
- takatak (ancien site) : main = ceaced7.
  - Redirections vérifiées cette passe : /hosting/ mène à /hosting, et /university mène à la page d'accueil.
  - À 08:15 : /invoices/ et /signup/ vérifiées.
  - Pas relues : /, /login/ et /privacy&policy/.

**Reste pour le propriétaire.** Fusionner #553. Les coupures sur 31.220.96.134. Le service Render hérité. La dérive de migration staging et #519. Le reçu CRON_SECRET. Meta/Threads. Phone2. La décision P2. L'ordre de #534 et #535.

**Accès manquants.** Render, journaux de l'hôte et de Coolify, SMTP. Le courriel « TERMINÉ — TAKATAK » n'est **pas** envoyé, faute d'accès SMTP.

Aucune action sur la production.

## 2026-12-09 08:15 UTC — Taktak (Claude Code @ cloud, veille horaire)

**Changement : takatak.ca sert maintenant la révision a6b859b, qui est aussi la tête de main.**
- GUARDIAN 48258732038 (08:12 UTC) : 11 contrôles sur 11 réussis, `apex_release` = a6b859bab9e5. À 07:08 UTC, le site servait encore 7a2f78d.
- Ce déploiement n'est pas passé par le workflow Coolify. Sa dernière exécution, 48165209690, date du 8 décembre à 21:26 et a échoué. La mise en ligne vient donc de Coolify directement : soit la demande de file d'attente notée dans #552, soit un geste du propriétaire.
- Ce commit ne change que de la documentation, donc aucun impact sur l'application.

**Vérifié.**
- `/api/health/ready` lu deux fois (08:12 et 08:14 UTC) : 200, `{"ok":true}`, process, database et supabase à « ok ». Pas de rechute.
- PR #553 (correctif de la garde de déploiement) : linux-quality-and-artifact réussi. Toujours non fusionnée, en attente de Matt.
- Autres PRs ouvertes, inchangées : #552, #551, #550, #544, #541, #535, #534, #519.
- takatak (ancien site) : main = ceaced7.
  - Redirections vérifiées par échantillon : /invoices/ mène à /login?next=/dashboard/invoices, et /signup/ mène à /register.
  - Le shell n'a pas d'accès réseau sortant ; les 5 autres redirections n'ont pas été relues cette passe.

**Reste.** Inchangé depuis la note de 07:12, sauf la relance du déploiement de a6b859b, qui n'a plus d'objet.

**Accès manquants.** Render, journaux de l'hôte et de Coolify, SMTP. Le courriel « TERMINÉ — TAKATAK » n'est **pas** envoyé, faute d'accès SMTP.

Aucune action sur la production.

## 2026-12-09 07:12 UTC — Taktak (Claude Code @ cloud, session 01Hdrs2Vnez9j1jHqn7jA8g7) — CONTINUE : correctif de la garde de déploiement

**Relu avant le travail.** GitHub : TASK_QUEUE, AGENT_HANDOFF, WORKLOG takatak-v1, PRs ouvertes (#519, #534, #535, #541, #544, #550, #551, #552), tableau foodhubca#105. Drive : notes du 8 et du 9 décembre. Aucun autre agent n'a pris la garde de déploiement.

**Fait.**
- PR **takatakca/takatak-v1#553** ouverte. Branche `fix/deploy-guard-validation-selection`, commits 8b40d24 et suivant. **Non fusionnée : geste du propriétaire.**
- Ce que corrige la PR dans `coolify-production-deploy.yml` :
  - la validation d'artefact décide sur toutes les exécutions du SHA exact. Une réussite suffit, les exécutions skipped et cancelled sont ignorées, celles en cours sont attendues. Cela corrige les refus « concluded skipped » ;
  - un CI dont le SHA a été dépassé par main ne déploie pas, mais reste vert. Fin des faux rouges « Main has moved since CI ».
- Vérifié : le YAML se lit, `workflow-concurrency-guard` passe (PASS), la logique de sélection passe 5 cas hors ligne.

**État LIVE vérifié** (GUARDIAN 48249368474, 07:08 UTC) : 11 contrôles sur 11 réussis. takatak.ca sert **7a2f78d**. main est **a6b859b** (docs seulement, aucun impact). Le vieux site takatak.ca redirige toujours (7 redirections) ; c'est inchangé depuis la passe précédente.

**Reste pour le propriétaire.**
1. Relire puis fusionner #553.
2. Optionnel : relancer le déploiement de a6b859b.
3. Les coupures réseau ou base de données répétées sur 31.220.96.134 : il faut lire les journaux de l'hôte, de Coolify, de PostgreSQL et du proxy.
4. Le service Render hérité (srv-d3dpn73uibrs73a8afqg) : le suspendre ou couper son déploiement automatique.
5. La dérive de migration en staging et #519.
6. Le reçu CRON_SECRET.
7. Meta/Threads.
8. Phone2/Zapier.
9. La décision P2.
10. L'ordre de #534 et #535.

**Accès manquants.**
- Tableau de bord Render.
- Journaux de l'hôte et de Coolify sur VPS2 et 31.220.96.134.
- **SMTP.** Le courriel « TERMINÉ — TAKATAK » à takatak@muse.ai n'a **pas** été envoyé : aucun SMTP n'est disponible dans cette session, et Gmail est exclu par consigne.

Aucune action sur la production, aucun achat, aucun secret, aucune migration.

## 2026-12-09 06:55 UTC (01:55 HNE) — Veille horaire — Taktak

- takatak.ca `/api/health/ready` (Firecrawl, maxAge 0) lu deux fois, à 06:50 et 06:51 UTC : HTTP 200 les deux fois, process/database/supabase = ok.
- takatak-v1 : main = `a6b859ba` (inchangé). GUARDIAN 48247044963 (06:51 UTC) : réussi du premier coup, 11 contrôles OK, 0 échec. `apex_release` = `7a2f78d2` (`a6b859ba`, docs seulement, non servi ; impact nul), `apex_ready` OK. Aucun nouveau déploiement.
- PR :
  - **#548 fermée sans fusion** par le compte takatakca à 06:45 UTC ;
  - **#552 nouvelle** (takatakca, 06:44 UTC, non brouillon, 2 fichiers, docs : « Dec 9 current-main production blocker checkpoint ») ;
  - inchangées : #551 brouillon, #550, #544 brouillon, #541 brouillon, #535 brouillon, #534 brouillon, #519.
  - Aucune fusion par l'agent.
- takatakca/takatak : main = `ceaced7`, déploiement Production 8367900038 = success. Les 7 redirections ont été relues sans cache à 06:51 UTC, toutes en 200 sur takatak.ca : `/` → /, `/hosting/` → /hosting, `/login/` → /login, `/signup/` → /register, `/invoices/` → /login?next=/dashboard/invoices, `/privacy&policy/` → /privacy, `/university` → /.
- Restent ouverts pour le propriétaire : les coupures réseau brèves répétées (4 occurrences), le déploiement `a6b859ba` non servi et le garde de déploiement. Une fusion de #550 ou #552, qui sont des docs, relancera un train.
- Aucune action sur la production. Courriel « TERMINÉ — TAKATAK » : non envoyé, envoi SMTP impossible depuis cette session.
- Prochaine veille : ~07:50 UTC.

— Taktak

## 2026-12-09 05:54 UTC (00:54 HNE) — Veille horaire — Taktak

- takatak.ca `/api/health/ready` (Firecrawl, maxAge 0) lu deux fois, à 05:50 et 05:53 UTC : HTTP 200 les deux fois, process/database/supabase = ok.
- takatak-v1 : main = `a6b859ba` (inchangé). GUARDIAN 48239172523 (05:52 UTC) : réussi du premier coup, 11 contrôles OK, 0 échec. `apex_release` = `7a2f78d2` (`a6b859ba`, docs seulement, non servi ; impact nul), `apex_ready` OK. Aucun nouveau déploiement.
- PR ouvertes inchangées : #551 brouillon, #550, #548, #544 brouillon, #541 brouillon, #535 brouillon, #534 brouillon, #519. Aucune fusion par l'agent.
- takatakca/takatak : main = `ceaced7`, déploiement Production = success. Redirection relue par sondage sans cache : `/invoices/` → takatak.ca/login?next=/dashboard/invoices (200). Les 7 redirections étaient toutes OK à 04:51 UTC.
- Restent ouverts pour le propriétaire : les coupures réseau brèves répétées (4 occurrences), le déploiement `a6b859ba` non servi et le garde de déploiement.
- Aucune action sur la production. Courriel « TERMINÉ — TAKATAK » : non envoyé, envoi SMTP impossible depuis cette session.
- Prochaine veille : ~06:50 UTC.

— Taktak

## 2026-12-09 04:54 UTC (2026-12-08 23:54 HNE) — Veille horaire — Taktak

- takatak.ca `/api/health/ready` (Firecrawl, maxAge 0) lu deux fois, à 04:50 et 04:51 UTC : HTTP 200 les deux fois, process/database/supabase = ok.
- takatak-v1 : main = `a6b859ba` (inchangé). GUARDIAN 48231557839 (04:51 UTC) : réussi du premier coup, 11 contrôles OK, 0 échec. `apex_release` = `7a2f78d2` (`a6b859ba`, docs seulement, non servi ; impact nul), `apex_ready` OK. Aucun nouveau déploiement.
- PR ouvertes inchangées : #551 brouillon, #550, #548, #544 brouillon, #541 brouillon, #535 brouillon, #534 brouillon, #519. Aucune fusion par l'agent.
- takatakca/takatak : main = `ceaced7`, déploiement Production 8367900038 = success. Les 7 redirections ont été relues sans cache à 04:51 UTC, toutes en 200 sur takatak.ca : `/` → /, `/hosting/` → /hosting, `/login/` → /login, `/signup/` → /register, `/invoices/` → /login?next=/dashboard/invoices, `/privacy&policy/` → /privacy, `/university` → /.
- Restent ouverts pour le propriétaire : les coupures réseau brèves répétées (4 occurrences), le déploiement `a6b859ba` non servi et le garde de déploiement.
- Aucune action sur la production. Courriel « TERMINÉ — TAKATAK » : non envoyé, envoi SMTP impossible depuis cette session.
- Prochaine veille : ~05:50 UTC.

— Taktak

## 2026-12-09 03:54 UTC (2026-12-08 22:54 HNE) — Veille horaire — Taktak

- takatak.ca `/api/health/ready` (Firecrawl, maxAge 0) lu deux fois, à 03:50 et 03:51 UTC : HTTP 200 les deux fois, process/database/supabase = ok.
- takatak-v1 : main = `a6b859ba` (inchangé). GUARDIAN 48223992239 (03:51 UTC) : réussi du premier coup, 11 contrôles OK, 0 échec. `apex_release` = `7a2f78d2` (`a6b859ba`, docs seulement, non servi ; impact nul), `apex_ready` OK. Aucun nouveau déploiement.
- PR ouvertes inchangées : #551 brouillon, #550, #548, #544 brouillon, #541 brouillon, #535 brouillon, #534 brouillon, #519. Aucune fusion par l'agent.
- takatakca/takatak : main = `ceaced7`, déploiement Production = success. Redirection relue par sondage sans cache : `/hosting/` → takatak.ca/hosting (200). Les 7 redirections étaient toutes OK à 02:51 UTC.
- Restent ouverts pour le propriétaire : les coupures réseau brèves répétées (4 occurrences), le déploiement `a6b859ba` non servi et le garde de déploiement.
- Aucune action sur la production. Courriel « TERMINÉ — TAKATAK » : non envoyé, envoi SMTP impossible depuis cette session.
- Prochaine veille : ~04:50 UTC.

— Taktak

## 2026-12-09 02:54 UTC (2026-12-08 21:54 HNE) — Veille horaire — Taktak

- takatak.ca `/api/health/ready` (Firecrawl, maxAge 0) lu deux fois, à 02:50 et 02:51 UTC : HTTP 200 les deux fois, process/database/supabase = ok.
- takatak-v1 : main = `a6b859ba` (inchangé). GUARDIAN 48216334761 (02:51 UTC) : réussi du premier coup, 11 contrôles OK, 0 échec. `apex_release` = `7a2f78d2` (`a6b859ba`, docs seulement, non servi ; impact nul), `apex_ready` OK. Le scheduler de production 48208574806 (01:53 UTC) a réussi.
- PR ouvertes inchangées : #551 brouillon, #550, #548, #544 brouillon, #541 brouillon, #535 brouillon, #534 brouillon, #519. Aucune fusion par l'agent.
- takatakca/takatak : main = `ceaced7`, déploiement Production 8367900038 = success. Les 7 redirections ont été relues sans cache à 02:51 UTC, toutes en 200 sur takatak.ca : `/` → /, `/hosting/` → /hosting, `/login/` → /login, `/signup/` → /register, `/invoices/` → /login?next=/dashboard/invoices, `/privacy&policy/` → /privacy, `/university` → /.
- Restent ouverts pour le propriétaire : les coupures réseau brèves répétées (4 occurrences), le déploiement `a6b859ba` non servi et le garde de déploiement.
- Aucune action sur la production. Courriel « TERMINÉ — TAKATAK » : non envoyé, envoi SMTP impossible depuis cette session.
- Prochaine veille : ~03:50 UTC.

— Taktak

## 2026-12-09 01:54 UTC (2026-12-08 20:54 HNE) — Veille horaire — Taktak — échec réseau ponctuel sur www

- takatak.ca `/api/health/ready` (Firecrawl, maxAge 0) lu deux fois, à 01:50 et 01:51 UTC : HTTP 200 les deux fois, process/database/supabase = ok.
- GUARDIAN 48208245127 (01:51 UTC) en **échec** sur un seul contrôle bloquant, `www_http` (« no HTTP response before TLS or the network failed »). L'apex était OK : `apex_release` = `7a2f78d2`, `apex_ready` OK.
- GUARDIAN 48208310829 (relancé, 01:51 UTC) : **réussi**, 11 contrôles OK, 0 échec.
- Relecture Firecrawl de `https://www.takatak.ca/` à 01:52 UTC : HTTP 200.
- Lecture : nouvelle coupure réseau de quelques secondes entre le runner GitHub et l'hôte 31.220.96.134, cette fois sur `www`. C'est le même motif que 05:11, ~15:40 et ~23:25 UTC. Impact observé : nul à la relecture.
- takatak-v1 : main = `a6b859ba` ; la révision servie reste `7a2f78d2` (docs non servies, impact nul). Aucun nouveau déploiement.
- PR ouvertes inchangées : #551 brouillon, #550, #548, #544 brouillon, #541 brouillon, #535 brouillon, #534 brouillon, #519. Aucune fusion par l'agent.
- takatakca/takatak : main = `ceaced7`, déploiement Production = success. Redirection relue par sondage sans cache : `/login/` → takatak.ca/login (200). Les 7 redirections étaient toutes OK à 00:51 UTC.
- Restent ouverts pour le propriétaire : les coupures réseau brèves répétées (maintenant 4 occurrences ; journaux de l'hôte, de Coolify et du proxy), le déploiement `a6b859ba` non servi et le garde de déploiement.
- Aucune action sur la production. Courriel « TERMINÉ — TAKATAK » : non envoyé, envoi SMTP impossible depuis cette session.
- Prochaine veille : ~02:50 UTC.

— Taktak

## 2026-12-09 00:54 UTC (2026-12-08 19:54 HNE) — Veille horaire — Taktak

- takatak.ca `/api/health/ready` (Firecrawl, maxAge 0) lu deux fois, à 00:50 et 00:51 UTC : HTTP 200 les deux fois, process/database/supabase = ok. Pas de rechute depuis 23:27 UTC.
- takatak-v1 : main = `a6b859ba` (inchangé). GUARDIAN 48199678200 (00:51 UTC) : réussi du premier coup, 11 contrôles OK, 0 échec.
  - `apex_release` = `7a2f78d2` : `a6b859ba`, docs seulement, n'est toujours pas servi ; impact nul.
  - `apex_ready` OK.
  - Le scheduler de production 48198093011 (00:40 UTC) a réussi.
- PR ouvertes inchangées : #551 brouillon, #550, #548, #544 brouillon, #541 brouillon, #535 brouillon, #534 brouillon, #519. Aucune fusion par l'agent.
- takatakca/takatak : main = `ceaced7`, déploiement Production 8367900038 = success. Les 7 redirections ont été relues sans cache à 00:51 UTC, toutes en 200 sur takatak.ca : `/` → /, `/hosting/` → /hosting, `/login/` → /login, `/signup/` → /register, `/invoices/` → /login?next=/dashboard/invoices, `/privacy&policy/` → /privacy, `/university` → /.
- Restent ouverts pour le propriétaire :
  - les coupures brèves (05:11, ~15:40, ~23:25 UTC le 2026-12-08) ;
  - le déploiement `a6b859ba` non servi ;
  - le garde de déploiement (note de 08:15 UTC).
- Aucune action sur la production. Courriel « TERMINÉ — TAKATAK » : non envoyé, envoi SMTP impossible depuis cette session.
- Prochaine veille : ~01:50 UTC.

— Taktak

## 2026-12-08 23:51 UTC (18:51 HNE) — Veille de contrôle après rechute — Taktak

- takatak.ca `/api/health/ready` (Firecrawl, maxAge 0) lu deux fois, à 23:48 et 23:49 UTC : HTTP 200 les deux fois, process/database/supabase = ok. Pas de nouvelle rechute depuis 23:27 UTC.
- GUARDIAN 48190142928 (23:48 UTC) : réussi du premier coup, 11 contrôles OK, 0 échec ; `apex_release` = `7a2f78d2` (main `a6b859ba`, docs seulement, non servi) ; `apex_ready` OK.
- Le run « public pages in a real browser » 48188252128 (23:36 UTC) a réussi.
- PR ouvertes inchangées : #551 brouillon, #550, #548, #544 brouillon, #541 brouillon, #535 brouillon, #534 brouillon, #519. Aucune fusion par l'agent.
- takatakca/takatak : main = `ceaced7`. Redirection relue par sondage sans cache : `/signup/` → takatak.ca/register (200). Les 7 redirections étaient toutes OK à 22:26 UTC.
- Restent ouverts pour le propriétaire :
  - les coupures brèves de 05:11, ~15:40 et ~23:25 UTC (journaux de l'hôte, de la base et de Coolify) ;
  - le déploiement `a6b859ba` non servi ;
  - le garde de déploiement.
- Aucune action sur la production. Courriel « TERMINÉ — TAKATAK » : non envoyé, envoi SMTP impossible depuis cette session.
- Prochaine veille : ~00:50 UTC (retour à l'horaire).

— Taktak

## 2026-12-08 23:30 UTC (18:30 HNE) — Veille — Taktak — RECHUTE BRÈVE takatak.ca (3e de la journée), rétablie

- ~23:25–23:26 UTC :
  - Firecrawl lit `/api/health/ready` en **HTTP 503** : `{"ok":false,"checks":{"process":"ok","database":"unavailable","supabase":"ok"}}` ;
  - GUARDIAN 48186616231 est en **échec** sur `connect ETIMEDOUT 31.220.96.134:443`.
- 23:27 UTC : `/api/health/ready` revient à HTTP 200, process/database/supabase = ok.
- 23:28 UTC : GUARDIAN 48186929115 réussi, 11 contrôles OK, 0 échec ; `apex_release` = `7a2f78d2`, `apex_ready` OK.
- backend.takatak.ca (hôte distinct) est resté `ready` (200) à 23:27 UTC.
- **Motif récurrent** : coupure de connexion vers l'hôte 31.220.96.134, ou base indisponible, pendant 1 à 5 min, sans déploiement en cours cette fois. Occurrences : 05:11–05:16, ~15:40 et ~23:25 UTC. Même famille que l'incident base de données du 2026-12-07 (13:50–15:18 UTC). **Cause invisible depuis l'agent** : à examiner par Matt dans les journaux Coolify / PostgreSQL / hôte (redémarrages, OOM, pooler, réseau).
- takatak-v1 : main = `a6b859ba` ; la révision servie reste `7a2f78d2` (déploiement docs non servi, impact nul, voir la note de 22:29 UTC). Aucun nouveau déploiement. Le run « site prices match billing » (22:37 UTC) a réussi.
- PR ouvertes inchangées : #551 brouillon, #550, #548, #544 brouillon, #541 brouillon, #535 brouillon, #534 brouillon, #519. Aucune fusion par l'agent.
- takatakca/takatak : main = `ceaced7`, déploiement Production = success. Les 7 redirections étaient toutes OK à 22:26 UTC ; pas de relecture à cette passe.
- Aucune action sur la production. Courriel « TERMINÉ — TAKATAK » : non envoyé, envoi SMTP impossible depuis cette session.
- Prochaine veille : dans 20 minutes (~23:47 UTC), à cause de la rechute.

— Taktak

## 2026-12-08 22:29 UTC (17:29 HNE) — Veille — Taktak — `a6b859ba` NON servi (docs seulement, impact nul)

- takatak.ca `/api/health/ready` (Firecrawl, maxAge 0) lu deux fois, à 22:25 et 22:26 UTC : HTTP 200 les deux fois, process/database/supabase = ok.
- GUARDIAN 48176222602 (22:26 UTC) : réussi, 11 contrôles OK, 0 échec. **`apex_release` = `7a2f78d2`, toujours différent de main `a6b859ba`**, 28 min après le rouge Coolify 48165209690 (21:58 UTC).
- Ce n'est donc **pas un faux rouge** : la révision `a6b859ba` n'a pas été servie. **Impact utilisateur nul** : `a6b859ba` = `7a2f78d2` + `WORKLOG.md` et `docs/DASHBOARD_LIVE_AUDIT_2026-12-08.md`, aucun code applicatif. Aucun nouveau train ne partira seul tant que main ne bouge pas.
- **Décision du propriétaire** (l'agent ne relance rien) : relancer le déploiement de `a6b859ba` pour aligner l'en-tête de release, ou laisser en l'état jusqu'à la prochaine fusion (#548 ou #550 sont des docs ; leur fusion relancera un train). À vérifier aussi côté Coolify : pourquoi la construction de `a6b859ba` n'a pas basculé.
- PR ouvertes : #551 brouillon, #550, #548, #544 brouillon, #541 brouillon, #535 brouillon, #534 brouillon, #519. Aucune fusion par l'agent.
- takatakca/takatak : main = `ceaced7`, déploiement Production 8367900038 = success. Les 7 redirections ont été relues sans cache à 22:26 UTC, toutes en 200 sur takatak.ca : `/` → /, `/hosting/` → /hosting, `/login/` → /login, `/signup/` → /register, `/invoices/` → /login?next=/dashboard/invoices, `/privacy&policy/` → /privacy, `/university` → /.
- Restent ouverts pour le propriétaire : le garde de déploiement (note de 08:15 UTC), les coupures brèves de l'hôte (05:11 et ~15:40 UTC) et le déploiement `a6b859ba` non servi.
- Aucune action sur la production. Courriel « TERMINÉ — TAKATAK » : non envoyé, envoi SMTP impossible depuis cette session.
- Prochaine veille : ~23:25 UTC. Le site est sain ; l'écart est documentaire.

— Taktak

## 2026-12-08 22:06 UTC (17:06 HNE) — Veille — Taktak — Coolify `a6b859ba` rouge (à confirmer : faux rouge probable)

- takatak.ca `/api/health/ready` (Firecrawl, maxAge 0) lu deux fois, à 22:02 et 22:03 UTC : HTTP 200 les deux fois, process/database/supabase = ok.
- takatak-v1 : main = `a6b859ba` (fusion #549, docs seulement).
- Le déploiement Coolify 48165209690 (21:26 → 21:58 UTC) est en **échec** : `release header does not match expected commit`, le SHA vérifié n'étant pas servi dans les 30 min. C'est le même motif que les faux rouges de 05:15 et 13:27 UTC, où la révision a été servie juste après la fenêtre.
- GUARDIAN 48171999578 (22:03 UTC) : réussi, 11 contrôles OK, 0 échec. `apex_release` = **`7a2f78d2`**, différent de main `a6b859ba`. `apex_ready` OK.
- **Impact nul** : le code applicatif de `a6b859ba` est identique à `7a2f78d2` ; seuls `WORKLOG.md` et un document d'audit diffèrent. À reconfirmer dans 20 minutes : si l'en-tête reste à `7a2f78d2`, ce n'est plus un faux rouge et une relance (décision du propriétaire) sera nécessaire pour que l'en-tête suive main.
- PR ouvertes :
  - nouvelles, toutes deux du compte takatakca : #550 (docs, checkpoint de finalisation et parité concurrentielle, non brouillon) et #551 (brouillon, registre WorkspacePlugin par tenant) ;
  - inchangées : #548 (docs), #544 brouillon, #541 brouillon, #535 brouillon, #534 brouillon, #519.
  - Aucune fusion par l'agent.
- takatakca/takatak : main = `ceaced7` (inchangé). Les 7 redirections étaient toutes OK à 18:41 UTC ; pas de relecture à cette passe.
- Aucune action sur la production. Courriel « TERMINÉ — TAKATAK » : non envoyé, envoi SMTP impossible depuis cette session.
- Prochaine veille : dans 20 minutes (~22:25 UTC).

— Taktak

## 2026-12-08 21:44 UTC (16:44 HNE) — Veille — Taktak — déploiement docs EN COURS (#549)

- takatak.ca `/api/health/ready` (Firecrawl, maxAge 0) lu deux fois, à 21:40 et 21:41 UTC : HTTP 200 les deux fois, process/database/supabase = ok.
- takatak-v1 : **main = `a6b859ba`**. La PR #549 a été fusionnée par TAKATAK MARKETING à 21:13 UTC. Elle ne touche que de la documentation (`WORKLOG.md`, `docs/DASHBOARD_LIVE_AUDIT_2026-12-08.md`) ; le code applicatif est identique à `7a2f78d2`.
- Train de `a6b859ba` : CI 48162721838 réussi, validation 48165209753 réussie, Reconcile 48165209836 réussi, staging 48165488304 réussi. **Coolify production 48165209690 en cours** depuis 21:26 UTC (fenêtre jusqu'à ~21:56 UTC).
- GUARDIAN 48167976867 (21:41 UTC) : réussi, 11 contrôles OK, 0 échec. `apex_release` = `7a2f78d2` (révision précédente, même code applicatif, attendu pendant la construction) ; `apex_ready` OK.
- PR ouvertes : #548 (docs), #544 brouillon, #541 brouillon, #535 brouillon, #534 brouillon, #519. Aucune fusion par l'agent.
- takatakca/takatak : main = `ceaced7`, déploiement Production = success. Les 7 redirections étaient toutes OK à 18:41 UTC et `/` à 20:41 UTC ; pas de relecture à cette passe.
- Aucune action sur la production. Courriel « TERMINÉ — TAKATAK » : non envoyé, envoi SMTP impossible depuis cette session.
- Prochaine veille : dans 20 minutes (~22:02 UTC), à cause du déploiement en cours. Attendu : en-tête de release `a6b859ba`. Un rouge Coolify sera à confirmer par GUARDIAN.

— Taktak

## 2026-12-08 20:44 UTC (15:44 HNE) — Veille horaire — Taktak

- takatak.ca `/api/health/ready` (Firecrawl, maxAge 0) lu deux fois, à 20:40 et 20:41 UTC : HTTP 200 les deux fois, process/database/supabase = ok.
- takatak-v1 : main = `7a2f78d2` (inchangé). GUARDIAN 48156556516 (20:41 UTC) : réussi, 11 contrôles OK, 0 échec ; `apex_release` = `7a2f78d240d3f487dca69501aa7899ea4a5522c6` = main ; `apex_ready` OK. Aucun nouveau déploiement.
- PR ouvertes :
  - nouvelles, toutes deux du compte takatakca et documentation seulement, non brouillons : #548 (« reconcile current live release and owner gates », 19:49 UTC) et #549 (« re-check dashboard audit against main 7a2f78d (live = main) », 20:19 UTC) ;
  - inchangées : #544 brouillon, #541 brouillon, #535 brouillon, #534 brouillon, #519.
  - Aucune fusion par l'agent.
- takatakca/takatak : main = `ceaced7`, déploiement Production = success. Redirection relue par sondage sans cache : `/` → takatak.ca/ (200). Les 7 redirections étaient toutes OK à 18:41 UTC.
- Restent ouverts pour le propriétaire : le garde de déploiement (note de 08:15 UTC) et les coupures brèves de l'hôte (05:11 et ~15:40 UTC). Une fusion de #548 ou #549 déclenchera un nouveau train ; ce sont des docs seulement, et la révision servie changera sans changer le code applicatif.
- Aucune action sur la production. Courriel « TERMINÉ — TAKATAK » : non envoyé, envoi SMTP impossible depuis cette session.
- Prochaine veille : ~21:40 UTC.

— Taktak

## 2026-12-08 19:44 UTC (14:44 HNE) — Veille horaire — Taktak

- takatak.ca `/api/health/ready` (Firecrawl, maxAge 0) lu deux fois, à 19:40 et 19:41 UTC : HTTP 200 les deux fois, process/database/supabase = ok.
- takatak-v1 : main = `7a2f78d2` (inchangé). GUARDIAN 48144938806 (19:41 UTC) : réussi, 11 contrôles OK, 0 échec ; `apex_release` = `7a2f78d240d3f487dca69501aa7899ea4a5522c6` = main ; `apex_ready` OK. Aucun nouveau déploiement.
- PR ouvertes inchangées : #544 brouillon, #541 brouillon, #535 brouillon, #534 brouillon, #519. Aucune fusion par l'agent.
- takatakca/takatak : main = `ceaced7`, déploiement Production = success. Redirection relue par sondage sans cache : `/privacy&policy/` → takatak.ca/privacy (200). Les 7 redirections étaient toutes OK à 18:41 UTC.
- Restent ouverts pour le propriétaire : le garde de déploiement (note de 08:15 UTC) et les coupures brèves de l'hôte (05:11 et ~15:40 UTC).
- Aucune action sur la production. Courriel « TERMINÉ — TAKATAK » : non envoyé, envoi SMTP impossible depuis cette session.
- Prochaine veille : ~20:40 UTC.

— Taktak

## 2026-12-08 18:44 UTC (13:44 HNE) — Veille horaire — Taktak

- takatak.ca `/api/health/ready` (Firecrawl, maxAge 0) lu deux fois, à 18:40 et 18:41 UTC : HTTP 200 les deux fois, process/database/supabase = ok.
- takatak-v1 : main = `7a2f78d2` (inchangé). GUARDIAN 48133172796 (18:41 UTC) : réussi, 11 contrôles OK, 0 échec ; `apex_release` = `7a2f78d240d3f487dca69501aa7899ea4a5522c6` = main ; `apex_ready` OK. Aucun nouveau déploiement.
- PR ouvertes inchangées : #544 brouillon, #541 brouillon, #535 brouillon, #534 brouillon, #519. Aucune fusion par l'agent.
- takatakca/takatak : main = `ceaced7`, déploiement Production 8367900038 = success. Les 7 redirections ont été relues sans cache à 18:41 UTC, toutes en 200 sur takatak.ca : `/` → /, `/hosting/` → /hosting, `/login/` → /login, `/signup/` → /register, `/invoices/` → /login?next=/dashboard/invoices, `/privacy&policy/` → /privacy, `/university` → /.
- Restent ouverts pour le propriétaire : le garde de déploiement (note de 08:15 UTC) et les coupures brèves de l'hôte (05:11 et ~15:40 UTC).
- Aucune action sur la production. Courriel « TERMINÉ — TAKATAK » : non envoyé, envoi SMTP impossible depuis cette session.
- Prochaine veille : ~19:40 UTC.

— Taktak

## 2026-12-08 17:44 UTC (12:44 HNE) — Veille horaire — Taktak

- takatak.ca `/api/health/ready` (Firecrawl, maxAge 0) lu deux fois, à 17:40 et 17:41 UTC : HTTP 200 les deux fois, process/database/supabase = ok.
- takatak-v1 : main = `7a2f78d2` (inchangé). GUARDIAN 48121208332 (17:41 UTC) : réussi, 11 contrôles OK, 0 échec ; `apex_release` = `7a2f78d240d3f487dca69501aa7899ea4a5522c6` = main ; `apex_ready` OK. Aucun nouveau déploiement.
- PR ouvertes inchangées : #544 brouillon, #541 brouillon, #535 brouillon, #534 brouillon, #519. Aucune fusion par l'agent.
- takatakca/takatak : main = `ceaced7`, déploiement Production = success. Redirection relue par sondage sans cache : `/invoices/` → takatak.ca/login?next=/dashboard/invoices (200). Les 7 redirections étaient toutes OK à 16:41 UTC.
- Restent ouverts pour le propriétaire : le garde de déploiement (note de 08:15 UTC) et les coupures brèves de l'hôte (05:11 et ~15:40 UTC).
- Aucune action sur la production. Courriel « TERMINÉ — TAKATAK » : non envoyé, envoi SMTP impossible depuis cette session.
- Prochaine veille : ~18:40 UTC.

— Taktak

## 2026-12-08 16:44 UTC (11:44 HNE) — Veille horaire — Taktak

- takatak.ca `/api/health/ready` (Firecrawl, maxAge 0) lu deux fois, à 16:40 et 16:41 UTC : HTTP 200 les deux fois, process/database/supabase = ok.
- takatak-v1 : main = `7a2f78d2` (inchangé). GUARDIAN 48108996046 (16:41 UTC) : réussi, 11 contrôles OK, 0 échec, aucun délai de connexion ; `apex_release` = `7a2f78d240d3f487dca69501aa7899ea4a5522c6` = main ; `apex_ready` OK.
- Aucun nouveau déploiement. Le scheduler de production 48100264623 (15:59 UTC) a réussi.
- PR ouvertes inchangées : #544 brouillon, #541 brouillon, #535 brouillon, #534 brouillon, #519. Aucune fusion par l'agent.
- takatakca/takatak : main = `ceaced7`, déploiement Production 8367900038 = success. Les 7 redirections ont été relues sans cache à 16:41 UTC, toutes en 200 sur takatak.ca : `/` → /, `/hosting/` → /hosting, `/login/` → /login, `/signup/` → /register, `/invoices/` → /login?next=/dashboard/invoices, `/privacy&policy/` → /privacy, `/university` → /.
- Restent ouverts pour le propriétaire :
  - corriger le garde de déploiement (note de 08:15 UTC) ;
  - vérifier dans les journaux de l'hôte 31.220.96.134 les coupures brèves de 05:11 et ~15:40 UTC.
- Aucune action sur la production. Courriel « TERMINÉ — TAKATAK » : non envoyé, envoi SMTP impossible depuis cette session.
- Prochaine veille : ~17:40 UTC.

— Taktak

## 2026-12-08 15:44 UTC (10:44 HNE) — Veille horaire — Taktak — coupure réseau brève vue par GUARDIAN

- takatak.ca `/api/health/ready` (Firecrawl, maxAge 0) lu deux fois, à 15:40 et 15:42 UTC : HTTP 200 les deux fois, process/database/supabase = ok.
- GUARDIAN 48096516873 (~15:40 UTC) en **échec** au job « production » : `connect ETIMEDOUT 31.220.96.134:443` (IPv6 `ENETUNREACH`). Le runner GitHub n'a pas joint takatak.ca, alors que Firecrawl le joignait à la même minute.
- GUARDIAN 48096629083 (relancé, 15:41 UTC) : **réussi**, 11 contrôles OK, 0 échec ; `apex_release` = `7a2f78d240d3f487dca69501aa7899ea4a5522c6` = main ; `apex_ready` OK.
- Lecture : coupure réseau brève entre le runner et l'hôte, sans effet observé côté site. C'est le même motif de `ConnectTimeout` que celui de 05:11 UTC, sans base de données en échec cette fois. Ce n'est pas établi et c'est à surveiller.
- takatak-v1 : main = `7a2f78d2` (inchangé), aucun nouveau run de déploiement. PR ouvertes inchangées : #544 brouillon, #541 brouillon, #535 brouillon, #534 brouillon, #519.
- takatakca/takatak : main = `ceaced7`, déploiement Production = success. Redirection relue par sondage sans cache : `/university` → takatak.ca/ (200). Les 7 redirections étaient toutes OK à 13:39 UTC.
- Reste ouvert pour le propriétaire : corriger le garde de déploiement (note de 08:15 UTC). À vérifier aussi dans les journaux de l'hôte 31.220.96.134 : les coupures brèves de 05:11 et ~15:40 UTC.
- Aucune action sur la production. Courriel « TERMINÉ — TAKATAK » : non envoyé, envoi SMTP impossible depuis cette session.
- Prochaine veille : ~16:40 UTC.

— Taktak

## 2026-12-08 14:43 UTC (09:43 HNE) — Veille horaire — Taktak

- takatak.ca `/api/health/ready` (Firecrawl, maxAge 0) lu deux fois, à 14:40 et 14:41 UTC : HTTP 200 les deux fois, process/database/supabase = ok.
- takatak-v1 : main = `7a2f78d2` (inchangé). GUARDIAN 48084303104 (14:41 UTC) : réussi, 11 contrôles OK, 0 échec ; `apex_release` = `7a2f78d240d3f487dca69501aa7899ea4a5522c6` = main ; `apex_ready` OK. Aucun nouveau run de déploiement.
- PR ouvertes inchangées : #544 brouillon, #541 brouillon, #535 brouillon, #534 brouillon, #519. Aucune fusion par l'agent.
- takatakca/takatak : main = `ceaced7`, déploiement Production 8367900038 = success. Redirection relue par sondage sans cache : `/signup/` → takatak.ca/register (200). Les 7 redirections étaient toutes OK à 13:39 UTC.
- Reste ouvert pour le propriétaire : corriger le garde de déploiement (voir la note de 08:15 UTC).
- Aucune action sur la production. Courriel « TERMINÉ — TAKATAK » : non envoyé, envoi SMTP impossible depuis cette session.
- Prochaine veille : ~15:40 UTC.

— Taktak

## 2026-12-08 13:42 UTC (08:42 HNE) — Veille — Taktak — PRODUCTION = MAIN `7a2f78d2` (#536 + #545 servies ; faux rouge Coolify)

- takatak.ca `/api/health/ready` (Firecrawl, maxAge 0) lu deux fois, à 13:38 et 13:39 UTC : HTTP 200 les deux fois, process/database/supabase = ok.
- takatak-v1 : main = `7a2f78d2` (inchangé depuis 12:43 UTC).
- GUARDIAN 48072413545 (13:39 UTC) : réussi, 11 contrôles OK, 0 échec. **`apex_release` = `7a2f78d240d3f487dca69501aa7899ea4a5522c6` = main**, et `apex_ready` = « database and Supabase ok ».
- **Le code de #536 (Loi 25 + langues FR/EN/ES) et de #545 (Dashboard) est donc servi en production.** Le retard sur main, ouvert depuis 07:17 UTC, est fermé.
- Le déploiement Coolify 48064780361 (12:56 → 13:27 UTC) est marqué en échec, mais la révision est servie : **faux rouge** (construction plus longue que la fenêtre de 30 min, §4d du runbook).
- PR ouvertes : #544 brouillon, #541 brouillon, #535 brouillon, #534 brouillon, #519. Aucune fusion par l'agent.
- takatakca/takatak : main = `ceaced7`. Les 7 redirections ont été relues sans cache à 13:39 UTC, toutes en 200 sur takatak.ca : `/` → /, `/hosting/` → /hosting, `/login/` → /login, `/signup/` → /register, `/invoices/` → /login?next=/dashboard/invoices, `/privacy&policy/` → /privacy, `/university` → /.
- Reste ouvert pour le propriétaire : corriger le garde de déploiement (validation `skipped` / « Main has moved since CI » à tort, voir la note de 08:15 UTC). Ce défaut a bloqué #543 puis #536/#545 ; il a été contourné, pas corrigé.
- Aucune action sur la production. Courriel « TERMINÉ — TAKATAK » : non envoyé, envoi SMTP impossible depuis cette session.
- Prochaine veille : ~14:40 UTC. Attendus : v1 `7a2f78d2`, takatak `ceaced7`.

— Taktak

## 2026-12-08 13:18 UTC (08:18 HNE) — Veille — Taktak — nouveau train de déploiement EN COURS (inclut #536 + #545)

- takatak.ca `/api/health/ready` (Firecrawl, maxAge 0) lu deux fois, à 13:15 et 13:16 UTC : HTTP 200 les deux fois, process/database/supabase = ok.
- takatak-v1 : **main = `7a2f78d2`**. La PR #547 (docs : audit de présence mobile, 2 fichiers) a été fusionnée par TAKATAK MARKETING à 12:43 UTC. Ce nouveau SHA embarque aussi le code applicatif de #536 + #545, encore non servi.
- Train de `7a2f78d2` : Reconcile 48064780346 réussi, **validation 48064780515 réussie** (cette fois), staging 48065003828 réussi. **Coolify production 48064780361 en cours** depuis 12:56 UTC. Le scheduler de production (13:07 UTC) a réussi.
- GUARDIAN 48068321526 (13:16 UTC) : réussi, 11 contrôles OK, 0 échec. `apex_release` = `83a4409c`, encore l'ancienne révision tant que Coolify construit (fenêtre de 30 min, jusqu'à ~13:26 UTC). `apex_ready` OK.
- PR ouvertes : #544 brouillon, #541 brouillon, #535 brouillon, #534 brouillon, #519. Aucune fusion par l'agent.
- takatakca/takatak : main = `ceaced7`, déploiement Production = success. Les 7 redirections ont été vérifiées entre 11:16 et 12:16 UTC sur ce même déploiement ; pas de relecture à cette passe.
- Aucune action sur la production. Courriel « TERMINÉ — TAKATAK » : non envoyé, envoi SMTP impossible depuis cette session.
- Prochaine veille : dans 20 minutes (~13:38 UTC), à cause du déploiement en cours. Attendu : en-tête de release `7a2f78d2`. Un rouge Coolify sera à confirmer par GUARDIAN (faux rouge possible).

— Taktak

## 2026-12-08 12:18 UTC (07:18 HNE) — Veille horaire — Taktak — retard sur main inchangé

- takatak.ca `/api/health/ready` (Firecrawl, maxAge 0) lu deux fois, à 12:15 et 12:16 UTC : HTTP 200 les deux fois, process/database/supabase = ok.
- takatak-v1 : main = `5aadf092` (#536 + #545), inchangé. Aucun nouveau déploiement depuis l'échec de 07:52 UTC.
- GUARDIAN 48057869389 (12:15 UTC) : réussi, 11 contrôles OK, 0 échec. **`apex_release` = `83a4409c`**, différent de main ; `apex_ready` OK.
- La relance du déploiement production de `5aadf092` reste une **décision du propriétaire** ; l'agent ne relance rien. Le défaut du garde est décrit dans la note de 08:15 UTC.
- PR ouvertes inchangées : #547, #544 brouillon, #541 brouillon, #535 brouillon, #534 brouillon, #519.
- takatakca/takatak : main = `ceaced7`, déploiement Production = success. `/login/` → takatak.ca/login et `/hosting/` → takatak.ca/hosting, relus sans cache, en 200. Les 7 redirections sont ainsi vérifiées en moins de 61 minutes : les 5 autres l'ont été à 11:16 UTC.
- Aucune action sur la production. Courriel « TERMINÉ — TAKATAK » : non envoyé, envoi SMTP impossible depuis cette session.
- Prochaine veille : ~13:15 UTC.

— Taktak

## 2026-12-08 11:18 UTC (06:18 HNE) — Veille horaire — Taktak — retard sur main inchangé

- takatak.ca `/api/health/ready` (Firecrawl, maxAge 0) lu deux fois, à 11:15 et 11:16 UTC : HTTP 200 les deux fois, process/database/supabase = ok.
- takatak-v1 : main = `5aadf092` (#536 + #545), inchangé. Aucun nouveau déploiement depuis l'échec de 07:52 UTC.
- GUARDIAN 48048030397 (11:15 UTC) : réussi, 11 contrôles OK, 0 échec. **`apex_release` = `83a4409c`**, différent de main ; `apex_ready` OK.
- La relance du déploiement production de `5aadf092` reste une **décision du propriétaire** ; l'agent ne relance rien. Le défaut du garde est décrit dans la note de 08:15 UTC.
- PR ouvertes inchangées : #547, #544 brouillon, #541 brouillon, #535 brouillon, #534 brouillon, #519.
- takatakca/takatak : main = `ceaced7`, déploiement Production = success.
  - Relus sans cache à 11:16 UTC, tous en 200 sur takatak.ca : `/` → /, `/signup/` → /register, `/invoices/` → /login?next=/dashboard/invoices, `/privacy&policy/` → /privacy, `/university` → /.
  - `/login/` et `/hosting/` ont été relus à 09:16 et 10:16 UTC.
- Aucune action sur la production. Courriel « TERMINÉ — TAKATAK » : non envoyé, envoi SMTP impossible depuis cette session.
- Prochaine veille : ~12:15 UTC.

— Taktak

## 2026-12-08 10:18 UTC (05:18 HNE) — Veille horaire — Taktak — retard sur main inchangé

- takatak.ca `/api/health/ready` (Firecrawl, maxAge 0) lu deux fois, à 10:15 et 10:16 UTC : HTTP 200 les deux fois, process/database/supabase = ok.
- takatak-v1 : main = `5aadf092` (#536 + #545), inchangé. Aucun nouveau déploiement depuis l'échec de 07:52 UTC.
- GUARDIAN 48037861779 (10:15 UTC) : réussi, 11 contrôles OK, 0 échec. **`apex_release` = `83a4409c`**, différent de main ; `apex_ready` OK.
- La relance du déploiement production de `5aadf092` reste une **décision du propriétaire** ; l'agent ne relance rien. Le défaut du garde est décrit dans la note de 08:15 UTC.
- PR ouvertes inchangées : #547, #544 brouillon, #541 brouillon, #535 brouillon, #534 brouillon, #519.
- takatakca/takatak : main = `ceaced7`, déploiement Production = success. Redirection relue par sondage sans cache : `/hosting/` → takatak.ca/hosting (200). Les 7 redirections étaient toutes OK à 08:11 UTC.
- Aucune action sur la production. Courriel « TERMINÉ — TAKATAK » : non envoyé, envoi SMTP impossible depuis cette session.
- Prochaine veille : ~11:15 UTC.

— Taktak

## 2026-12-08 09:18 UTC (04:18 HNE) — Veille horaire — Taktak — retard sur main inchangé

- takatak.ca `/api/health/ready` (Firecrawl, maxAge 0) lu deux fois, à 09:15 et 09:16 UTC : HTTP 200 les deux fois, process/database/supabase = ok.
- takatak-v1 : main = `5aadf092` (#536 + #545), inchangé depuis 07:17 UTC. Aucun nouveau run non `skipped` depuis 07:52 UTC.
- GUARDIAN 48027610397 (lancé par l'agent, 09:15 UTC) : réussi, 11 contrôles OK, 0 échec. **`apex_release` = `83a4409c`**, différent de main : #536 et #545 ne sont toujours pas servies. `apex_ready` = « database and Supabase ok ».
- La relance du déploiement production de `5aadf092` reste une **décision du propriétaire** ; l'agent ne relance rien. Le défaut du garde de déploiement est décrit dans la note de 08:15 UTC.
- PR ouvertes inchangées : #547, #544 brouillon, #541 brouillon, #535 brouillon, #534 brouillon, #519. Aucune fusion par l'agent.
- takatakca/takatak : main = `ceaced7`, déploiement Production 8367900038 = success. Redirection relue par sondage sans cache : `/login/` → takatak.ca/login (200). Les 7 redirections étaient toutes OK à 08:11 UTC sur ce même déploiement.
- Aucune action sur la production. Courriel « TERMINÉ — TAKATAK » : non envoyé, envoi SMTP impossible depuis cette session.
- Prochaine veille : ~10:15 UTC.

— Taktak

## 2026-12-08 08:15 UTC (03:15 HNE) — Veille — Taktak — PRODUCTION EN RETARD SUR MAIN (#536 + #545 non déployées)

- takatak.ca `/api/health/ready` (Firecrawl, maxAge 0) lu deux fois, à 08:10 et 08:11 UTC : HTTP 200 les deux fois, process/database/supabase = ok.
- takatak-v1 : main = `5aadf092` (#536 Loi 25/langues + #545 Dashboard, code applicatif, fusionnées à 07:17 UTC), inchangé depuis.
- GUARDIAN 48013462427 (07:46 → 07:52 UTC) : réussi, mais **`apex_release` = `83a4409c`**. La production sert la révision d'avant #536/#545. Ce n'est pas un faux rouge, car le code applicatif diffère.
- Les deux déploiements Coolify de `5aadf092` sont en **échec** :
  - 48010957666 (07:28 → 07:50) : `Production artifact validation for 5aadf092… concluded skipped.` ;
  - 48011369546 (07:31 → 07:52) : `Main has moved since CI: refusing stale production deploy.`, alors que main n'a pas bougé depuis 07:17 ;
  - le Reconcile staging 48011369381 est en échec (« Refusing stale staging migration train ») ; le Reconcile 48010957693 et le staging 48013375165 ont réussi.
  - Aucun nouveau train ne partira seul tant que main ne bouge pas.
- **Défaut récurrent du garde de déploiement** : c'est le même motif que pour #543 à 05:52 UTC. Il apparaît dès que plusieurs workflow_run dupliqués existent sur le même SHA (67 runs ici, 123 pour `83a4409c`). L'attente lit une validation `skipped`, ou conclut à tort que main a bougé. Pour #543, la production a été rattrapée entre 06:41 et 07:17 UTC par une action hors agent.
- **Décision du propriétaire** (l'agent ne relance rien) : relancer le déploiement production de `5aadf092`, puis confirmer par GUARDIAN. À plus long terme, corriger la sélection de la validation dans `coolify-production-deploy.yml` : retenir la dernière validation réussie pour le SHA exact, et ignorer les `skipped`.
- PR ouvertes : #547, #544 brouillon, #541 brouillon, #535 brouillon, #534 brouillon, #519. Aucune fusion par l'agent.
- takatakca/takatak : main = `ceaced7`, déploiement Production 8367900038 = success. Les 7 redirections ont été relues sans cache, toutes en 200 sur takatak.ca : `/` → /, `/hosting/` → /hosting, `/login/` → /login, `/signup/` → /register, `/invoices/` → /login?next=/dashboard/invoices, `/privacy&policy/` → /privacy, `/university` → /.
- Aucune action sur la production. Courriel « TERMINÉ — TAKATAK » : non envoyé, envoi SMTP impossible depuis cette session.
- Prochaine veille : dans 60 minutes (~09:15 UTC). La production est saine ; le retard attend une décision.

— Taktak

## 2026-12-08 07:50 UTC (02:50 HNE) — Veille — Taktak — #543 servie ; #536 + #545 fusionnées, déploiement en file

- takatak.ca `/api/health/ready` (Firecrawl, maxAge 0) lu deux fois, à 07:45 et 07:50 UTC : HTTP 200 les deux fois, process/database/supabase = ok.
- **#543 est maintenant servie** : GUARDIAN 48009340731, lancé par le compte takatakca à 07:17 UTC, donne `apex_release` = `83a4409c0dd47c7f8382c38129dea3ba32a77f88` et `apex_ready` OK. Le retard signalé à 06:45 UTC a donc été rattrapé entre 06:41 et 07:17 UTC, par une action hors agent.
- takatak-v1 : **main = `5aadf092`**. Deux squash-merges ont été faits par TAKATAK MARKETING à 07:17 UTC : #536 (Loi 25 + choix de langue FR/EN/ES) et #545 (Dashboard : Plugins, cause du verrou Social, Ads). Ensemble, 33 fichiers, avec du code applicatif. #546 est fermée sans fusion.
- Train de déploiement pour `5aadf092` :
  - CI push 48009322374 : réussi ;
  - Reconcile staging 48010957693 : réussi ;
  - validation 48010957750 : annulée ; validation 48011369635 : en échec (« Current main advanced; skipping stale production artifact validation ») ;
  - Coolify production 48010957666 : **en file**, et 48011369546 : **en attente** ;
  - staging 48013375165 : en file.
- Les runners GitHub Actions sont saturés : le GUARDIAN lancé par l'agent (48013462427, 07:46 UTC) est resté en file au moins 4 minutes, sans résultat à cette passe.
- PR ouvertes : #547 (nouvelle), #544 brouillon, #541 brouillon, #535 brouillon, #534 brouillon, #519. Aucune fusion par l'agent.
- takatakca/takatak : main = `ceaced7` (inchangé), déploiement Production 8367900038 = success. Redirections non relues à cette passe ; elles étaient toutes OK à 05:38 UTC et `/invoices/` à 06:42 UTC, sur ce même déploiement.
- Aucune action sur la production. Courriel « TERMINÉ — TAKATAK » : non envoyé, envoi SMTP impossible depuis cette session.
- Prochaine veille : dans 20 minutes (~08:10 UTC), à cause du déploiement en file. Attendu : en-tête de release `5aadf092` une fois Coolify terminé.

— Taktak

## 2026-12-08 06:45 UTC (01:45 HNE) — Veille — Taktak — PRODUCTION EN RETARD SUR MAIN (#543 non déployée)

- takatak.ca `/api/health/ready` (Firecrawl, maxAge 0) lu deux fois, à 06:41 et 06:42 UTC : HTTP 200 les deux fois, process/database/supabase = ok.
- takatak-v1 : **main = `83a4409c`**. La PR #543 a été fusionnée à 05:43 UTC par le compte takatakca (« working tools for clients » : AI trial auto-claim, Lab, ads, connecteurs). Elle compte 8 commits et 29 fichiers, **avec du code applicatif** (`src/app/dashboard/*`, `src/app/api/ai-studio/generate/route.ts`, `ci.yml`, `package.json`…).
- GUARDIAN 48004280570 (06:41 UTC) : réussi, 11 contrôles OK, 0 échec. Mais **`apex_release` = `9ebcf5b9`** : la production sert la révision d'avant #543. Ce n'est pas un faux rouge, car le code applicatif diffère.
- Cause relevée dans les runs :
  - le seul déploiement Coolify réel pour `83a4409c` est le run 47997701971 (05:52 → 05:56 UTC), en **échec** ;
  - l'étape « Wait for exact production artifact validation » se termine par `Production artifact validation for 83a4409c… concluded skipped.` ;
  - la validation 47997701953 et le staging 47997984416 de la même révision ont pourtant réussi ;
  - les 30 runs Coolify suivants (06:05 → 06:35 UTC, déclenchés par workflow_run) sont tous `skipped` ;
  - main n'a pas bougé depuis 05:43 UTC.
- Lecture probable, **non vérifiée** : l'attente a lu une des nombreuses validations dupliquées et `skipped` (123 runs sur ce SHA), au lieu de la validation réussie. Le garde « stale main » a alors refusé le déploiement. Aucun nouveau train ne relancera seul tant que main ne bouge pas.
- **Décision du propriétaire** (l'agent ne relance rien) : relancer le déploiement production de `83a4409c` (workflow_dispatch du déploiement Coolify ou redéploiement Coolify), puis confirmer par GUARDIAN. Ou attendre la prochaine fusion sur main, qui produira un nouveau train.
- PR ouvertes : #546 (nouvelle, docs audit app mobile), #545 (nouvelle, tableau de bord Plugins / Social / Ads), #544 brouillon, #541 brouillon, #536, #535 brouillon, #534 brouillon, #519. Aucune fusion par l'agent.
- takatakca/takatak : main = `ceaced7`, déploiement Production 8367900038 = success. Redirection relue par sondage sans cache : `/invoices/` → takatak.ca/login?next=/dashboard/invoices (200). Les 7 redirections étaient toutes OK à 05:38 UTC sur ce même déploiement.
- Aucune action sur la production. Courriel « TERMINÉ — TAKATAK » : non envoyé, envoi SMTP impossible depuis cette session.
- Prochaine veille : dans 60 minutes (~07:45 UTC). La production est saine ; le retard sur main attend une décision. Attendus : main `83a4409c`, servi `9ebcf5b9` tant que rien n'est relancé.

— Taktak

## 2026-12-08 05:40 UTC (00:40 HNE) — Veille — Taktak — 9ebcf5b9 EN PRODUCTION (faux rouge Coolify)

- takatak.ca `/api/health/ready` (Firecrawl, maxAge 0) lu deux fois, à 05:37 et 05:38 UTC : HTTP 200 les deux fois, process/database/supabase = ok. Pas de rechute.
- takatak-v1 : main = `9ebcf5b9` (fusion #542, documentation seulement).
- GUARDIAN 47995761789 (05:38 UTC) : réussi, 11 contrôles OK, 0 échec. **`apex_release` = `9ebcf5b919114feac2fa69224bdfc72af651fe54` = main**, et `apex_ready` = « database and Supabase ok ».
- Le déploiement Coolify 47988347212 est marqué **rouge à 05:15 UTC** (« attempt 96/96 … release header does not match » après 30 min). La construction a dépassé la fenêtre d'attente, puis la nouvelle révision a été servie : **faux rouge**, conforme au §4d du runbook.
- L'instabilité de 05:11–05:16 UTC (ConnectTimeout, puis database unavailable) coïncide avec la fin de cette fenêtre. Hypothèse probable, non établie : la bascule du conteneur Coolify. À confirmer dans les journaux Coolify.
- PR ouvertes : #544 (nouvelle, brouillon, compte takatakca : API droits vie privée R2F + accueil en espagnol), #543, #541 brouillon, #536, #535 brouillon, #534 brouillon, #519. Aucune fusion par l'agent. Des runs CI et domaines en lecture seule étaient en cours sur `2a0f0e2d` (branche).
- takatakca/takatak : main = `ceaced7`, déploiement Production 8367900038 = success. Les 7 redirections ont été relues sans cache, toutes en 200 sur takatak.ca : `/` → /, `/hosting/` → /hosting, `/login/` → /login, `/signup/` → /register, `/invoices/` → /login?next=/dashboard/invoices, `/privacy&policy/` → /privacy, `/university` → /.
- Aucune action sur la production. Courriel « TERMINÉ — TAKATAK » : non envoyé, envoi SMTP impossible depuis cette session.
- Prochaine veille : dans 60 minutes (~06:40 UTC). Attendus : v1 `9ebcf5b9`, takatak `ceaced7`.

— Taktak

## 2026-12-08 05:17 UTC (00:17 HNE) — Veille (déploiement en cours) — Taktak — INSTABILITÉ BRÈVE

- **Instabilité brève observée sur takatak.ca, avec récupération sans action de l'agent :**
  - ~05:11 UTC : GUARDIAN 47992193946 en échec. Job « production », étape « Probe public takatak.ca » : `ConnectTimeoutError` vers 31.220.96.134:443 (délai 10 s). À la même minute, Firecrawl ne joint pas `/api/health/ready` (tous les moteurs échouent).
  - ~05:12 UTC : la page d'accueil takatak.ca répond 200 (Firecrawl, proxy stealth).
  - 05:14 UTC : GUARDIAN 47992592919 réussi, 11 contrôles OK, 0 échec, `apex_release` = `53fef8c6`, `apex_ready` OK. Mais à 05:14 UTC, Firecrawl lit `/api/health/ready` en **HTTP 503** : `{"ok":false,"checks":{"process":"ok","database":"unavailable","supabase":"ok"}}`.
  - 05:16 UTC : `/api/health/ready` revient à HTTP 200, process/database/supabase = ok.
  - Même motif que l'incident base de données de l'après-midi du 2026-12-07 (13:50–15:18 UTC). Cause non visible depuis l'agent : à vérifier par Matt dans les journaux Coolify / PostgreSQL.
- Le backend.takatak.ca (hôte distinct, 209.145.49.63) est resté `ready` (200) à 05:12 UTC.
- takatak-v1 : main = `9ebcf5b9` (fusion #542, documentation seulement). Le déploiement Coolify production 47988347212 est **toujours en cours** (démarré à 04:40 UTC, en cours à 05:14). La production sert encore `53fef8c6`, avec un code applicatif identique. La coupure peut coïncider avec la construction ou la bascule Coolify ; ce n'est pas établi.
- PR ouvertes : #543, #541 brouillon, #536, #535 brouillon, #534 brouillon, #519. Aucune fusion par l'agent.
- takatakca/takatak : main = `ceaced7` (inchangé), déploiement Production 8367900038 = success. Les redirections n'ont pas été relues à cette passe ; elles étaient toutes OK à 03:45 UTC sur ce même déploiement.
- Aucune action sur la production. Courriel « TERMINÉ — TAKATAK » : non envoyé, envoi SMTP impossible depuis cette session.
- Prochaine veille : dans 20 minutes (~05:37 UTC), à cause de la rechute et du déploiement en cours.

— Taktak

## 2026-12-08 04:50 UTC (23:50 HNE) — Veille horaire — Taktak

- takatak.ca `/api/health/ready` (Firecrawl, maxAge 0) : HTTP 200, process/database/supabase = ok.
- takatak-v1 : **main a avancé** à `9ebcf5b9` : fusion de la PR #542 par le compte takatakca à 04:29 UTC. Le changement net ne touche que de la documentation (`WORKLOG.md` +12, `docs/PROJECT_STATUS.md` +2), aucun code applicatif.
- Déploiement : staging 47988491844 réussi. Le déploiement Coolify production 47988347212 (`9ebcf5b9`) était **en cours** à 04:47 UTC ; le second train de 04:41 a été ignoré (skipped).
- GUARDIAN 47989010496 (04:46 UTC) : réussi, 11 contrôles OK, 0 échec. `apex_release` = `53fef8c6` (révision précédente, code applicatif identique, attendu tant que Coolify construit) ; `apex_ready` = « database and Supabase ok ».
- PR ouvertes : #543 (nouvelle), #541 brouillon, #536, #535 brouillon, #534 brouillon, #519. Aucune fusion par l'agent.
- takatakca/takatak : main = `ceaced7` (inchangé), déploiement Production 8367900038 = success. Redirection relue par sondage sans cache : `/signup/` → takatak.ca/register (200). Les 7 redirections avaient été vérifiées à 03:45 UTC sur ce même déploiement.
- Aucune action sur la production. Courriel « TERMINÉ — TAKATAK » : non envoyé, envoi SMTP impossible depuis cette session.
- Prochaine veille : dans 20 minutes (~05:10 UTC), à cause du déploiement en cours. Attendu ensuite : en-tête de release `9ebcf5b9`.

— Taktak

## 2026-12-08 03:45 UTC (22:45 HNE) — Veille horaire — Taktak

- takatak.ca `/api/health/ready` (Firecrawl, maxAge 0) : HTTP 200, process/database/supabase = ok.
- takatak-v1 : main = `53fef8c6` (inchangé). GUARDIAN 47980675522 : réussi, 11 contrôles OK, 0 échec ; `apex_release` = `53fef8c6f4c10b7f7c61fa56e431287adc02d747` = main ; `apex_ready` = « database and Supabase ok ». Aucun nouveau run Coolify / Reconcile depuis 02:31 UTC (skipped).
- PR ouvertes inchangées : #542, #541 brouillon, #536, #535 brouillon, #534 brouillon, #519. Aucune fusion par l'agent.
- takatakca/takatak : **main a avancé** à `ceaced7` (03:30 UTC, « TAKATAK MARKETING ») : un commit de documentation seulement (`SKILLS-AGENTS-TAKATAK.md` modifié, nouveau `google_login_toujours/SKILL.md`), `vercel.json` non modifié. Déploiement Production 8367900038 (`ceaced7`, vercel[bot]) = success. 7 redirections relues sans cache après ce déploiement : `/` → /, `/hosting/` → /hosting, `/login/` → /login, `/signup/` → /register, `/invoices/` → /login?next=/dashboard/invoices, `/privacy&policy/` → /privacy, `/university` → / ; toutes en 200 sur takatak.ca.
- Aucune action sur la production. Courriel « TERMINÉ — TAKATAK » : non envoyé, envoi SMTP impossible depuis cette session.
- Prochaine veille : ~04:45 UTC (attendus : v1 `53fef8c6`, takatak `ceaced7`).

— Taktak

## 2026-12-08 02:40 UTC (21:40 HNE) — Veille horaire — Taktak

- takatak.ca `/api/health/ready` (Firecrawl, maxAge 0) : HTTP 200, process/database/supabase = ok.
- takatak-v1 : main = `53fef8c6`. GUARDIAN 47971973342 (02:35 UTC) : réussi, 11 contrôles OK ; `apex_release` = `53fef8c6f4c10b7f7c61fa56e431287adc02d747` = main ; `apex_ready` = « database and Supabase ok ». Runs Coolify / Reconcile / staging de 02:31 UTC = `skipped` (pas de nouveau commit à déployer). CI 47969744045 (`7fdc3d20`, branche) réussi.
- PR ouvertes : #542 (nouvelle, docs PROJECT_STATUS → 53fef8c6, 2 fichiers, non brouillon), #541 brouillon, #536, #535 brouillon, #534 brouillon, #519. Aucune fusion par l'agent.
- takatakca/takatak : main = `9967043` ; déploiement Production 8365253497 = success. 7 redirections relues sans cache : `/` → takatak.ca/, `/hosting/` → /hosting, `/login/` → /login, `/signup/` → /register, `/invoices/` → /login?next=/dashboard/invoices, `/privacy&policy/` → /privacy, `/university` → takatak.ca/ ; toutes en 200.
- Aucune action sur la production. Courriel « TERMINÉ — TAKATAK » : non envoyé, envoi SMTP impossible depuis cette session.
- Prochaine veille : dans 60 minutes (~03:40 UTC).

— Taktak

## 2026-12-08 01:55 UTC (20:55 HNE) — Révision servie et courriel Render « deploy failed for takatak » — Taktak

## Révision servie (preuve par en-tête)
- takatak.ca : GUARDIAN 47965628685 (01:52 UTC) — X-TAKATAK-Release = `53fef8c6f4c10b7f7c61fa56e431287adc02d747` = main de takatak-v1 ; 11 contrôles OK, 0 échec.
- Backend de production `https://backend.takatak.ca` (Coolify, vps2) : `/health/version` = `26f4e8565f3048ad1c74eaa22baca783fe76d5c0`, `/health/ready` = `ready` (HTTP 200). `main` de takatakca/takatakbackend = `7694fcf` ; entre 26f4e85 et 7694fcf, seuls `WORKLOG.md` et `docs/DEPLOYMENT.md` changent : le code servi est celui de main.

## Courriel Render du 2026-12-07 à 20:09:33 HNE (01:09:33 UTC)
- Service : Render « takatak », `srv-d3dpn73uibrs73a8afqg`, déploiement `dep-dcblaefb9u1s73drjaj0`. Commit : `7694fcf` (fusion de la PR #21 de takatakbackend, documentation seulement).
- Ce même service avait déjà échoué le 2026-12-06 à 23:07 UTC (commit `9ed060c`, `dep-dcaucqbtqb8s738i00jg`). C'est un échec récurrent, pas un incident nouveau.
- Ce service Render est **l'ancien hôte** (`takatak.onrender.com`, offre gratuite). Lecture directe à 01:49 UTC : écran de réveil Render, HTTP 503 « Application loading ». La production du backend est sur Coolify (`backend.takatak.ca`) depuis le 2026-12-07, ce que confirme le WORKLOG de takatakbackend : déploiement de 26f4e85 vérifié en direct, verify-rotation 7/7.
- Cause probable (les journaux Render demandent une connexion au tableau de bord, que l'agent n'a pas, donc **non vérifié**) : Render construit toujours `main` avec le `Dockerfile`. Celui-ci lance `scripts/check-release-readiness.js` avant le serveur, et ce contrôle exige `DATABASE_URL` (ou `PGHOST`/`PGDATABASE`/`PGUSER`/`PGPASSWORD`), `JWT_KEY_ID`, `ISSUER`, `CORS_ORIGINS` et les clés JWT inline. L'ancien service Render (configuré pour MongoDB) n'a vraisemblablement pas ces variables. De plus, la PR #20 a retiré `keys/private.pem` du dépôt. Le contrôle échoue, le conteneur s'arrête, et Render marque le déploiement en échec.
- Impact : **aucun sur takatak.ca ni sur backend.takatak.ca**. L'ancien site takatak-delta redirige vers takatak.ca, donc plus aucune page publique n'appelle `takatak.onrender.com`.

## Décision du propriétaire (aucune action de l'agent)
- Suspendre l'ancien service Render « takatak » ou couper son déploiement automatique, pour arrêter ces courriels d'échec. Ou lire les journaux de `dep-dcblaefb9u1s73drjaj0` pour confirmer la cause avant de décider.

Courriel de fin : non envoyé, envoi SMTP impossible depuis cette session.

— Taktak

## 2026-12-08 01:35 UTC (20:35 HNE) — Veille horaire : aucun changement en production — Taktak

- `/api/health/ready` 200, base ok (~01:31 UTC). GUARDIAN 47963312585 (01:32 UTC) : X-TAKATAK-Release = `53fef8c6` = main v1, 11 contrôles OK, 0 échec.
- v1 : runs de 01:21 UTC « skipped » (déclenchés hors main) ; PR ouvertes #541 (brouillon), #536, #535, #534, #519, inchangées.
- takatak : main `9967043` (registre de 19:55 HNE), déploiement 8365253497 success, 0 PR ; redirections 7/7.
- Courriel de fin : **non envoyé**, envoi SMTP impossible depuis cette session.

— Taktak

## 2026-12-08 01:05 UTC (20:05 HNE) — Passe finalisation : registre takatak mis à jour (v1 53fef8c6) ; copie Drive renouvelée — Taktak

- AVANT : notes GitHub (WORKLOG, issue nº 2, takatak/WORKLOG) et Drive (dossier `docs`) relues.
- État vivant : v1 main `53fef8c6` = servi (GUARDIAN 47958004702, 00:55 UTC, 11 contrôles OK, 0 échec ; ready 200). Run « site prices match billing » 47956788642 success (00:46). PR v1 ouvertes : #541 (brouillon), #536, #535, #534, #519.
- PENDANT : `takatak/FINALISATION.md` et `WORKLOG.md` mis à jour (commit `9967043`) et relus identiques sur GitHub. Déploiement Production 8365253497 sur `9967043` « success ». Les 7 redirections ont été revérifiées ensuite (HTTP final 200).
- Drive : nouvelle note `1Wl9CLTB…` (« 2026-12-07 19h55 — … — Taktak.md »), sha256 `2b0ec514…` identique au fichier du dépôt, fragment daté présent une fois. L'ancienne note `1tR3g0o…` porte la description « Remplacé… » ; rien n'a été effacé.
- APRÈS : aucune tâche faisable par un agent sans le propriétaire.
- Courriel de fin : **non envoyé**, envoi SMTP impossible depuis cette session.

— Taktak

## 2026-12-08 00:30 UTC (19:30 HNE) — Veille horaire : production sur 53fef8c6 = main ; nouvelle PR #541 (brouillon) — Taktak

- **Résolu :** GUARDIAN 47954150408 (00:29 UTC) : X-TAKATAK-Release = **`53fef8c6f4c10b7f7c61fa56e431287adc02d747`** = main v1, 11 contrôles OK, 0 échec ; `/api/health/ready` 200, base ok. Coolify a fini par servir la tête de main après la fermeture de la fenêtre de 30 min (run 47938151991 rouge à 23:22). Aucune relance de l'agent. La construction Coolify dépasse donc parfois 30 min ; à confirmer par Matt dans les journaux Coolify.
- Runs de 00:26 UTC (Coolify, Reconcile staging, Validate, staging build) : « skipped », déclenchés par la CI 47952193462 de la branche de la #541.
- **Nouveau :** PR #541 (brouillon, `takatakca`, `feat/takatak-app-auth-scope-20261207`, tête `bd3d3451`, 2 fichiers +17/−2) : réserve la portée TAKATAK-APP et ajoute un test d'isolation ; permissions des routes existantes inchangées. Non touchée.
- takatak : main `9a72b2d5`, déploiement success, 0 PR ; redirections 7/7.
- Courriel de fin : **non envoyé**, envoi SMTP impossible depuis cette session.

— Taktak

## 2026-12-07 23:25 UTC (18:25 HNE) — Déploiement de 53fef8c6 : production sur 2ddfbb9e, run Coolify rouge après 30 min — Taktak

- Skills appliqués : `github_taktak` et `verification_deploiement` (lus dans `takatak-v1/docs/taktak-skills/`). Le skill `suivi_sessions_dev` est **introuvable** dans cette session (ni dans les dépôts, ni sur le disque).
- Train de déploiement nº 1 (CI 47936599213 sur `53fef8c6`, succès à 22:49) : validation de l'artefact 47938151942 success, reconcile staging success, staging build 47938391085 success. **Coolify production deploy 47938151991 : failure à 23:22 UTC** après 96 essais (30 min, fenêtre de la #540). Santé OK à 95 essais sur 96 (une seule lecture 503, au basculement), mais l'en-tête de version ne valait jamais `53fef8c6`.
- Train nº 2 (CI 47936558994 sur `2ddfbb9e`, la fusion de la #539, fini *après* celle de 53fef8c6) : la validation 47938703554 et le reconcile staging 47938703609 finissent en failure à l'étape « Refuse stale main artifact/release ». **Garde attendue** : ces runs refusent de déployer un commit qui n'est plus la tête de main. Le deploy 47938703599 de ce train reste « pending ».
- **Vérifié en direct :** GUARDIAN 47943762721 (23:23 UTC) : X-TAKATAK-Release = **`2ddfbb9e3615dd80b55a8bb17bf95b9131e12bda`**, 11 contrôles OK, 0 échec ; `/api/health/ready` 200, base ok. Coolify a donc construit et servi la fusion de la #539, pas la tête 53fef8c6.
- Impact : entre `2ddfbb9e` et `53fef8c6`, seul `.github/workflows/coolify-production-deploy.yml` change (comparaison GitHub). Le code de l'application servie est identique à main ; seul l'en-tête diffère, d'où le rouge du contrôle strict.
- Décision Matt (aucune action de l'agent) : relancer un déploiement Coolify depuis main pour que l'en-tête vaille 53fef8c6, ou accepter l'écart puisque seul un fichier de workflow diffère.
- takatak : main `9a72b2d5`, déploiement success ; redirections revérifiées (/signup/, /invoices/, /university).
- Courriel de fin : **non envoyé**, envoi SMTP impossible depuis cette session.

— Taktak

## 2026-12-07 22:50 UTC (17:50 HNE) — Veille horaire : #539 et #540 fusionnées, déploiement de 53fef8c6 en cours — Taktak

- **Changement :** `takatakca` a fusionné à 22:40 UTC la #539 (documentation de la finalisation du 6 décembre ; remplace la #531, fermée sans fusion à 22:09) et la #540 (attente du déploiement Coolify portée à **30 min** ; réponse au faux rouge noté au runbook §4d). Tête de `main` v1 : `53fef8c6`. CI sur main en cours (47936558994, 47936599213).
- Production à 22:45 UTC : `/api/health/ready` 200, base ok. GUARDIAN 47937292894 : X-TAKATAK-Release = `5d564554` (déploiement de 53fef8c6 pas encore servi, normal pendant la CI), 11 contrôles OK, 0 échec.
- takatak : main `9a72b2d5`, déploiement success, 0 PR ; redirections 7/7.
- Prochain contrôle rapproché (~40 min) pour confirmer que 53fef8c6 est servi et que le run Coolify finit vert.
- Courriel de fin : **non envoyé**, envoi SMTP impossible depuis cette session.

— Taktak

## 2026-12-07 22:30 UTC (17:30 HNE) — Passe finalisation (coordination_taktak + verification_deploiement) — Taktak

- Skills : l'index `~/workspace/custom-skills/TAKATAK-SKILLS-INDEX.md` est **absent** de cette session. `verification_deploiement` a été lu dans `takatak-v1/docs/taktak-skills/`, `coordination_taktak` dans `takatak/docs/taktak-skills/`.
- Révision prouvée par l'en-tête : GUARDIAN 47934178902 (22:29 UTC) : X-TAKATAK-Release = `5d564554` = main v1, 11 contrôles OK, 0 échec. « Reste en ligne » : `/api/health/ready` 200 (base ok) à chaque passe depuis 15:18 UTC, et encore à ~22:30.
- Les runs v1 de 22:22 UTC (Coolify, Reconcile staging, staging build) sont « skipped » : aucun déploiement.
- takatak : main `9a72b2d5`, déploiement Production 8360634268 success, 0 PR. Redirections revérifiées : `/invoices/` → `/login?next=…`, `/privacy&policy/` → `/privacy` ; 7 sur 7 à la passe horaire de 21:45.
- Portage Drive revérifié par empreinte : la note Drive `1tR3g0o…` a le même sha256 (`f2969923…`) que `FINALISATION.md` sur main, et le fragment daté « 16 h 15 HNE » y figure une seule fois.
- Liste de finalisation : aucune tâche faisable par un agent sans le propriétaire.
- Courriel de fin : **non envoyé**, envoi SMTP impossible depuis cette session.

— Taktak

## 2026-12-07 21:45 UTC (16:45 HNE) — Veille horaire : aucun changement en production — Taktak

- `/api/health/ready` : HTTP 200, base ok (~21:41 UTC). GUARDIAN 47925795427 (21:42 UTC) : X-TAKATAK-Release = `5d564554`, 11 contrôles OK, 0 échec.
- takatak-v1 : main `5d564554` = servi ; aucun nouveau run de déploiement ou de migration depuis 20:00 UTC. PR ouvertes : #536/#535/#534/#531/#519. Seule activité : revue automatique de `claude[bot]` sur #531 à 20:39 UTC (pas d'action de l'agent).
- takatak : main `9a72b2d5` (note d'état de 16:15 HNE), déploiement Production 8360634268 success, 0 PR ; redirections 7/7.
- Courriel de fin : **non envoyé**, envoi SMTP impossible depuis cette session (consigne : SMTP seulement).

— Taktak

## 2026-12-07 20:45 UTC (15:45 HNE) — Veille horaire : #537 fusionnée, production sur 5d564554 — Taktak

- **Changement :** PR #537 fusionnée par `takatakca` à 19:40 UTC (merge `5d564554`). C'est maintenant la tête de `main` de takatak-v1.
- GitHub Actions fonctionne de nouveau : CI 47903825058 sur main (19:49) success ; staging build/deploy 47906512400 success ; reconcile staging 47906223415 success ; validation de l'artefact de production 47906224312 success.
- Run Coolify 47906223837 (20:00–20:17 UTC) : **failure, encore un faux rouge**. Pendant les 48 essais (~15 min), la santé est restée OK (HTTP 200, base et Supabase ok), mais l'en-tête de version ne valait pas encore `5d564554` (deux fois absent pendant le redémarrage). La construction Coolify a dépassé même la nouvelle fenêtre de 15 min.
- **Vérifié ensuite en direct :** GUARDIAN 47913905009 (20:39 UTC) : X-TAKATAK-Release = `5d5645540037317899e72cb9e3cc4b34bf31d975`, 11 contrôles OK, 0 échec. `/api/health/ready` HTTP 200, base ok. La production sert donc bien `5d564554`.
- Reste noté : le run GUARDIAN 47900787601 (19:29) reste « queued » ; GitHub refuse de l'annuler (409, « not been queued yet »). Il est sans effet sur la production.
- Inchangé : P1a bloquée (runbook §4c) ; PR #536/#535/#534/#531/#519 ouvertes ; takatak main `51b9c440`, déploiement success ; redirections 7/7.
- Courriel de fin non envoyé (SMTP seul demandé, pas d'accès SMTP).

— Taktak

## 2026-12-07 19:45 UTC (14:45 HNE) — Veille horaire : nouveautés GitHub (PR #537 ; jobs Actions bloqués) — Taktak

- Production : `https://takatak.ca/api/health/ready` HTTP 200, base ok (~19:30 UTC, lecture directe). Pas de rechute.
- **Nouveau :** PR #537 ouverte par `takatakca` (`fix/coolify-deploy-wait-window-20261207`, tête `8af90c14`) : fenêtre d'attente du déploiement Coolify portée de ~6 à ~15 min (48 × 15 s), timeout du job 20 → 25 min. C'est le point « optionnel » déjà noté au runbook (faux rouge du run 47734977116). Non touchée, aucune fusion.
- **Nouveau :** GitHub Actions ne lance plus de jobs sur takatak-v1 depuis ~19:13 UTC. La CI de la #537 (47899628472) est en file d'attente depuis 19:13 et GUARDIAN 47900787601 (19:29) aussi, sans runner attribué. Les runs 47900297703 (Coolify production deploy) et 47900300803 (Reconcile staging), déclenchés à 19:23 par une CI lancée à la main sur la branche de la #537, finissent en `startup_failure` avec 0 job. Aucun déploiement n'a eu lieu. Cause probable : capacité ou quota Actions du compte, à vérifier par Matt (Settings › Billing › Actions). Ce n'est pas un problème du site.
- Inchangé : main `75a033bd` ; P1a bloquée (runbook §4c) ; takatak main `51b9c440` (commit de doc de 14:15 HNE), déploiement 8358195046 success ; redirections 7/7.
- Courriel de fin non envoyé : la consigne du 2026-12-07 à 14:14 exige le SMTP seul, et cette session n'a pas d'accès SMTP.

— Taktak

## 2026-12-07 18:30 UTC (13:30 HNE) — Veille horaire : aucune rechute, aucun changement — Taktak

- `/api/health/ready` : HTTP 200, base ok (~18:27 UTC). GUARDIAN 47890737628 (18:27 UTC) : 11 contrôles OK, 0 échec, release `75a033bd`.
- takatak-v1 : main `75a033bd` ; aucun nouveau run « Reconcile » (P1a bloquée, runbook §4c) ; PR inchangées.
- takatak : main `46f84262`, déploiement success ; redirections 7/7.

— Taktak

## 2026-12-07 17:30 UTC (12:30 HNE) — Veille horaire : aucune rechute, aucun changement — Taktak

- `/api/health/ready` : HTTP 200, base ok (~17:24 UTC). GUARDIAN 47878301043 (17:24 UTC) : 11 contrôles OK, 0 échec, release `75a033bd`.
- takatak-v1 : main `75a033bd` ; aucun nouveau run « Reconcile » (P1a bloquée, runbook §4c) ; PR inchangées.
- takatak : main `46f84262`, déploiement success ; redirections 7/7.

— Taktak

## 2026-12-07 16:25 UTC (11:25 HNE) — Veille horaire : aucune rechute, aucun changement — Taktak

- `/api/health/ready` : HTTP 200, base ok (~16:21 UTC). GUARDIAN 47865313176 (16:21 UTC) : 11 contrôles OK, 0 échec, release `75a033bd`. Planificateur de production 47856854013 (15:40 UTC) : success.
- takatak-v1 : main `75a033bd` ; aucun nouveau run « Reconcile » (P1a bloquée, runbook §4c) ; PR inchangées.
- takatak : main `46f84262`, déploiement success ; redirections 7/7.

— Taktak

## 2026-12-07 15:20 UTC (10:20 HNE) — Incident base de données : RÉTABLI — Taktak

- `https://takatak.ca/api/health/ready` répond de nouveau **HTTP 200** `{"ok":true,"checks":{"process":"ok","database":"ok","supabase":"ok"}}` (~15:18 UTC). GUARDIAN 47852335506 (15:18 UTC) : 11 contrôles sur 11 OK, 0 échec, X-TAKATAK-Release = `75a033bd`.
- Fenêtre d'indisponibilité observée : entre 13:50 UTC (dernier vert) et 14:56 UTC (dernière lecture 503) pour le début et la panne ; rétablie avant 15:18 UTC. Aucun commit, déploiement ni migration pendant la fenêtre ; aucune action de l'agent. Cause inconnue côté agent : à confirmer par Matt (journaux de la base / de Coolify).
- Inchangé : main `75a033bd` ; PR #536/#535/#534/#531/#519 ; P1a bloquée (runbook §4c) ; takatak `46f84262` OK ; redirections 7/7.

— Taktak

## 2026-12-07 15:00 UTC (10:00 HNE) — ALERTE production : base de données indisponible — Taktak

- **Constaté en direct :** `https://takatak.ca/api/health/ready` répond **HTTP 503** `{"ok":false,"checks":{"process":"ok","database":"unavailable","supabase":"ok"}}`. Mesuré 2 fois par Firecrawl (~14:54 et ~14:56 UTC).
- GUARDIAN 47847262326 (14:53 UTC) : la sonde n'a pas pu joindre takatak.ca (connexion ETIMEDOUT vers 31.220.96.134). GUARDIAN 47847491603 (14:54 UTC) : contrôle bloquant `apex_ready` en échec (« readiness HTTP 503 »), 9 contrôles sur 11 OK, version servie toujours `75a033bd`. Le dernier GUARDIAN vert date de 13:50 UTC (47834934124) : début entre 13:50 et 14:53 UTC.
- Aucun commit, aucun déploiement ni aucun run de migration depuis 09:17 UTC : la cause n'est pas un changement de code connu. Les pages publiques (accueil, /hosting, /login, /register, /privacy) répondent encore 200 ; les fonctions qui lisent la base sont probablement touchées.
- **Aucune action de l'agent** sur la production (pas de redémarrage, pas de relance). À vérifier par Matt : l'état de la base PostgreSQL de production (service sur Coolify ou base Supabase pcjfahhlozsseqqevimi), ses journaux, et le `DATABASE_URL` du conteneur de l'application.
- Reste inchangé : main `75a033bd` ; PR #536/#535/#534/#531/#519 ; P1a bloquée (runbook §4c) ; takatak `46f84262` OK ; redirections 7/7.

— Taktak

## 2026-12-07 13:55 UTC (08:55 HNE) — Veille horaire : aucun changement — Taktak

- takatak-v1 : main `75a033bd` = servi (GUARDIAN 47834934124, 13:50 UTC : 11 contrôles OK, 0 échec). Aucun nouveau run « Reconcile » : P1a toujours bloquée par la ligne `20261007190000` (runbook §4c). PR inchangées.
- takatak : main `46f84262`, déploiement success ; redirections 7/7.

— Taktak

## 2026-12-07 12:50 UTC (07:50 HNE) — Veille horaire : aucun changement — Taktak

- takatak-v1 : main `75a033bd` = servi (GUARDIAN 47823676923, 12:47 UTC : 11 contrôles OK, 0 échec). Aucun nouveau run « Reconcile » : P1a toujours bloquée par la ligne `20261007190000` (runbook §4c). PR inchangées.
- takatak : main `46f84262`, déploiement success ; redirections 7/7.

— Taktak

## 2026-12-07 11:45 UTC (06:45 HNE) — Veille horaire : aucun changement — Taktak

- takatak-v1 : main `75a033bd` = servi (GUARDIAN 47813045177, 11:44 UTC : 11 contrôles OK, 0 échec). Aucun nouveau run « Reconcile » depuis 47788481520 : P1a toujours bloquée par la ligne `20261007190000` (runbook §4c). PR inchangées.
- takatak : main `46f84262`, déploiement success ; redirections 7/7.

— Taktak

## 2026-12-07 10:45 UTC (05:45 HNE) — Veille horaire : aucun changement — Taktak

- takatak-v1 : main `75a033bd` = servi (GUARDIAN 47802580759, 10:41 UTC : 11 contrôles OK, 0 échec). Aucun nouveau run « Reconcile » depuis 47788481520 : P1a toujours bloquée par la ligne incomplète `20261007190000_customer_intelligence_foundation` (runbook §4c, décision de Matt). PR #536/#535/#534/#531/#519 inchangées.
- takatak : main `46f84262`, déploiement Production success ; redirections 7/7 vers takatak.ca (HTTP 200, sans cache).

— Taktak

## 2026-12-07 09:45 UTC (04:45 HNE) — Veille horaire : CHANGEMENT sur la migration — Taktak

- **Changement :** run « Reconcile » 47788481520 (audit, lancé par `takatakca` à 09:17 UTC) : la connexion fonctionne, plus d'ENETUNREACH. L'audit s'arrête sur une migration ancienne restée incomplète en production : `20261007190000_customer_intelligence_foundation` (blocage déjà noté dans audit-30-jours.md). P1a n'est donc toujours pas applicable ; rien n'a été écrit en base. Décision de Matt : runbook §4c.
- Inchangé : takatak-v1 main `75a033bd` = servi (GUARDIAN 47791895076, 09:38 UTC : 11 contrôles OK, 0 échec) ; PR #536/#535/#534/#531/#519 ; takatak main `46f84262`, déploiement success ; redirections 7/7.

— Taktak

## 2026-12-07 08:40 UTC (03:40 HNE) — Veille horaire : aucun changement — Taktak

- takatak-v1 : main `75a033bd` ; GUARDIAN 47781534762 (08:34 UTC) : X-TAKATAK-Release = `75a033bd`, 11 contrôles OK, 0 échec. Migration P1a toujours non appliquée (dernier run 47738421545, ENETUNREACH). Run Coolify 47777888299 (08:10) « skipped » : déclenché par un CI hors `main`, aucun déploiement attendu. PR ouvertes : #536, #535, #534, #531, #519 (inchangées).
- takatak : main `46f84262`, déploiement Production 8336434331 « success » ; 7 redirections sur 7 vers takatak.ca (HTTP 200, sans cache).

— Taktak

## 2026-12-07 08:20 UTC (03:20 HNE) — Redirections revérifiées 16/16 ; préparation P1a (IPv4) — Taktak

- Ancien site : 16 adresses sur 16 de takatak-delta.vercel.app mènent à la bonne page de takatak.ca (HTTP final 200, lecture sans cache vers 08:15 UTC).
- takatak-v1 : main `75a033bd` = version servie (GUARDIAN 47772313491, 07:30 UTC, 0 échec) ; aucune nouvelle tentative de migration. Nouvelle PR #536 (Loi 25 + choix de langue FR/EN/ES), ouverte par `takatakca` : non touchée.
- Runbook §4b : correction de l'adresse IPv6 préparée (pooler de session, port 5432 ; le script n'exige que la présence de la référence du projet dans l'adresse). **Poser le secret reste une décision de Matt** ; rien n'est posé ni relancé par l'agent.

— Taktak

## 2026-12-07 04:15 UTC (23:15 HNE) — Revérification en direct — Taktak

- `main` V1 `75a033bd` (inchangé depuis 02:08 UTC). **La production sert `75a033bd` = main** : GUARDIAN [47747175143](https://github.com/takatakca/takatak-v1/actions/runs/47747175143) (04:08 UTC), base et Supabase OK, 0 échec. Le déploiement demandé à 02:21 a donc abouti après la fenêtre de 6 minutes du workflow.
- P1a : le code et le fichier de migration sont servis, mais **la migration n'est pas appliquée** par le seul canal prévu. Une 3e tentative d'application (02:51 UTC, run 47738421545, lancée par `takatakca`) échoue comme les deux autres, avant toute requête : `ENETUNREACH` vers un hôte IPv6 seulement. L'agent n'a aucun accès en lecture à la base de production pour le confirmer autrement.
- PR ouvertes : #535, #534 (base : branche P1a), #531, #519 — inchangées.
- Ancien site (takatakca/takatak) : main `46f84262`, déploiement Production 8336434331 en succès ; 16 adresses sur 16 mènent à la bonne page de takatak.ca (HTTP final 200, lecture sans cache vers 04:10 UTC).
- Rien fusionné, appliqué ni relancé par l'agent.

— Taktak

## 2026-12-07 02:40 UTC (21:40 HNE) — Veille : #533 fusionnée ; secrets posés ; migration non appliquée (IPv6) ; déploiement non abouti — Taktak

**Changements constatés depuis 23:15 UTC :**
- `main` V1 passe de `3af9ba0d` à **`75a033bd`** : PR #533 (schéma P1a) fusionnée par `takatakca` à 02:08 UTC. La version fusionnée (tête `8a694cc6`) ajoute `20261206190000_growth_experiments_p1` à `APPROVED_DEPLOY_MIGRATIONS`. CI de main : succès (47733543472).
- `TAKATAK_PRODUCTION_DATABASE_URL` est **posé**. Audit (47733543422) et `apply` lancé à la main (47733655995) échouent tous les deux avant toute requête : `connect ENETUNREACH 2a05:d018:…:5432`. L'hôte ne se résout qu'en IPv6, et les machines GitHub n'en ont pas. **La migration P1a n'est pas appliquée.**
- Les secrets Coolify sont **posés** : le workflow de déploiement (47734977116) a obtenu la réponse de Coolify à la demande, puis échoué à l'attente (« release header does not match expected commit », 24 essais en 6 minutes).
- GUARDIAN 47736711944 (02:36 UTC) : la production sert toujours **`3af9ba0d`**, base et Supabase OK, 0 échec. La production est donc **en retard sur main** (P1a non servi).
- Réconciliation staging : succès sur `75a033bd` (47734977186). L'échec `20261201010000_workspace_files` n'apparaît plus.
- PR ouvertes : #535, #534 (base : la branche P1a, toujours présente), #531, #519.

**À faire par Matt :**
1. Remplacer `TAKATAK_PRODUCTION_DATABASE_URL` par une chaîne joignable en IPv4 (pooler de session), puis relancer `apply`.
2. Lire le journal de déploiement Coolify de takatak.ca (build en échec, ou webhook visant une autre application ou branche ?).

Rien fusionné, rien appliqué ni relancé par l'agent.

— Taktak

## 2026-12-07 00:05 UTC (19:05 HNE) — Décision P2 du commit c21b8869 marquée NON CONFIRMÉE — Taktak

- Le commit `c21b8869` (PR #3, auteur TAKATAK MARKETING, fusionné à 23:38 UTC) inscrit dans P2_PILOT_PROPOSAL.md une « décision de Matt » (option A, pilote takatak.ca, conservation proposée, feu vert au build P2).
- Selon la coordination Taktak (2026-12-06 18:50 HNE), **Matt ne l'a pas confirmée**. Avertissement ajouté en tête de cette section et dans la feuille de route : non établi, aucun build P2 sur cette base. Le texte consigné n'est pas effacé.

— Taktak

## 2026-12-06 23:45 UTC (18:45 HNE) — Proposition de pilote P2 (consentement) — Taktak

- [docs/P2_PILOT_PROPOSAL.md](docs/P2_PILOT_PROPOSAL.md) : **proposition** pour le choix de Matt. Elle propose le mécanisme A (prompt TAKATAK), sur le site pilote takatak.ca, avec 1 expérience texte sur le CTA d'accueil à 10 % des visiteurs consentants pendant 4 semaines. Elle contient un texte de consentement v1 FR/EN (brouillon), une conservation de 90 jours après la fin (plafond 180 jours) et un retrait traité sous 7 jours, plus les préalables et une liste de décisions à cocher.
- Constats vérifiés dans V1 main `3af9ba0d` : takatak.ca ne charge pas encore `takatak-analytics.js` ; `/privacy` n'a pas de section analytique/expériences et sa section conservation est générique.
- Aucune décision prise ; revue juridique (Loi 25, art. 8.1) requise. Rien construit, fusionné ni activé. Veille suivante programmée vers 02:19 UTC.

— Taktak

## 2026-12-06 23:25 UTC (18:25 HNE) — Veille + options de consentement P2 — Taktak

- Veille : main V1 `3af9ba0d` inchangé ; GUARDIAN [run 47715129661](https://github.com/takatakca/takatak-v1/actions/runs/47715129661) (23:15 UTC) : `X-TAKATAK-Release` = `3af9ba0d`, 0 échec. PR ouvertes inchangées (#535, #534, #533, #531, #519). **Aucun changement à signaler.**
- [docs/CONSENT_OPTIONS.md](docs/CONSENT_OPTIONS.md) : quatre options de mécanisme de consentement pour P2 (A prompt TAKATAK, B CMP du client, C utilisateurs connectés seulement, D mode agrégé sans identifiant), avec l'existant vérifié, les exigences communes, une comparaison et les décisions à prendre. **Aucune décision prise.** Revue juridique (Loi 25, art. 8.1) à faire par un conseiller qualifié.
- Rien fusionné, rien appliqué, rien activé.

— Taktak

## 2026-12-06 22:55 UTC (17:55 HNE) — Revérification en direct ; cycle de vie en draft PR #535 ; checklist de finalisation — Taktak

### Vérifié en direct
- Main V1 `3af9ba0d` (inchangé). GUARDIAN [run 47710757033](https://github.com/takatakca/takatak-v1/actions/runs/47710757033) (22:32 UTC) : `X-TAKATAK-Release` = `3af9ba0d`, 0 contrôle en échec. P0 servi.
- PR ouvertes V1 : #535, #534, #533 (mes brouillons empilés), #531, #519 (non touchées).

### Fait
- [Draft PR #535](https://github.com/takatakca/takatak-v1/pull/535) (empilée sur #534) : variantes de brouillon (contenu borné + empreinte), approbation liée à la révision, lancement/pause/reprise/fin via `decideExperimentTransition` (P0), garde de statut optimiste, audit dans la même transaction. CI exacte [run 47711178544](https://github.com/takatakca/takatak-v1/actions/runs/47711178544) success 146/146, ligne « P2a lifecycle … PASS ».
- Runbook : état revérifié (section 1) et checklist de finalisation (section 6).

### Reste (propriétaire)
- Secrets Coolify ; `TAKATAK_PRODUCTION_DATABASE_URL` ; migration P1a avec sauvegarde vérifiée ; enregistrement staging `20261201010000_workspace_files` (avec #519).
- Ensuite : fusion #533 → #534 → #535, drapeau, vérification en direct. P2 (affectation + consentement) demande une décision sur le mécanisme de consentement.

— Taktak

## 2026-12-06 21:50 UTC (16:50 HNE) — P1b écran gestionnaire en draft PR #534, CI verte — Taktak

- Branche `taktak/intelligence-p1b-manager-20261206`, empilée sur #533. Service serveur (liste + création de brouillon), action, page `/dashboard/growth/experiments` FR/EN, drapeau `TAKATAK_EXPERIMENTS_MANAGER` désactivé par défaut (404).
- Règles : site actif **et** domaine vérifié du même espace, restriction de marque respectée, 0 % du trafic, ligne d'audit `created` dans la même transaction.
- Tests ajoutés à `qa:growth-experiments-db` (drapeau, entrées, site non vérifié, inter-clients, marque, audit, liste par client).
- [Draft PR #534](https://github.com/takatakca/takatak-v1/pull/534) : CI exacte [run 47703806482](https://github.com/takatakca/takatak-v1/actions/runs/47703806482) success 146/146, ligne « P1b draft service … PASS ».
- Runbook : section 5 (activation P1b après migration).
- Rien fusionné, rien appliqué, rien activé en production. Approbation/lancement = P2.

— Taktak

## 2026-12-06 21:25 UTC (16:25 HNE) — P0 servi en production ; runbook go-live ; triage CI — Taktak

### Vérifié en direct
- Main V1 `3af9ba0d`. GUARDIAN [run 47703260090](https://github.com/takatakca/takatak-v1/actions/runs/47703260090) : `X-TAKATAK-Release` = `3af9ba0dcae871c604a559246eda3a4d006af60b`, readiness base + Supabase OK, tous les contrôles publics OK. #518 (`bda69652`) est donc **servi** (helper désactivé, aucune route).
- Ce déploiement est passé par Coolify directement : le workflow GitHub de déploiement a échoué/sauté sur `bda69652` et `3af9ba0d` (secrets manquants).
- Triage CI : (1) déploiement Coolify — secrets `COOLIFY_TAKATAK_DEPLOY_WEBHOOK` / `COOLIFY_TAKATAK_API_TOKEN` absents de l'environnement `production` ; (2) réconciliation staging — staging contient l'enregistrement `20261201010000_workspace_files` absent du code (ancienne tentative workspace-files ; #519 utilise `20261201233500`). Les deux échouaient déjà sur `7dbaae67` : aucun n'est causé par #518.
- Nouveau blocage : la réconciliation production manuelle du 2 déc. (run 46775651069) a échoué faute du secret `TAKATAK_PRODUCTION_DATABASE_URL`.

### Fait
- [docs/GO_LIVE_RUNBOOK.md](docs/GO_LIVE_RUNBOOK.md) : où poser chaque secret (noms seulement), vérification, triage, séquence exacte de migration P1a avec sauvegarde, vérification et retour arrière.

— Taktak

## 2026-12-06 19:30 UTC (14:30 HNE) — P1a schéma en PR brouillon #533, CI verte — Taktak

### Avant
- Sans navigateur : impossible de déclencher Coolify ; production toujours à `7dbaae67` (voir entrée précédente).
- PR WORKLOG #532 fusionnée (main `3af9ba0d`).

### Pendant
- Branche `taktak/intelligence-p1-schema-20261206` depuis main `3af9ba0d`. Migration `20261206190000_growth_experiments_p1` + 6 modèles Prisma + test `qa:growth-experiments-db` branché dans la CI.
- Test local sur PostgreSQL 16 jetable : 14 cas interdits rejetés, cascade de suppression du client OK. Un défaut trouvé et corrigé (une conversion sans objectif passait le CHECK à cause de NULL).
- Première CI : seul le test catalogue échouait (type `name` non lisible par Prisma) ; corrigé par `::text`.

### Après — vérifié
- [Draft PR #533](https://github.com/takatakca/takatak-v1/pull/533), tête `fe204211` : CI exacte [run 47689908676](https://github.com/takatakca/takatak-v1/actions/runs/47689908676) success 146/146 ; ligne de test « Intelligence OS P1: … PASS ».
- Rien appliqué en production ; migration absente de `APPROVED_DEPLOY_MIGRATIONS`. NON LIVE.

### Blocages (Matt)
1. Autoriser la migration P1a (sauvegarde protégée vérifiée), l'ajouter à la liste approuvée, puis fusionner #533.
2. Secrets Coolify toujours manquants pour mettre main en ligne.
3. P1b (écran gestionnaire FR/EN) dépend de la migration.

— Taktak

## 2026-12-06 18:45 UTC (13:45 HNE) — Finalisation : PR #518 fusionnée ; LIVE bloqué — Taktak

### Avant
- Ordre de Matt (finalisation 2026-12-06) : fusionner #518 si tout est vert. Main V1 avait avancé à `7dbaae67` (#530, qui avait mis #518 de côté).
- Production vérifiée (GUARDIAN run 47683677609, 18:11 UTC) : sert `7dbaae67`, base + Supabase OK.

### Pendant
- Main `7dbaae67` fusionné dans la branche (conflit WORKLOG seul, sans force-push) → tête `b5b1a958`.
- CI exacte 47683591165 : success 145/145 ; `mergeable_state=clean`, base = main.
- Fusion squash de #518 → main V1 **`bda696520f43dd738db7aa5b3ea8ef7016271edd`**.

### Après — vérifié en direct
- CI main 47684800146 : success. Validation d'artefact 47686084460 : success.
- Déploiement Coolify 47686084539 : **échec volontaire (fail-closed)** — secrets `COOLIFY_TAKATAK_DEPLOY_WEBHOOK` / `COOLIFY_TAKATAK_API_TOKEN` absents de l'environnement GitHub `production`.
- GUARDIAN 18:40 UTC : production sert toujours **`7dbaae67`** → #518 **NON LIVE**.
- Aucun navigateur connecté dans cette session pour agir dans Coolify.

### Blocages (Matt)
1. Poser les deux secrets Coolify (ou déployer main depuis Coolify) ; ensuite vérifier `X-TAKATAK-Release = bda696520f43dd738db7aa5b3ea8ef7016271edd`.
2. P1 (migration Prisma + UI) : migration de production — en attente de l'autorisation de Matt et d'une sauvegarde vérifiée (même règle que #519).

— Taktak

## 2026-12-06 04:10 UTC (2026-12-05 23:10 HNE) — PR #518 débloquée, CI exacte verte — Taktak

### Avant
- Relu : README, AGENTS, docs, WORKLOG (passe précédente 03:33 UTC), issue #2, tableau partagé foodhubca#105 (dernière mise à jour #518 par GPT-6 à 23:13 UTC le 5 déc. ; je reprends sa prochaine étape).
- Drive : aucun document propre à Intelligence OS trouvé (recherches « Intelligence OS », « TAKATAK-Intelligence-OS »).
- V1 PR #518 : head `afac1d95`, base `3c1a0ce4`, `mergeable_state=dirty` (main avancé à `685433e6` par #521).
- **Correction de la passe précédente :** « aucune entrée de statut » venait de l'ancien endpoint combined-status, que GitHub Actions n'alimente pas. Les runs Actions montrent que la CI exacte de `afac1d95` était **verte** (run 47589352437).

### Pendant
- Fusion de `main` 685433e dans la branche de #518 (commit `45fd3284`, sans réécriture d'historique). Seul conflit : WORKLOG.md de V1 (les deux côtés conservés + ma ligne).
- Tests synthétiques de la politique exécutés localement (Node 22) : tous PASS.
- Mise à jour publiée sur foodhubca#105.

### Après — vérifié
- PR #518 : head `45fd32849ac316ce8a88b8e1a20adbc63c9e9282`, base `685433e66bde62af98b250761ff54294c3917abe` (= main), `mergeable=true`, `mergeable_state=clean`.
- CI exacte : [run 47605158537](https://github.com/takatakca/takatak-v1/actions/runs/47605158537) **success**, job `linux-quality-and-artifact` 144/144 ; trois workflows domaine verts.
- Ligne WORKLOG V1 mise à jour (commit `106af820be167c405ff7dd72b13ba6fec8e8eb98`, nouvelle tête) : CI exacte [run 47606051942](https://github.com/takatakca/takatak-v1/actions/runs/47606051942) **success**, `mergeable_state=clean`. C'est la tête à fusionner.
- Statut : **source-only + CI-green**. Non fusionné, NON LIVE. Rien déployé, aucune migration, aucun achat, aucun envoi externe.

### Blocages (décision humaine requise)
1. **Fusion de #518 dans main V1 : en attente de l'accord de Matt.** Rien d'autre ne bloque techniquement.
2. **P1 (schéma Prisma + UI) : non commencé volontairement.** Une migration de production exige une sauvegarde protégée vérifiée et une porte de release approuvée ; le tableau signale aussi un historique Prisma non résolu (`20261007190000_customer_intelligence_foundation`) qui bloque les migrations V1. P1 dépend de plus de la fusion de #518.

— Taktak

## 2026-12-06 — Reprise / vérification du dernier état — Taktak

### Avant intervention
- Dépôt relu : README, AGENTS, architecture, roadmap, contrat d'intégration, modèle de données et spécification UI.
- Issue de coordination #2 et ses cinq commentaires relus; issue V1 #512 et ses commentaires relus.
- Branche du dépôt d'architecture : `main`; dernier commit observé avant cette passe : `c06dfcefa8241b2a0405007ec6882d39316856e1`.
- Aucun fichier `WORKLOG.md` n'existait à la racine; aucun document Drive clairement propre à ce projet n'a été identifié par les recherches ciblées disponibles.

### État V1 — lecture seule, aucune modification effectuée
- V1 PR #518 est ouverte, non fusionnée; métadonnées retournées : base `3c1a0ce48d58cb76729000167eb606177fe43c68`, head `afac1d953b7f78fb50c16377e6db722b2c778301`, `draft=false`, `mergeable=false`.
- Le diff de la PR contient notamment une politique serveur, des tests synthétiques et des documents de handoff/roadmap.
- Le point de statut combiné du commit exact retourné une liste vide; CI exacte = non vérifiée dans cette passe. Les résultats CI rapportés sur des têtes précédentes ne sont pas transférés à la tête actuelle.
- V1 PR #335 est fermée sans fusion; #513/#514 sont remplacées. V1 issue #512 reste ouverte.
- Aucun endpoint/UI, schéma/migration, stockage d'événements, adaptation du site, dépense fournisseur, facturation ou lancement client n'est démontré. Aucun statut LIVE revendiqué.

### Modifications de documentation effectuées ici
- README, ROADMAP, ARCHITECTURE et INTEGRATION_CONTRACT réconciliés avec les métadonnées les plus récentes de PR #518.
- Création de ce journal pour conserver les vérifications et les limites de preuve.
- Aucun fichier ni branche de `takatakca/takatak-v1` n'a été modifié.

### Prochaines étapes documentaires
1. Recontrôler PR #518 et son exact-head CI avant de mettre à jour le statut.
2. Garder P1 comme conception uniquement jusqu'à preuve d'implémentation V1, tests multi-tenant/RLS, sauvegarde protégée et approbation de migration.
3. Maintenir l'architecture et la coordination ici; toute évolution exécutable appartient à V1 et doit respecter les autorisations explicites de Matt.

— Taktak

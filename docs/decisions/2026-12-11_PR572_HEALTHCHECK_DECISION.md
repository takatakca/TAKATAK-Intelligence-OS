# Décision à prendre : PR takatak-v1 #572, contrôle de santé du conteneur « liveness » seulement

Préparé le **2026-12-11 à 23:03 UTC par Taktak** (Claude, session cloud). Note d'analyse en lecture seule : la branche de #572 appartient à un autre agent (ChatGPT/Taktak) et n'a pas été modifiée. Aucune fusion, aucun déploiement.

## 1. Décision demandée

Faut-il fusionner #572 ? La PR change le contrôle de santé Docker du conteneur takatak.ca :
- **aujourd'hui**, il exige que la base de données et Supabase répondent ;
- **avec #572**, il vérifie seulement que le processus web répond, via une nouvelle route `/api/health/live`.

La sonde stricte `/api/health/ready` ne change pas. GUARDIAN et les moniteurs externes continuent de l'utiliser.

## 2. Recommandation

**Fusionner #572, après #553, dans une période calme, avec le plan de vérification et de retour arrière du §7.**

C'est le seul changement proposé qui s'attaque au mécanisme le plus probable des pannes complètes des 10 et 11 décembre. Il est petit, testé, et la CI est verte sur sa tête exacte. Il ne retire aucune surveillance : il ne fait que séparer « le processus vit » de « les dépendances répondent ».

Selon `docs/INSTRUCTIONS-MATT.md` §1, Taktak peut fusionner une PR verte et redéployer un correctif sans demander. Cette session a reçu l'ordre de ne rien fusionner ni déployer : la fusion revient à la prochaine session autorisée ou au coordinateur.

## 3. Pourquoi (mécanisme et preuves)

**Le mécanisme** : comment une lenteur de la base devient une panne complète.
1. Le `Dockerfile` lance `node scripts/container-healthcheck.cjs` toutes les 30 s (délai 8 s, 3 essais, 90 s de démarrage).
2. Sur `main`, ce script appelle `/api/health/ready`. Il échoue dès que `database` ou `supabase` n'est pas `ok`, et cette sonde abandonne le ping de la base après 2,5 s.
3. Après trois échecs de suite (environ 90 s), Docker marque le conteneur `unhealthy`.
4. Le fournisseur Docker de Traefik **retire de sa configuration tout conteneur dont l'état n'est pas `healthy`**. Son journal le dit en clair : « Filtering unhealthy or starting container » ; voir aussi traefik/traefik#7732.
5. Toutes les routes répondent alors 503 ou 404, y compris les pages qui n'ont pas besoin de la base.

**Ce qui l'appuie** :
- 503 simultanés sur `/` et `/login`, et pas seulement sur la sonde (#567, note d'incident) ;
- Coolify affichait `running:unhealthy` à 23:33 HNE, d'après le coordinateur, cité dans #567 ;
- côté Supabase, la base et Auth n'ont eu ni erreur, ni redémarrage, ni saturation pendant la nuit. Les ralentissements venaient donc du côté de l'hôte, et le contrôle de santé les a transformés en panne totale. Voir `docs/incidents/2026-12-11_supabase-side-evidence.md`.

**Ce qui n'est PAS prouvé** : le journal de santé du conteneur (`docker inspect … .State.Health`) n'a été lu par aucun agent ; c'est un accès propriétaire.

## 4. Ce que change #572 (tête `a9174633`)

| Fichier | Changement |
| --- | --- |
| `src/app/api/health/live/route.ts` (nouveau) | `GET` renvoie 200 `{"alive":true}` avec `Cache-Control: no-store`. Aucune dépendance n'est initialisée ni interrogée. |
| `scripts/container-healthcheck.cjs` | Appelle `/api/health/live`, exige HTTP 200 et `alive === true`, abandonne après 5 s. |
| `Dockerfile` | Commentaire seulement ; même `HEALTHCHECK` (30 s, 8 s, 3 essais, 90 s de démarrage). |
| `scripts/verify-runtime-readiness.ts` | Garde les 9 combinaisons de la sonde stricte. Ajoute 4 cas où il lance le vrai script contre un serveur HTTP, dont une panne simulée des dépendances. |
| `docs/COOLIFY_DIRECT_PRODUCTION.md` | Décrit les deux contrôles distincts. |
| `WORKLOG.md` | Une ligne. |

Les deux exécutions de la tête exacte sont vertes : **CI 48876756517** et **image Coolify 48876756534**. La PR est fusionnable (`clean`) sur main `d8df45db`.

## 5. Mes vérifications indépendantes (2026-12-11, local, lecture seule ; rejouables avec `tools/pr572_healthcheck/run.sh`)

**Le proxy ne bloque pas la nouvelle route.**
- `src/proxy.ts` laisse passer `/api/health/*` sans aucun traitement d'identité.
- `src/lib/security/https-redirect.ts` exempte `/api/health/*`. Il ne redirige que si `x-forwarded-proto: http` arrive sur un hôte public.
- La sonde interne (`http://127.0.0.1:3000/api/health/live`, sans cet en-tête) ne peut donc pas être redirigée.

**Le script se comporte comme prévu.** Je l'ai lancé (tête `a9174633`, Node 22) contre un faux serveur, sept cas :

| Réponse simulée de `/api/health/live` | Code de sortie | Attendu |
| --- | --- | --- |
| 200 `{"alive":true}` | 0 | 0 ✓ |
| 200 `{"alive":true}` avec base et Supabase `unavailable` | 0 | 0 ✓ (le point clé) |
| 200 `{"alive":false}` | 1 | 1 ✓ |
| 503 | 1 | 1 ✓ |
| 200 en HTML (non JSON) | 1 | 1 ✓ |
| Réponse après 7 s | 1, abandon à 5,03 s, sous le délai Docker de 8 s | 1 ✓ |
| Serveur arrêté | 1 | 1 ✓ |

**Recoupement avec #553** : le seul fichier commun est `WORKLOG.md`. Après la première fusion, l'autre PR aura au plus un conflit de journal, trivial à régler.

## 6. Options comparées

| Option | Corrige la panne quand la base ralentit | Garde un conteneur hors routage si la base tombe | Changement | Risque principal |
| --- | --- | --- | --- | --- |
| **A. Fusionner #572 (liveness seulement)** | Oui | Non : les pages qui ont besoin de la base affichent leur propre erreur, les autres restent servies | Petit, testé, CI verte | Docker dit « healthy » même si la base tombe ; il faut donc surveiller `/api/health/ready` (déjà le cas avec GUARDIAN) |
| B. Garder la sonde stricte mais l'assouplir (`--retries=10` ≈ 5 min, ou ping de la base à plus de 2,5 s) | En partie : absorbe les pics courts, pas une lenteur de plus de 5 min | Oui | Dockerfile seulement, non préparé | La panne totale revient si la lenteur dure ; le test de contrat actuel resterait valable |
| C. Ne rien changer | Non | Oui | Aucun | Les pannes complètes du 10 et 11 décembre peuvent se reproduire |

## 7. Procédure pour la session qui fusionnera (INSTRUCTIONS-MATT §1)

**Ordre** : d'abord **#553**, le correctif du flux de déploiement. Sa propre fusion le met à l'épreuve sur un changement sans code applicatif. Vérifier que le flux « TAKATAK Coolify production deploy » du commit de fusion est vert, sans faux rouge. Ensuite **#572**.

**Juste avant la fusion de #572** (règle github_taktak) :
- revérifier `mergeable_state=clean` et la CI exacte verte ;
- régler le conflit de `WORKLOG.md`, sans force-push, si #553 vient d'être fusionnée.

**Côté Coolify** (propriétaire ou coordinateur) : vérifier si le contrôle de santé propre à Coolify est activé pour l'application takatak.ca. S'il l'est, il prend le pas sur celui du `Dockerfile` : son chemin doit alors devenir `/api/health/live`, sinon #572 n'aura aucun effet.

**Après le déploiement natif** :
1. `X-TAKATAK-Release` (sur `/api/health/ready`) = SHA du commit de fusion.
2. `https://takatak.ca/api/health/live` répond 200 `{"alive":true}`.
3. `https://takatak.ca/api/health/ready` répond 200 avec `database` et `supabase` à `ok`.
4. GUARDIAN 11/11.
5. Coolify affiche le conteneur `healthy` (propriétaire ou coordinateur).
6. 30 minutes sans 503 ni délai dépassé. Aucune panne ne doit être provoquée en production pour tester.

**Retour arrière** : `git revert -m 1 <sha de la fusion>` en PR, puis le déploiement natif. Autre voie : redéployer dans Coolify l'image précédente (`d8df45db` ou la fusion de #553). La sonde stricte n'ayant pas changé, rien d'autre n'est à défaire.

## 8. Ce qui reste au propriétaire, quoi qu'on décide

Lire l'historique de santé du conteneur et les lignes Traefik « no available server » de la nuit. Les commandes sont dans #567, « Read-only log checklist for the owner ». C'est la seule preuve qui confirmera le mécanisme du §3.

Sources : takatak-v1 #572 (diff, commentaires, exécutions 48876756517 et 48876756534), #567, `src/proxy.ts` et `src/lib/security/https-redirect.ts` à la tête `a9174633`, traefik/traefik#7732, et le fil communautaire Traefik « Error output in dashboard? » (message « Filtering unhealthy or starting container »).

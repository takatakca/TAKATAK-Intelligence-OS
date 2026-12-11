# Paquet pour le conseiller juridique — pilote P2 « expériences avec consentement » (Loi 25)

Préparé le **2026-12-11 à 23:05 UTC par Taktak** (Claude, session cloud).

**Ce document n'est pas un avis juridique.** Il rassemble les faits vérifiés et les questions pour un conseiller qualifié en droit québécois de la protection des renseignements personnels. **Il n'a été envoyé à personne.** Le choix du conseiller et l'envoi reviennent à Matt, un envoi à la fois et avec son oui pour cet envoi (`docs/INSTRUCTIONS-MATT.md` §13).

## 0. Statut à connaître avant de lire

- **La décision P2 enregistrée le 2026-12-06 (commit `c21b8869`) n'est PAS confirmée par Matt.** Elle porte sur l'option A, le pilote sur takatak.ca et les durées de conservation. Tout ce qui suit décrit une **proposition**.
- **Rien n'est construit pour P2.**
  - Aucun visiteur n'est inscrit et aucune invite de consentement n'existe.
  - Le schéma de base P1a, qui accueillerait les données, est fusionné dans le code (#533), mais **pas appliqué** en production (voir `GO_LIVE_RUNBOOK.md` §4c).
  - Le gestionnaire d'expériences (P1b) et le cycle de vie (P2a) sont en brouillon (#554). Ils restent derrière un drapeau désactivé.
- La revue par un conseiller est prévue **avant toute inscription d'un visiteur** (`P2_PILOT_PROPOSAL.md` §7).

## 1. Le projet en une page

| Élément | Proposition |
| --- | --- |
| But | Tester, sur le site de TAKATAK, une autre formulation de l'appel à l'action principal et mesurer si elle aide les visiteurs à nous joindre |
| Mécanisme | Option A : une invite de TAKATAK, en français et en anglais, propre aux expériences ; rien ne se passe avant « Accepter » |
| Site pilote | takatak.ca, site de TAKATAK lui-même ; aucun site client |
| Portée | 10 % des visiteurs **qui ont consenti** ; les autres voient la version normale. Aucune inscription si le navigateur envoie Global Privacy Control ou Do Not Track ; on ne leur redemande pas dans la session |
| Variantes | Le texte actuel et une variante de texte ; aucune modification de mise en page |
| Objectif mesuré | `lead_submit`, c'est-à-dire l'envoi du formulaire de demande existant |
| Durée | 4 semaines, avec arrêt immédiat en cas d'anomalie ou de plainte |
| Résultat | Des comptes par variante avec une marge d'incertitude. Aucun « gagnant » proclamé sans un échantillon minimal fixé d'avance |

Sources : `P2_PILOT_PROPOSAL.md` §1–§3 et `CONSENT_OPTIONS.md` (options A à D comparées).

## 2. Données traitées

Les tables proviennent de la migration `20261206190000_growth_experiments_p1` de takatak-v1. Les règles de consentement viennent de la politique P0, `src/lib/intelligence/experiments/policy.ts`, qui est en ligne.

| Donnée | Où | Contenu | Identifiant direct ? |
| --- | --- | --- | --- |
| Identifiant de navigateur | Stockage du navigateur, propre au site | UUID aléatoire, émis par le serveur **après** le consentement ; 12 mois au plus | Non : ni nom, ni courriel, ni IP |
| Preuve de consentement | Base de données | Finalité `analytics_experimentation`, version du texte (ex. `exp-consent-v1`), heure, site, locataire. La table ou les colonnes dédiées restent à construire ; l'assignation porte déjà `consentVersion` et `consentedAt`, obligatoires | Non |
| Assignation | Table `growth_experiment_assignments` | `assignmentKeyHash` (HMAC à 64 caractères du sujet, jamais l'UUID en clair), variante, révision, `assignedAt`, `expiresAt` | Non (pseudonyme) |
| Événements | Table `growth_experiment_events` | `exposure` (une seule par assignation) ou `conversion` (avec `goalKey`), une clé d'idempotence, et `metadata` (objet JSON de 2 Ko au plus, contenu encore à fixer), `occurredAt` | Non, si `metadata` ne contient aucun renseignement personnel |
| Résultats agrégés | Fiche de l'expérience | Comptes par variante, sans identifiant | Non |

**La politique P0 refuse** comme sujet un courriel, une adresse IP, un téléphone, l'identifiant de compte ou le hachage quotidien des statistiques du site (`policy.ts`, l. 246–247). Elle refuse aussi tout consentement refusé, retiré ou expiré.

**À distinguer :** les statistiques actuelles du site (`takatak-analytics.js`) n'utilisent ni témoin ni stockage. Elles comptent les visites par un hachage quotidien tiré de l'IP et du navigateur. Ce n'est pas l'objet de cette revue, mais le conseiller peut vouloir le regarder en même temps.

## 3. Circuit et hébergement (faits du 2026-12-11)

1. Le navigateur affiche l'invite sur takatak.ca. Après « Accepter », le serveur V1 émet l'UUID et enregistre la preuve.
2. L'application V1 tourne sur un serveur géré par Coolify (adresse publique 31.220.96.134). **Le pays et le fournisseur de ce serveur sont à confirmer par Matt.**
3. La base de données de production est le projet Supabase « TAKATAK User Official Dashboard V1 ». Selon la liste des projets Supabase lue le 2026-12-11, sa **région est `eu-west-1` (Irlande)**. Les données P2 y seraient conservées tant que la base n'aura pas changé.
4. Matt a décidé le 2026-11-21 de sortir complètement de Supabase au profit d'un PostgreSQL auto-hébergé sur Coolify. Aucune date n'est fixée pour la base de TAKATAK.

## 4. Texte de consentement proposé, v1 (tel quel, `P2_PILOT_PROPOSAL.md` §4)

**FR**
> **Aidez-nous à améliorer ce site**
> Avec votre accord, nous vous montrons parfois une version différente d'un texte du site et nous mesurons, sans votre nom ni votre courriel, si elle aide les visiteurs à nous joindre. Un identifiant aléatoire est conservé dans votre navigateur pour ce site seulement. Vous pouvez retirer votre accord en tout temps (lien « Expériences » en bas de page).
> [Accepter] [Refuser] — [En savoir plus]

**EN**
> **Help us improve this site**
> With your permission, we sometimes show you a different version of some text on this site and measure, without your name or email, whether it helps visitors reach us. A random identifier is kept in your browser for this site only. You can withdraw at any time ("Experiments" link in the footer).
> [Accept] [Decline] — [Learn more]

Le texte est versionné. Toute modification crée une nouvelle version et l'on redemande le consentement. L'invite ne bloque pas l'accès au site.

## 5. Conservation et retrait proposés (`P2_PILOT_PROPOSAL.md` §5)

| Donnée | Proposition |
| --- | --- |
| Preuve de consentement | Conservée tant que l'assignation existe, puis supprimée avec elle |
| Assignation et événements | Supprimés 90 jours après la fin de l'expérience, jamais plus de 180 jours après l'assignation |
| Identifiant de navigateur | 12 mois au plus, puis on redemande ; effacé au retrait |
| Retrait | Arrêt immédiat des nouveaux événements ; suppression de l'assignation et des événements du sujet sous 7 jours |
| Résultats agrégés | Gardés avec la fiche de l'expérience, sans identifiant |

## 6. État de la politique de confidentialité en ligne (lue le 2026-12-11 sur https://takatak.ca/privacy)

- **Portée** : le titre et le §1 visent le « TAKATAK User Official Dashboard ». La page ne parle ni du site public, ni des statistiques, ni des expériences. Date d'entrée en vigueur : 28 juillet 2026.
- **§5 Consentement** : une formule générale (« By registering and using the dashboard, you consent… »), sans consentement distinct par finalité.
- **§8 Témoins** : seulement les témoins d'authentification du tableau de bord.
- **§10 Conservation** : générale, sans durée.
- **§11 Hors Québec** : formule générale (« Some service providers may process or store information outside Québec or Canada »). L'Irlande n'est pas nommée.
- **§15** : la personne responsable de la protection des renseignements personnels est nommée, avec la mention de l'article 3.1. La seule coordonnée est support@takatak.ca. La phrase renvoie à une adresse « ci-dessous », qui n'apparaît pas.
- **Langue** : la lecture du 2026-12-11, sans préférence de langue, a servi le texte en anglais. La version française est à vérifier.

## 7. Questions pour le conseiller

1. **Article 8.1** (technologie permettant d'identifier, de localiser ou d'effectuer un profilage) : le pilote combine un identifiant aléatoire dans le navigateur, une assignation stable et la mesure d'une conversion. Fait-il entrer en jeu l'article 8.1 ? Si oui, l'invite et la section « Expériences » suffisent-elles à informer « au préalable » et à offrir les moyens d'activer ces fonctions ?
2. **Qualification** : l'UUID aléatoire et son HMAC sont-ils des renseignements personnels au sens de l'article 2 (identification directe ou indirecte) ? Les données agrégées sans identifiant le sont-elles ?
3. **Consentement** (article 14 et Lignes directrices 2023-1 de la CAI, version finale du 31 octobre 2023) : le texte v1 est-il manifeste, libre, éclairé et donné à une fin précise ? Faut-il donner la même place à « Refuser » qu'à « Accepter » ? Une invite qui ne bloque pas l'accès convient-elle ? Faut-il redemander après 12 mois ?
4. **Paramètres par défaut** (article 9.1) : l'approche « rien avant l'acceptation, aucune inscription sous GPC ou DNT » suffit-elle ? L'exception visant les témoins de connexion change-t-elle quelque chose ici ?
5. **EFVP** :
   - en faut-il une selon l'article 3.3 (projet de système d'information impliquant des renseignements personnels) ?
   - en faut-il une selon l'article 17, pour un hébergement en Irlande (`eu-west-1`) ? Si oui, quelle entente écrite avec le fournisseur ?
   - le passage prévu à une base auto-hébergée change-t-il l'analyse, selon le pays du serveur ?
6. **Conservation et anonymisation** : les durées du §5 sont-elles raisonnables pour la finalité ? Garder des comptes agrégés sans identifiant pose-t-il une exigence au regard du règlement sur l'anonymisation ?
7. **Politique de confidentialité** (articles 8 et 8.2) :
   - quel contenu minimal pour la nouvelle section « Expériences » ?
   - faut-il revoir la portée (tableau de bord seulement), la clause générale du §5 et le §11 (préciser l'Irlande) avant le pilote ?
   - quelles exigences pour la version française ?
8. **Personne responsable** (article 3.1) : les coordonnées publiées (courriel seulement, sans l'adresse annoncée) suffisent-elles ?
9. **Mineurs** : le site s'adresse à des entreprises, mais un mineur de moins de 14 ans peut le visiter. Faut-il une mesure particulière (article 4.1), alors que l'invite ne peut pas vérifier l'âge ?
10. **Contenu de `metadata`** : faut-il une liste fermée de champs (par exemple la langue de la page, sans URL complète ni référent) pour exclure tout renseignement personnel ?
11. **Plus tard, sur des sites clients** (hors du pilote) : quels rôles pour TAKATAK (prestataire ou entreprise responsable) et quels documents contractuels ? À trancher avant d'étendre le pilote.

## 8. Pièces à joindre (liens publics, aucun secret)

- `docs/P2_PILOT_PROPOSAL.md` et `docs/CONSENT_OPTIONS.md` (ce dépôt)
- takatak-v1 `prisma/migrations/20261206190000_growth_experiments_p1/migration.sql` (schéma des expériences)
- takatak-v1 `src/lib/intelligence/experiments/policy.ts` (règles de consentement P0)
- La politique de confidentialité en ligne : https://takatak.ca/privacy

## 9. Ce qui revient à Matt

1. **Confirmer ou modifier** la décision P2 du 2026-12-06 : mécanisme, site pilote et durées. Elle n'est pas confirmée aujourd'hui.
2. **Confirmer** le pays et le fournisseur du serveur Coolify (§3).
3. **Choisir le conseiller** et lui **envoyer** ce paquet lui-même, avec son oui pour cet envoi.
4. **Faire consigner les réponses** dans GitHub et Google Drive, avant toute construction de l'invite ou toute inscription.

Un brouillon de message d'accompagnement suit. **Il n'a pas été envoyé** ; c'est à Matt de le relire, de le modifier et de l'envoyer s'il le souhaite.

> Objet : Revue Loi 25 — pilote de tests de contenu avec consentement sur takatak.ca
>
> Bonjour,
>
> Nous aimerions votre avis avant de lancer, sur notre propre site takatak.ca, un petit pilote de tests de contenu. Il s'adresse seulement aux visiteurs qui y consentent, au moyen d'un identifiant aléatoire, sans nom ni courriel. Le dossier ci-joint décrit les données, l'hébergement (dont une base en Irlande), le texte de consentement proposé et les durées de conservation, et pose onze questions précises (section 7). Rien n'est encore en ligne. Pourriez-vous nous indiquer vos honoraires et votre délai pour cette revue ?
>
> Merci,
> Groupe TAKATAK

## Références (pour le conseiller)

- Loi sur la protection des renseignements personnels dans le secteur privé (RLRQ, c. P-39.1), notamment les articles 2, 3.1, 3.3, 4.1, 8, 8.1, 8.2, 9.1, 14 et 17 : https://www.legisquebec.gouv.qc.ca/fr/document/lc/P-39.1
- CAI, Lignes directrices 2023-1 — Consentement : critères de validité (version finale du 31 octobre 2023)
- CAI, Guide d'accompagnement — Réaliser une évaluation des facteurs relatifs à la vie privée (version 3.0, 22 septembre 2023)

— Taktak

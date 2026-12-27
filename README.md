# Suivi des révisions — guide de mise en service

Application mobile, mono-page, sans dépendance externe, connectée à une base PostgreSQL Supabase.

**Chaque personne a son propre suivi.** Il n'y a plus de code de groupe : chacun choisit un **code personnel** qui déverrouille l'appli et identifie sa propre ligne dans la base. Deux personnes qui choisissent des codes différents ont deux progressions totalement indépendantes. Si vous saisissez le même code personnel sur un autre téléphone, vous retrouvez votre progression.

Thème **Nouvel an 2027** (bleu nuit, or, bleu et violet), avec feux d'artifice animés en CSS (tirs périodiques en fond + éclat à chaque case cochée). Les animations utilisent uniquement `transform` et `opacity` et sont désactivées automatiquement si le téléphone demande « Réduire les animations » (`prefers-reduced-motion`).

## Fichiers livrés

| Fichier | Rôle |
|---|---|
| `index.html` | L'application complète, à héberger sur une adresse HTTPS |
| `supabase.sql` | La base de données à exécuter **une seule fois** dans Supabase |
| `README.md` | Ce guide |

---

## Étape 1 — Créer le projet Supabase (gratuit)
1. **https://supabase.com** → **Start your project**, créez un compte et validez l'email.
2. **New project** : nom `suivi-revisions`, mot de passe de base à conserver, région `Paris (eu-west-3)`.
3. **Create new project** → attendez 1 à 2 minutes.

*Plan gratuit : Supabase met en pause un projet inactif depuis 7 jours. Si l'appli passe en « Hors ligne », rouvrez le tableau de bord et cliquez sur **Resume project**.*

## Étape 2 — Créer la base de données
1. Menu de gauche → **SQL Editor** → **New query**.
2. Copiez tout `supabase.sql`, collez-le, **Run** → `Success. No rows returned` (normal).
3. Vérification : **Table Editor** → la table `revision_state` existe.

La table est protégée par Row Level Security : aucun accès direct. Seules les fonctions `get_revision_state` et `save_revision_state` sont appelables avec la clé publique, chacune pour une clé de ligne précise.

## Étape 3 — URL et clé publique
**Project Settings** → **API** : **Project URL** et clé **anon / publishable** (`sb_publishable_…` ou `eyJ…`). Elles sont déjà intégrées dans `EMBEDDED_CONFIG` en haut du `<script>` de `index.html` : vous n'avez rien à saisir à ce sujet sur le téléphone.

Ne communiquez jamais la clé `service_role` / secrète.

## Étape 4 — Héberger en HTTPS
Un fichier `.html` ouvert depuis une pièce jointe ou « Fichiers » n'a pas de stockage fiable sur mobile. Déposez `index.html` sur une adresse HTTPS (déjà fait sur **https://revisions-jet.vercel.app/** ; dépôt GitHub : **https://github.com/Larryx0/revisions**).

## Étape 5 — Première utilisation sur le téléphone
1. Ouvrez l'adresse HTTPS dans Safari (iPhone) ou Chrome (Android).
2. Un seul champ : **Choisissez votre code personnel** (≥ 4 caractères), puis **Commencer**.
3. La ligne verte « Synchronisé » confirme que votre suivi personnel est prêt (`0 / 114`).

**Ce code est personnel et privé** : ne le donnez à personne. Il ne circule jamais en clair vers Supabase : seule une empreinte SHA-256 sert de clé de ligne (`p-…`). Une autre personne choisit simplement un autre code et démarre à `0 / 114` de son côté.

**Faut-il le ressaisir à chaque ouverture ? Non.** Le code et l'empreinte sont gardés sur le téléphone (IndexedDB). Aux ouvertures suivantes :
- rechargement de la page → accès direct ;
- fermeture puis réouverture du navigateur → **votre code personnel** est redemandé pour déverrouiller ;
- « Changer de code personnel » permet d'effacer les données locales et d'utiliser un autre code.

## Étape 6 — Installer sur l'écran d'accueil
- **iPhone** : Safari → **Partager** → « Sur l'écran d'accueil » → **Ajouter**.
- **Android** : Chrome → menu **⋮** → « Ajouter à l'écran d'accueil » / « Installer l'application ».

## Fonctionnement au quotidien
- Chaque case ou date modifiée est enregistrée immédiatement sur le téléphone (IndexedDB), puis poussée vers votre ligne Supabase après un court délai.
- **Hors connexion** : l'appli reste utilisable et resynchronise dès le retour du réseau.
- « Synchroniser maintenant » force une mise à jour ; « Exporter (JSON) » / « Importer (JSON) » servent de sauvegarde ; « Tout réinitialiser » vide **uniquement votre** progression.
- Le numéro de version en bas de l'écran permet de vérifier les mises à jour (remplacer `index.html` sur l'hébergement suffit à déployer pour tout le monde, sans toucher aux données).

## Sécurité
- La clé publique ne permet pas de lire la base en vrac (RLS + fonctions uniquement).
- Le code personnel n'est jamais transmis en clair : la base ne connaît que `p-<empreinte SHA-256>`.
- Perdez-vous votre code personnel ? Il n'est pas récupérable : utilisez « Changer de code personnel » pour en choisir un nouveau (la progression commence alors à zéro, sauf si vous aviez exporté un JSON).

# Suivi des révisions — guide de mise en service détaillé

Application mobile, mono-page, sans dépendance externe, connectée à une base PostgreSQL Supabase.
Les cochages et les dates objectif sont partagés en temps réel entre toutes les personnes qui utilisent le même **code de groupe**, et restent enregistrés sur chaque téléphone même hors connexion.

Thème **Nouvel an 2027** (bleu nuit, or, bleu électrique et violet), avec feux d'artifice animés en CSS (un tir de fond périodique et un éclat à chaque case cochée). Les animations utilisent uniquement `transform` et `opacity` et sont automatiquement désactivées si le téléphone demande « Réduire les animations » (`prefers-reduced-motion`).

## Fichiers livrés

| Fichier | Rôle |
|---|---|
| `index.html` | L'application complète, à héberger sur une adresse HTTPS |
| `supabase.sql` | La base de données à exécuter **une seule fois** dans Supabase |
| `README.md` | Ce guide |

---

## Étape 1 — Créer le projet Supabase

1. Allez sur **https://supabase.com** et cliquez sur **Start your project**.
2. Inscrivez-vous (email + mot de passe, ou connexion GitHub), puis validez l'email reçu.
3. Cliquez sur **New project**.
4. Renseignez :
   - **Name** : par exemple `suivi-revisions`
   - **Database password** : choisissez un mot de passe long et conservez-le (il n'est utile que pour accéder directement à la base plus tard, l'appli ne s'en sert pas)
   - **Region** : choisissez la plus proche (par ex. `Paris (eu-west-3)` pour réduire la latence)
5. Cliquez sur **Create new project** et attendez 1 à 2 minutes que le projet soit prêt (« Project is ready »).

> Le plan **Free** suffit largement : quelques dizaines de kilo-octets de données et quelques requêtes par minute.
> À noter : sur le plan gratuit, Supabase **met en pause** un projet inactif depuis 7 jours. Si l'appli affiche « Hors ligne » un matin, il suffit de rouvrir le tableau de bord Supabase et de cliquer sur **Resume project**.

---

## Étape 2 — Créer la base de données

1. Dans le menu de gauche du projet, cliquez sur **SQL Editor** (icône `>_`).
2. Cliquez sur **New query**.
3. Ouvrez `supabase.sql` sur votre ordinateur, sélectionnez tout le texte (`Ctrl+A`), copiez-le (`Ctrl+C`) et collez-le dans l'éditeur Supabase.
4. Cliquez sur **Run** (ou `Ctrl+Enter`).
5. Vous devez voir `Success. No rows returned` : c'est normal, le script crée la table `revision_state` et les deux fonctions `get_revision_state` et `save_revision_state`.

**Pour vérifier** : dans le menu de gauche, **Table Editor** → la table `revision_state` doit apparaître (vide au début, c'est normal ; la première ligne est créée automatiquement à la première connexion de l'appli).

Ce script met aussi en place la sécurité :
- la table est protégée par « Row Level Security » et **aucun accès direct** n'est autorisé ;
- seules les deux fonctions ci-dessus peuvent être appelées avec la clé publique, et uniquement pour le **code de groupe** fourni ;
- `save_revision_state` vérifie un numéro de révision pour éviter qu'un téléphone écrase les changements de l'autre sans les récupérer.

---

## Étape 3 — Récupérer l'URL et la clé publique

1. Dans le menu de gauche, cliquez sur **Project Settings** (roue crantée en bas), puis **API**.
2. Notez deux valeurs :
   - **Project URL** : `https://xxxxxxxxxxxx.supabase.co`
   - **Clé publique** : selon la version de Supabase, elle s'appelle **anon / public key** (commence par `eyJ…`) ou **publishable key** (commence par `sb_publishable_…`). L'une ou l'autre convient.
3. Ne communiquez **jamais** la `service_role key` / `secret key` : elle n'est pas utilisée par l'appli et donne un accès complet à la base.

---

## Étape 4 — Héberger l'application sur une adresse HTTPS

C'est indispensable : un fichier `.html` ouvert depuis une pièce jointe ou « Fichiers » n'a pas d'adresse web stable, et les navigateurs mobiles (surtout Safari sur iPhone) n'y conservent pas le stockage local. Avec une adresse HTTPS, le stockage local et l'installation sur l'écran d'accueil fonctionnent correctement.

**Méthode la plus rapide : Netlify Drop**
1. Allez sur **https://app.netlify.com/drop** (pas besoin de compte pour commencer).
2. Glissez-déposez le fichier `index.html` dans la zone prévue.
3. Netlify crée immédiatement une adresse du type `https://nom-au-hasard.netlify.app/`.
4. Ouvrez cette adresse sur votre téléphone pour vérifier que l'écran « Connexion à la base de données » s'affiche.
5. *(Optionnel)* Dans **Site configuration → Change site name**, donnez-lui un nom plus simple, par ex. `mon-suivi-revisions`. L'adresse devient `https://mon-suivi-revisions.netlify.app/`.

**Autres hébergements gratuits possibles** : GitHub Pages, Cloudflare Pages, Infomaniak, OVH… L'important est d'obtenir une adresse en `https://`.

> Si vous souhaitez que l'adresse ne soit connue que de vous et de votre ami, gardez le nom généré au hasard par Netlify et ne le publiez pas.

---

## Étape 5 — Intégrer l'URL et la clé (déjà fait dans la version livrée)

L'URL et la clé publique de votre projet sont déjà intégrées dans `EMBEDDED_CONFIG`, tout en haut du bloc `<script>` de `index.html`. Vous n'avez rien à modifier ici : l'écran de connexion ne demande **plus que deux choses** :
- le **code de groupe** (commun à vous et à votre ami),
- un **code perso** (propre à chaque téléphone, au moins 4 caractères), qui verrouille l'accès à l'appli sur cet appareil.

Si vous laissez `EMBEDDED_CONFIG` vide, l'écran demande aussi l'URL et la clé : tout fonctionne également, mais il faut les renseigner une fois sur chaque nouvel appareil.

---

## Étape 6 — Première connexion sur votre téléphone

1. Ouvrez l'adresse HTTPS de l'appli sur votre téléphone (dans Safari sur iPhone ou Chrome sur Android, pas dans l'aperçu d'un message).
2. Renseignez :
   - **Code de groupe** : choisissez un code long et difficile à deviner, par exemple `revisions-2026-cotonou-7k4m2p`. **Ce code protège l'accès aux données partagées** : toute personne qui le connaît peut lire et modifier le suivi. Évitez « test », « 1234 », votre prénom…
   - **Code perso** : un code différent sur chaque téléphone, par exemple un PIN de 4 à 6 chiffres. Il n'est **pas envoyé** à Supabase : seule une empreinte (SHA-256) est gardée sur le téléphone pour le déverrouillage.
3. Appuyez sur **Se connecter**.
4. Après une à deux secondes, la ligne verte **« Synchronisé »** doit apparaître : la ligne a été créée dans la base, et le compteur affiche `0 / 114 chapitres révisés`.

**Faut-il ressaisir quelque chose à chaque ouverture ? Non.** Le code de groupe, l'URL, la clé et l'empreinte du code perso sont enregistrés sur le téléphone (IndexedDB). Aux ouvertures suivantes :
- si le navigateur est resté ouvert (rechargement de page), l'appli s'ouvre directement sur le suivi ;
- si vous avez fermé et rouvert le navigateur, seul le **code perso** est demandé pour déverrouiller — jamais l'URL, la clé ni le code de groupe ;
- le bouton « Changer de groupe ou de téléphone » sur l'écran de verrouillage permet de tout effacer localement et de repartir à zéro.

---

## Étape 7 — Installer l'appli sur l'écran d'accueil

**iPhone (Safari)**
1. Ouvrez l'adresse dans Safari.
2. Touchez le bouton **Partager** (carré avec flèche vers le haut).
3. Descendez et choisissez **« Sur l'écran d'accueil »**, puis **Ajouter**.
4. L'icône apparaît sur l'écran d'accueil et s'ouvre en plein écran, sans barre d'adresse.

**Android (Chrome)**
1. Ouvrez l'adresse dans Chrome.
2. Touchez le menu **⋮** en haut à droite.
3. Choisissez **« Ajouter à l'écran d'accueil »** (ou « Installer l'application »), puis **Installer**.

Les réglages (URL, clé, code) et le suivi restent enregistrés sur le téléphone : vous n'avez pas à les ressaisir.

---

## Étape 8 — Partager avec votre ami

**Façon la plus simple**
1. Dans l'appli, touchez **« Copier le lien de configuration »**.
2. Si l'URL et la clé sont intégrées dans `index.html`, le lien ne contient que le **code de groupe** (`#cfg=…`) ; sinon il contient aussi l'URL et la clé.
3. Envoyez ce lien à votre ami par le moyen de votre choix.
4. Il l'ouvre dans Safari ou Chrome : le code de groupe est prérempli, il lui suffit de choisir **son propre code perso** puis de toucher « Se connecter ». Il retrouve immédiatement la même progression que la vôtre.
5. Qu'il fasse « Ajouter à l'écran d'accueil » comme à l'étape 7.

> Ce lien contient le code de groupe : traitez-le comme un lien privé, ne le diffusez pas publiquement.

**Façon manuelle (si le lien ne s'ouvre pas bien)**
Donnez-lui l'adresse HTTPS de l'appli et le code de groupe ; si l'URL et la clé ne sont pas intégrées, donnez-lui aussi la clé publique.

---

## Étape 9 — Vérifier que la synchronisation fonctionne

1. Sur votre téléphone, dépliez un cours et cochez une case. Le pourcentage change instantanément.
2. Après environ 1 seconde, la ligne passe à « Synchronisé ».
3. Sur le téléphone de votre ami, attendez jusqu'à 10 secondes (ou touchez « Synchroniser maintenant ») : la case apparaît cochée chez lui.
4. Faites l'essai inverse, puis essayez une date objectif : elle doit apparaître des deux côtés avec le nombre de jours restants.

Le bouton **« Synchroniser maintenant »** force une mise à jour immédiate dans les deux sens.

---

## Fonctionnement au quotidien

- **Hors connexion** : vous pouvez continuer à cocher et à modifier les dates ; tout est enregistré dans le téléphone (IndexedDB) et la ligne indique « Hors ligne — enregistré sur ce téléphone ». Dès que le réseau revient, les changements partent automatiquement.
- **Modifications simultanées** : chaque téléphone envoie uniquement ses changements depuis la dernière version connue ; ils sont appliqués par-dessus la version distante, donc une case cochée par l'un n'efface pas une date mise par l'autre.
- **Sauvegarde** : « Exporter (JSON) » télécharge vos données ; « Importer (JSON) » les restaure puis les synchronise. Utile comme copie de secours.
- **« Tout réinitialiser »** : demande une confirmation puis vide les cases et les dates **pour tous les appareils** du même code de groupe.

---

## Mettre à jour l'application plus tard

Remplacez simplement le fichier `index.html` sur votre hébergement (sur Netlify : **Deploys → Upload deploy file**, ou glissez le nouveau fichier sur Netlify Drop). Le numéro de version affiché en bas de l'écran permet de vérifier que tout le monde a bien la dernière version. Les données, elles, restent dans Supabase : rien à réimporter, personne n'a rien à réinstaller.

---

## Dépannage

| Symptôme | Cause probable | Solution |
|---|---|---|
| « Hors ligne — enregistré sur ce téléphone » en permanence | Pas d'Internet, ou projet Supabase en pause | Vérifier la connexion ; dans le tableau de bord Supabase, cliquer sur **Resume project** si besoin |
| Erreur au moment de « Se connecter » | URL ou clé incorrecte, ou script SQL non exécuté | Revérifier **Project Settings → API** ; réexécuter `supabase.sql` dans **SQL Editor** |
| L'ami ne voit pas vos modifications | Code de groupe différent, ou délai de 10 s | Comparer les codes ; toucher « Synchroniser maintenant » |
| Le lien s'ouvre dans un aperçu qui ne sauvegarde rien | Navigateur intégré à une messagerie | Ouvrir le lien avec « Ouvrir dans Safari / Chrome » |
| « Impossible de copier » | Navigateur qui bloque le presse-papiers | Copier l'adresse manuellement depuis la barre d'adresse |

---

## Sécurité

- La clé **anon / publishable** est publique par conception : elle ne permet pas de lire la base en vrac grâce aux restrictions mises en place dans `supabase.sql`.
- Le **code de groupe** est le vrai secret : choisissez-le long, ne le partagez qu'avec les personnes concernées et ne partagez le lien `#cfg=…` qu'avec elles.
- Si vous soupçonnez une fuite du code, changez-le dans l'appli (« Modifier la configuration ») avec un nouveau code : vous obtenez une nouvelle salle vierge, sans toucher aux anciennes données.

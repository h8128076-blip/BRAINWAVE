# Brainwave : synchronisation entre appareils, recherche et codes

## 1. Principe

Brainwave fonctionne **sans compte** : tout est enregistré dans le navigateur de l'appareil.
La synchronisation est **facultative**. Elle utilise une petite base **Supabase** (gratuite) que tu crées toi-même.
Chaque **code** (3 lettres + 4 chiffres, ex. `ABC1234`) est une « boîte » dans cette base.
Deux appareils qui utilisent le même code partagent le même contenu.

## 2. Ce qui est synchronisé

| Synchronisé | Non synchronisé |
|---|---|
| Notes, dossiers, flashcards, corbeille | Images, PDF, vidéos et audios ajoutés dans les notes |
| QRM (tes documents) | Onglet **Focus** (programme, calendrier, tâches, minuteur) |
| | Réglages (thème clair/sombre, mode stylet) |

## 3. Mise en place (une seule fois)

1. Crée un compte sur supabase.com, puis **New project** (choisis un mot de passe de base de données et une région proche, par exemple Europe).
2. Dans le projet : **SQL Editor → New query**. Colle tout le contenu de `supabase-setup.sql`, puis **Run**. Un message de succès s'affiche.
3. Récupère les deux informations de connexion dans **Project Settings → API** (ou « API Keys ») :
   - **Project URL** : `https://xxxxxxxx.supabase.co`
   - la **clé publique** : « anon public » ou « publishable ». N'utilise **jamais** la clé « service_role » ou « secret ».

## 4. Connecter le premier appareil

1. Dans Brainwave, onglet bibliothèque, touche l'icône **nuage** (« Synchronisation ») en haut.
2. Colle l'**adresse du projet** et la **clé publique**.
3. Invente ton **code** : 3 lettres + 4 chiffres, par exemple `QZK4827` (les lettres passent en majuscules toutes seules).
4. Touche **Se connecter et synchroniser**. Le statut passe à « Synchronisé · heure ».

## 5. Connecter un deuxième appareil

Méthode rapide : sur l'appareil déjà connecté, ouvre la fenêtre de synchronisation, touche **Copier le lien de configuration** et envoie-toi ce lien (message à toi-même, par exemple).
Ouvre-le sur l'autre appareil : l'adresse et la clé se remplissent. Il reste à taper **le même code**.

Méthode manuelle : colle l'adresse et la clé, puis tape le même code.

Le lien contient l'adresse et la clé publique, **pas ton code**. Ne le publie pas.

## 6. Quand la synchronisation se fait

- Automatiquement environ **8 secondes après une modification**.
- Au **lancement** de l'appli, quand tu **reviens sur l'onglet** et quand la **connexion revient**.
- Jamais pendant que tu écris dans une note ou une flashcard : elle attend et réessaie.
- À la demande avec **Synchroniser maintenant**. Le bouton « Synchro automatique » l'active ou la coupe.

## 7. Si tu modifies sur deux appareils

La fusion se fait **élément par élément** (une note, un dossier, une flashcard) :
- les éléments créés sur chaque appareil sont **tous gardés** ;
- si le **même** élément est modifié des deux côtés, la **version la plus récente gagne en entier** (pas de fusion ligne par ligne). Évite donc d'écrire dans la même note sur deux appareils hors ligne ;
- une suppression passe par la corbeille (conservée 30 jours) et se répercute sur les autres appareils ;
- le QRM est remplacé par la version distante seulement si le tien est vide ou n'a pas changé depuis la dernière synchro.

## 8. Le code (3 lettres + 4 chiffres)

- Format imposé : `ABC1234` (3 lettres A-Z, puis 4 chiffres). Il y a environ **175 millions** de combinaisons.
- Le code est à la fois ton **identifiant** et ton **mot de passe** : qui connaît l'adresse du projet, la clé et le code peut lire et modifier tes données.
- Choisis un code **non évident** (pas `ABC1234`, pas une date de naissance), et ne le partage pas.
- **Un code par personne** : deux personnes avec le même code se mélangeraient et s'écraseraient.
- Pour le retrouver : fenêtre de synchronisation d'un appareil déjà connecté (« Code … · dernière synchro »).
- Le serveur limite à **120 appels par minute et par adresse IP**, ce qui rend les essais au hasard très lents.
- Les données ne sont **pas chiffrées** : le propriétaire du projet Supabase (toi) peut les voir. Ne mets pas d'informations confidentielles de patients.
- **Se déconnecter** (bouton rouge) garde tes données sur l'appareil. Pour effacer côté serveur : Supabase → **Table Editor → memo_sync** → supprime la ligne du code.

## 9. Le moteur de recherche de l'appli

Icône **loupe** en haut de la bibliothèque. La recherche est locale (elle marche hors ligne) et ne tient pas compte des majuscules.
Elle cherche dans :
- les **noms de dossiers** ;
- les **notes** : titre + texte des blocs texte, questions des cartes de la note, texte des cartes mentales ;
- les **flashcards** : recto, verso et nom.

Résultats groupés en Dossiers, Notes, Flashcards.
Elle ne cherche **pas** dans : l'écriture à la main et les dessins, le contenu des PDF, images, audios et vidéos, la corbeille, les onglets QRM et Focus.
Les **accents comptent** : « génétique » ne trouve pas « genetique ».

## 10. Messages d'erreur

| Message | Cause et solution |
|---|---|
| « Fonctions SQL introuvables » | Le script `supabase-setup.sql` n'a pas été lancé (ou attendre quelques secondes). |
| « Code invalide » ou « 3 lettres + 4 chiffres » | Mauvais format. Exemple : `ABC1234`. |
| « Trop de tentatives » | Plus de 120 appels en une minute : attends une minute. |
| « Serveur injoignable » | Pas d'internet, ou adresse du projet fausse, ou projet en pause. |
| « Erreur du serveur (401 / 403) » | Mauvaise clé (utilise la clé publique du projet). |
| « Conflit : réessayez » | Deux appareils ont écrit en même temps : relance **Synchroniser maintenant**. |

Un projet Supabase gratuit peut être mis en pause après une période d'inactivité : dans ce cas, réveille-le depuis ton tableau de bord Supabase.

## 11. Moteurs de recherche sur Internet (Google…)

Seul le code de l'appli est en ligne sur GitHub Pages, jamais tes notes. Si tu ne veux pas que Google référence la page, ajoute dans `index.html`, dans `<head>` :
`<meta name="robots" content="noindex">`.

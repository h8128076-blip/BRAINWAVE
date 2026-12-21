# Brainwave

Application web de révision : notes, flashcards, QRM et Focus (planning de journée, minuteur, pomodoro, calendrier).
Tout fonctionne dans le navigateur, les données restent sur ton appareil. Installable comme une appli (PWA).

## Fichiers

| Fichier | Rôle |
|---|---|
| `index.html` | L'application complète (MémoNotes + QRM + Focus) |
| `manifest.webmanifest` | Nom, couleurs et icônes pour l'installation |
| `sw.js` | Service worker (fonctionnement hors ligne) |
| `icon-192.png`, `icon-512.png` | Icônes de l'appli |
| `apple-touch-icon.png` | Icône pour l'écran d'accueil iPhone / iPad |
| `supabase-setup.sql` | Script à lancer dans Supabase pour la synchronisation |
| `SYNCHRO.md` | Explication complète de la synchronisation, de la recherche et des codes |
| `.nojekyll` | Dit à GitHub Pages de servir les fichiers tels quels |

## Mise en ligne avec GitHub Pages

1. Crée un dépôt sur GitHub (par exemple `brainwave`), en **public**.
2. Clique sur **Add file → Upload files** et glisse **tous** les fichiers de ce dossier, y compris `.nojekyll` (fichier caché : s'il n'apparaît pas, ce n'est pas bloquant). Puis **Commit changes**.
3. Va dans **Settings → Pages**. Dans « Build and deployment », choisis **Deploy from a branch**, la branche **main** et le dossier **/ (root)**, puis **Save**.
4. Après une à deux minutes, l'appli est disponible à l'adresse :
   `https://TON-PSEUDO.github.io/brainwave/`

## Installer sur le téléphone

- **Android (Chrome)** : ouvre l'adresse, menu ⋮ → **Installer l'application** (ou « Ajouter à l'écran d'accueil »).
- **iPhone / iPad (Safari)** : bouton Partager → **Sur l'écran d'accueil**.

## Mettre à jour l'appli

Remplace le fichier modifié sur GitHub (**Add file → Upload files**, même nom). Pour forcer les téléphones à recharger la nouvelle version, change aussi le numéro dans `sw.js` (`brainwave-v1` → `brainwave-v2`, etc.).

## Changer l'icône

Remplace `icon-192.png` (192 × 192), `icon-512.png` (512 × 512) et `apple-touch-icon.png` (180 × 180) en gardant les mêmes noms, puis désinstalle et réinstalle l'appli sur le téléphone (l'ancienne icône reste en cache).

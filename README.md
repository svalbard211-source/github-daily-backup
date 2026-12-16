# Sauvegarde quotidienne GitHub

**Français** · [English](README.en.md)

Chaque jour, une copie complète de **tous tes dépôts GitHub**, privés compris, sur ton ordinateur ou ton Google Drive. Si un dépôt est supprimé, écrasé ou si ton compte a un problème, tu as toujours ta copie.

- Aucun réglage : il trouve ton compte tout seul.
- Ne touche jamais à GitHub : il ne fait que lire.
- Garde une copie par jour pendant 30 jours, puis efface les plus anciennes.
- Les branches supprimées sur GitHub restent dans la copie.

## Installation

### Windows

1. Télécharge ce dépôt : bouton vert **Code → Download ZIP**, puis décompresse-le.
2. Double-clique sur **`install-windows.cmd`**. Si Windows affiche « Windows a protégé votre ordinateur », clique sur **Informations complémentaires → Exécuter quand même**.
3. La fenêtre affiche un code à 8 caractères et te demande d'appuyer sur Entrée : une page GitHub s'ouvre, colle le code, connecte-toi et accepte. Si on te demande « Authenticate Git with your GitHub credentials? », réponds **Y**.

C'est tout. L'installeur ajoute Git et GitHub CLI s'ils manquent, programme la sauvegarde tous les jours à midi (ou au prochain démarrage si le PC était éteint), puis lance une première sauvegarde.

### Mac et Linux

1. Télécharge et décompresse ce dépôt.
2. Ouvre un Terminal dans ce dossier (sur Mac : clic droit sur le dossier → **Services → Nouveau terminal au dossier**), puis tape : `bash mac-linux/install.sh`
3. Le Terminal affiche un code à 8 caractères : une page GitHub s'ouvre, colle le code, connecte-toi et accepte. Si on te demande « Authenticate Git with your GitHub credentials? », réponds **Y**.

Sur Mac, il faut [Homebrew](https://brew.sh) pour installer Git et GitHub CLI automatiquement. La sauvegarde tourne à midi si l'ordinateur est allumé. Pour écrire dans Google Drive sur Mac, il faut peut-être autoriser `cron` dans **Réglages Système → Confidentialité et sécurité → Accès complet au disque** ; en cas de souci, regarde `~/GitHub-Backup/cron.log`.

## Où sont mes copies ?

- Si **Google Drive pour ordinateur** est installé : dans le dossier **GitHub Backup** de ton Drive.
- Sinon : dans **Documents\GitHub Backup** (Windows) ou **~/GitHub Backup** (Mac, Linux).

Un sous-dossier par jour (`2026-01-15`), avec un fichier `.bundle` par dépôt. Le fichier **log.txt** dit ce qui s'est passé chaque jour.

L'outil garde aussi une copie de travail dans **GitHub-Backup** (avec un tiret) dans ton dossier personnel : c'est elle qui rend les sauvegardes rapides, ne la supprime pas.

Place : 30 jours de copies complètes peuvent remplir les 15 Go gratuits de Google Drive si tes dépôts sont gros. Baisse alors `-KeepDays` (voir Réglages).

## Récupérer un dépôt

Un fichier `.bundle` est un dépôt Git complet dans un seul fichier. Pour le remettre en dossier normal :

```
git clone "chemin/vers/compte__depot.bundle" mon-depot
```

## Réglages (facultatif)

| Option Windows | Option Mac/Linux | Rôle | Par défaut |
|---|---|---|---|
| `-Destination` | `--dest` | Dossier des copies | Google Drive ou Documents |
| `-KeepDays` | `--keep-days` | Jours de copies gardés | 30 |
| `-Owner` | `--owner` | Compte ou organisation à sauvegarder (répétable) | ton compte |

Ces options servent quand tu lances la sauvegarde à la main. Exemple pour sauvegarder aussi une organisation, dans l'**Invite de commandes** Windows :
`powershell -ExecutionPolicy Bypass -File "%USERPROFILE%\GitHub-Backup\backup.ps1" -Owner moncompte,mon-organisation`

## Désinstaller

- Windows : double-clique sur **`uninstall-windows.cmd`**.
- Mac et Linux : `bash mac-linux/install.sh --uninstall`

Tes copies déjà faites ne sont pas effacées.

## Bon à savoir

- L'installeur règle Git pour qu'il utilise ta connexion GitHub CLI (`gh auth setup-git`), ce qui permet de copier les dépôts privés.
- Sur Mac et Linux, une copie de ta connexion GitHub est gardée dans `~/GitHub-Backup/.gh-token`, lisible par toi seul, parce que la tâche du jour ne peut pas ouvrir le trousseau du système. La désinstallation la supprime.

## Licence

[MIT](LICENSE) : libre d'utilisation, de modification et de partage.

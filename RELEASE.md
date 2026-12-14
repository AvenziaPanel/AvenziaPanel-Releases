## Première bêta publique

Avenzia Group propose une première version d’évaluation de son panel Linux auto-hébergé. Cette préversion est destinée aux essais sur un VPS isolé. Sauvegardez vos données avant installation.

### Fonctionnalités

- Tableau de bord en temps réel, processeur, mémoire, stockage et trafic réseau.
- Comptes internes, rôles cumulables, permissions, sessions révocables et journal d’activité.
- Activation initiale par jeton à durée limitée, HTTPS et base SQLite locale.
- Agent de mise à jour distinct, vérification des signatures, sauvegarde et retour à la version précédente.

### Prérequis et installation

Debian 12 amd64 en priorité, avec systemd, apt, sudo, curl, connectivité IPv4, port TCP 8443 libre et au moins 256 Mio de disque libre en plus des données à sauvegarder.

```bash
curl -fsSL https://raw.githubusercontent.com/AvenziaPanel/AvenziaPanel-Releases/main/install.sh | sudo bash
```

Consultez le [guide d’installation](https://github.com/AvenziaPanel/AvenziaPanel-Releases/blob/main/INSTALLATION.md) pour inspecter le script, vérifier TLS et activer votre compte. Le mot de passe temporaire est inutilisable sans le jeton de la console.

### Limites connues

Cette bêta ne bénéficie pas d’un audit indépendant. Le certificat initial est autosigné. La langue disponible est le français, les applications du catalogue sont en préparation et ARM64 n’est pas distribué. Un redémarrage coupe temporairement l’accès au panel. Une restauration remplace les données par celles de l’instantané précédent.

Signalez les anomalies sans joindre de jetons, mots de passe, cookies ni données personnelles.

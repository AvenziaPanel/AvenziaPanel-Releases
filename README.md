<p align="center"><img src="logo.svg" width="72" alt="AvenziaPanel"></p>

# AvenziaPanel

Panneau d’administration Linux auto-hébergé d’Avenzia Group. Visualisez l’activité de votre serveur, créez des comptes internes et déléguez les droits depuis une interface web en français.

**Canal bêta · amd64 uniquement** — À évaluer sur une machine isolée et sauvegardée. La première cible est Debian 12 avec systemd. Cette préversion ne convient pas à la production.

## Installation

Vérifiez la présence de la [préversion signée](https://github.com/AvenziaPanel/AvenziaPanel-Releases/releases/tag/v0.0.3-beta.1) avant de lancer le script. Prévoyez un accès sudo, curl, IPv4, le port TCP 8443 disponible et un accès HTTPS sortant.

```bash
curl -fsSL https://raw.githubusercontent.com/AvenziaPanel/AvenziaPanel-Releases/main/install.sh | sudo bash
```

Le terminal affiche l’URL, l’empreinte TLS et un jeton valable 30 minutes. Ne publiez pas sa sortie. Sélectionnez **Première activation**, utilisez les identifiants temporaires du terminal avec le jeton et définissez un mot de passe unique.

- [Installation inspectable, HTTPS et dépannage](INSTALLATION.md)
- [Utilisation et maintenance](UTILISATION.md)
- [Notes de version](RELEASE.md) · [Historique](CHANGELOG.md)
- [Clé publique RSA](release.pub) · Empreinte SHA-256 du fichier PEM : `22db7b9781049f9c0a8466d567f0121084a9c7e3c62b5f22c1a88900857a3237`

Les installations consultent les releases publiques toutes les cinq minutes. Le canal bêta et les mises à jour automatiques sont actifs par défaut. Les données restent sur le serveur. Aucun compte GitHub n’est requis pour utiliser le panel.

## Migration depuis 0.0.1-beta.1

Sauvegardez vos données hors du serveur. L’ancien agent met à jour le panel et sa base mais ne peut pas installer les services système. Même si la nouvelle interface apparaît déjà, exécutez une fois cette commande pour installer les composants signés sans réinitialiser votre compte.

```bash
curl -fsSL https://raw.githubusercontent.com/AvenziaPanel/AvenziaPanel-Releases/main/install.sh | sudo bash
```

En session root sans sudo, utilisez la commande suivante.

```bash
curl -fsSL https://raw.githubusercontent.com/AvenziaPanel/AvenziaPanel-Releases/main/install.sh | bash
```

Contrôlez ensuite `avenziapanel doctor` en root. Le minuteur vérifie les mises à jour toutes les cinq minutes. En cas de besoin, `avenziapanel update rollback` et la confirmation OUI restaurent le panel, les composants et la base de l’instantané précédent. Les modifications ultérieures de cette base seront perdues. Le retour désactive les mises à jour automatiques et laisse les paquets et applications tiers en place.

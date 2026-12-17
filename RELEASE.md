# AvenziaPanel v0.0.3-beta.1

Préversion Debian 12 amd64. La console interactive utilise SSH local. Le gestionnaire suit les opérations, les services autorisés et les sauvegardes. Les intégrations Pterodactyl et Plesk sont expérimentales et soumises à une autorisation root distincte. Aucune application tierce ne s’installe lors de la mise à jour du panel.

Le manifeste signé lie désormais le panel et son agent. Le contrôle des copies Pterodactyl précède leur restauration. Les fichiers de jeu restent à sauvegarder séparément. Plesk exige une machine distante dédiée et une licence officielle. Le déploiement Plesk et le parcours de création d’un jeu depuis Wings restent à valider.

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

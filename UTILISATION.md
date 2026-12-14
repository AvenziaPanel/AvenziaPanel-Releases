# Utilisation

Le tableau de bord suit les ressources du serveur. L'historique se constitue après le démarrage. Sur Statistiques, choisir une période puis survoler une courbe. L’activité et les sessions dépendent de vos droits.

Dans Administration, créer un rôle, lui accorder les permissions minimales et enregistrer. Créer un compte, sélectionner ses rôles et transmettre le mot de passe provisoire par un canal confidentiel. Le destinataire doit le remplacer à la première connexion. Un compte sans rôle ne peut accéder aux pages. Le profil permet de vérifier ses droits.

Dans Sécurité du compte, révoquer les sessions inutilisées. Une modification du mot de passe ferme toutes les sessions. Le catalogue est informatif.

Dans Mises à jour, vérifier le canal et les notes avant installation. Une restauration remplace les données par celles du dernier instantané et désactive l’installation automatique. Faire une sauvegarde indépendante au préalable.

## Commandes de maintenance

```bash
sudo avenziapanel update check
sudo avenziapanel backup
sudo avenziapanel update
sudo avenziapanel update rollback
sudo avenziapanel uninstall
```

La restauration et la désinstallation demandent une confirmation. La désinstallation conserve les données, la configuration et les sauvegardes locales.

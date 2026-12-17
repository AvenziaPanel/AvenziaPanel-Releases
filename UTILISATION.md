# Utilisation

Le tableau de bord suit les ressources du serveur. L'historique se constitue après le démarrage. Sur Statistiques, choisir une période puis survoler une courbe. L’activité et les sessions dépendent de vos droits.

Dans Administration, créer un rôle, lui accorder les permissions minimales et enregistrer. Créer un compte, sélectionner ses rôles et transmettre le mot de passe provisoire par un canal confidentiel. Le destinataire doit le remplacer à la première connexion. Un compte sans rôle ne peut accéder aux pages. Le profil permet de vérifier ses droits.

Dans Sécurité du compte, révoquer les sessions inutilisées. Une modification du mot de passe ferme toutes les sessions.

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

## Applications expérimentales

Accordez séparément les permissions de consultation, d’installation, de gestion et de sauvegarde. Dans le catalogue, lancez le diagnostic, examinez les ports et les ressources puis confirmez l’opération. Consultez son résultat dans Opérations. Réservez la console aux comptes de confiance disposant d’un accès SSH local.

Les profils suivants sont des exemples à adapter sous /etc/avenziapanel, propriétaire root et mode 0600. N’activez que les actions nécessaires.

### AvenziaPtero

Exemple de ptero.json pour un domaine pointant vers le serveur avec les ports TCP 80, 443, 8080 et 2022 disponibles.

```json
{"domain":"panel.example.org","email":"admin@example.org","allow_install":true,"allow_wings":true,"create_node":true,"memory_mib":2048,"disk_mib":10240,"ports":[25565,25575],"node_id":1,"allocation_ip":"192.0.2.10"}
```

Sans domaine, choisir le Panel seul avec localhost et allow_local à true. Accès par tunnel SSH sur 127.0.0.1:18080. Créer le compte avec `sudo avenziapanel ptero-admin`. Pour les allocations, vérifier l’identifiant du node et son IP puis enregistrer une clé Application avec `sudo avenziapanel ptero-key`. Maximum 32 ports par demande. Configurer le pare-feu séparément.

Planifier la copie quotidienne en UTC. Une copie à froid interrompt la pile et exclut les données des jeux. Contrôler son intégrité avant restauration. Autoriser explicitement le numéro de correctif x dans approved_patch pour passer à v2.0.x. Conserver une sauvegarde externe avant modification ou retrait.

### AvenziaWeb

Réserver un hôte Ubuntu 24.04 vierge distinct. Ne jamais utiliser le serveur du panel. Placer la clé SSH dédiée dans web_ssh et les empreintes vérifiées dans web_hosts. Sur la cible, /etc/avenzia-plesk-target doit contenir le nom complet de la machine, appartenir à root et avoir le mode 0600.

```json
{"domain":"web.example.org","actions":["preflight"]}
```

Commencer avec ce web.json limité au diagnostic. Après examen des conditions Plesk, l’installation nécessite install et accept_plesk_terms à true. Autoriser séparément license, start, stop, restart, backup ou update selon le besoin. La licence officielle se place sur la cible dans /root/plesk-license.xml en mode 0600. Enregistrer la clé REST via `sudo avenziapanel plesk-key` pour contrôler l’API HTTPS sur 8443. Aucune suppression automatique de Plesk.

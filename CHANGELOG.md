# Historique

## 0.0.3-beta.1

Préversion Debian 12 amd64. La console interactive utilise SSH local. Le gestionnaire suit les opérations, les services autorisés et les sauvegardes. Les intégrations Pterodactyl et Plesk sont expérimentales et soumises à une autorisation root distincte. Aucune application tierce ne s’installe lors de la mise à jour du panel.

Le manifeste signé lie désormais le panel et son agent. Le contrôle des copies Pterodactyl précède leur restauration. Les fichiers de jeu restent à sauvegarder séparément. Plesk exige une machine distante dédiée et une licence officielle. Le déploiement Plesk et le parcours de création d’un jeu depuis Wings restent à valider.

## 0.0.3-beta · candidat

Console Linux HTTPS par SSH local, sessions indépendantes et permissions explicites. Catalogue, diagnostics, services, opérations persistantes et notifications. Intégrations expérimentales du Panel 2.0.0, de Wings et de la vérification REST Plesk. Ajout du changement de port confirmé et de la conservation des paramètres existants. L’agent des versions précédentes requiert une mise à niveau séparée pour les fonctions système.

## 0.0.1-beta.1

Correction de la lecture des cookies de session répartis sur plusieurs en-têtes HTTP. Le formulaire vérifie la session avant d’ouvrir le tableau de bord et explique le problème si le navigateur ne renvoie pas le cookie.

## 0.0.1-beta

Première préversion publique. Interface web en français, statistiques en direct, authentification par sessions, rôles et permissions, suivi d’activité et mises à jour signées. Voir les [notes de version](RELEASE.md).

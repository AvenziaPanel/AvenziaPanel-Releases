# Installation et exploitation

Cibles de validation amd64 : Ubuntu Server 22.04 et 24.04, Debian 12 et 13 avec systemd, apt et IPv4. Prévoir un VPS de test sauvegardé, un accès console, sudo, curl et de la place pour les archives, le binaire et deux copies de la base. Le script requiert au moins 256 Mio libres. Python 3 système, OpenSSL, curl, iproute2 et util-linux sont installés avec apt. Aucun environnement Node ou Rust n'est nécessaire sur le VPS.

## Méthode inspectable

```bash
ORG=AvenziaPanel
url="https://raw.githubusercontent.com/$ORG/AvenziaPanel-Releases/main"
curl -fLSs "$url/install.sh" -o install.sh
less install.sh
sha256sum install.sh
bash -n install.sh
sudo bash install.sh
```

Comparer le SHA-256 du script et le bloc de clé publique intégré à des valeurs obtenues par un canal indépendant avant sudo. Une comparaison avec la seule branche main ne garantit pas la confiance initiale. Variante rapide après vérification de la provenance :

```bash
curl -fsSL https://raw.githubusercontent.com/AvenziaPanel/AvenziaPanel-Releases/main/install.sh | sudo bash
```

Pour changer le port à la première installation, utiliser `sudo env PANEL_PORT=9443 bash install.sh`. Le script préserve ensuite le port existant. Les ports 80 et 443 restent libres. Autoriser TCP depuis votre réseau de gestion dans le pare-feu local et chez l'hébergeur sans supprimer les règles SSH. Exemple si UFW est déjà actif, remplacer l'adresse de documentation par votre IP : `sudo ufw allow from 192.0.2.10 to any port 8443 proto tcp`.

## Première connexion

Ouvrir https://IP_DU_VPS:8443/login, en adaptant l'IP si le serveur est derrière un NAT. Le certificat autosigné déclenche une alerte. Comparer son empreinte SHA-256 à celle du terminal avant de continuer. Utiliser **Première activation**, identifiant root, mot de passe provisoire root et jeton du terminal dans les 30 minutes. Choisir immédiatement un mot de passe unique de 12 caractères ou plus, sans espace initial ou final. Aucun compte système n'est créé pour ce compte du panel. Éviter les sessions terminal enregistrées.

```bash
sudo avenziapanel activation regenerate
sudo avenziapanel reset-password root
sudo avenziapanel status
sudo avenziapanel doctor
sudo avenziapanel logs
sudo avenziapanel backup
```

La première commande invalide le jeton précédent tant que le panel reste à activer. La deuxième génère un mot de passe temporaire après activation et révoque les sessions. Garder les sauvegardes hors du VPS également.

## HTTPS et proxy

Remplacer /etc/avenziapanel/cert.pem par la chaîne PEM complète et key.pem par la clé correspondante non chiffrée, propriétaire root:avenziapanel et mode 0640. Redémarrer avec `sudo avenziapanel restart`. Planifier le renouvellement, le certificat initial dure 365 jours. Un proxy facultatif doit relayer vers https://127.0.0.1:8443, valider le certificat amont avec une autorité de confiance, désactiver son tampon SSE pour /api/v1/system/stream, relayer les cookies et les en-têtes et limiter l'accès direct au port. Le service utilise l'adresse du pair TCP, donc le proxy sera visible dans les journaux et partagera le quota de connexion.

## Diagnostic, réparation et retrait

Vérifier `sudo ss -ltnp`, `sudo systemctl status avenziapanel`, `sudo journalctl -u avenziapanel -n 50` et `curl -kfsS https://127.0.0.1:8443/health` localement. Un HTTP 200 vide indique que la configuration SQLite est lisible. Contrôler DNS, horloge, certificats et accès HTTPS sortant vers GitHub si les téléchargements échouent.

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

`sudo avenziapanel uninstall` demande OUI et conserve /var/lib/avenziapanel, /etc/avenziapanel, /var/backups/avenziapanel et l'identité système dédiée. Les anciennes archives contiennent des données sensibles.


## Contrôle de la préversion

Dans un dossier contenant les huit fichiers de la release et la clé release.pub authentifiée par un canal indépendant, vérifier chaque signature puis les empreintes.

```bash
for f in SHA256SUMS manifest.json agent-linux-amd64 *.tar.gz; do
  openssl dgst -sha256 -verify release.pub -signature "$f.sig" "$f" || exit 1
done
sha256sum -c SHA256SUMS
```

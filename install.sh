#!/bin/bash
set -Eeuo pipefail
umask 027
export PATH=/usr/sbin:/usr/bin:/sbin:/bin
[[ $EUID = 0 ]] || { echo 'Utilisez sudo.'; exit 1; }
ORG='AvenziaPanel'
[[ "$ORG" =~ ^[A-Za-z0-9-]+$ ]] || { echo 'Dépôt public non configuré'; exit 1; }
. /etc/os-release
case "$ID:$VERSION_ID:$(uname -m)" in
 ubuntu:22.04:x86_64|ubuntu:24.04:x86_64|debian:12:x86_64|debian:13:x86_64) ;;
 *) echo "Système incompatible"; exit 1;;
esac
test -d /run/systemd/system
base=/opt/avenziapanel
etc=/etc/avenziapanel
data=/var/lib/avenziapanel
port=${PANEL_PORT:-8443}
if [[ -f $etc/panel.env ]]; then port=$(sed -n 's/^PANEL_PORT=//p' "$etc/panel.env"); fi
[[ $port =~ ^[1-9][0-9]{3,4}$ ]] && ((port>=1024 && port<65536)) || exit 1
[[ $(df -Pk / | awk 'END{print $4}') -gt 262144 ]] || { echo 'Espace insuffisant'; exit 1; }
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq </dev/null
apt-get install -y --no-install-recommends python3 openssl ca-certificates curl iproute2 util-linux </dev/null
if ! systemctl is-active --quiet avenziapanel.service && [[ -n $(ss -ltnH "sport = :$port") ]]; then echo "Port $port occupé"; exit 1; fi
if ! id avenziapanel >/dev/null 2>&1; then
 useradd --system --user-group --home-dir "$data" --shell /usr/sbin/nologin avenziapanel
else
 [[ $(getent passwd avenziapanel | cut -d: -f6,7) = "$data:/usr/sbin/nologin" && $(id -u avenziapanel) != 0 ]] || exit 1
fi
install -d -m755 "$base" "$base/releases"
install -d -m700 /var/backups/avenziapanel
install -d -m750 -g avenziapanel "$etc"
install -d -m700 -o avenziapanel -g avenziapanel "$data"
printf '%s\n' "$ORG" >"$etc/org"
cat > "$etc/release.pub" <<'KEY'
-----BEGIN PUBLIC KEY-----
MIIBojANBgkqhkiG9w0BAQEFAAOCAY8AMIIBigKCAYEAw7zlUrJyT3QUlj9qBNbs
e73VXhCCYvXZT8K81CgWR1PU6bgb4ucFgRIQyDb1di4MdhQoEMtT2bB3Nly9GMZc
zuC3svg8quPMdAruCcKDNrE9FlFA5b7MQPgnfhFKOfhHDFfMykrvv3kDgLuXsqnY
pAzW03M10kBcvSqW7ex2oNOrQY3vgBlmza9/InYDUAaojT6IN7fhB7hwz8k/rMqe
xiKIhs3XXIsGC8iGsji+RIMmnS7S4bf24DsQpFyoot8ezW3clxG+Y7IPh622eobM
OGjMSvCVLmSofYiY++pn9voGq1UFTDkGXZf4blb7GKfj8BZBmhO0AgWhm5zJdZ2W
KMn3UDMOeGe9Lk+jFEC/j7nqZ2ddvIgPz1qBMaVBpCeWDqPnRs5kqtQA4PnS9jly
vIXlWt93/4zWqGpSuXyIi6QLHZ7rhKdxNDShVpn+2pr2LHKmLQnG0fkaoxv9hjVb
0ffhdo37Cn8bUh7ywp+vMAxpJ4+LIqD5X9at7N7fusn5AgMBAAE=
-----END PUBLIC KEY-----
KEY
openssl pkey -pubin -in "$etc/release.pub" -noout
printf 'PANEL_PORT=%s\nPANEL_DB=%s/panel.db\n' "$port" "$data" >"$etc/panel.env"
ip=$(ip -4 route get 192.0.2.1 | awk '{for(i=1;i<=NF;i++)if($i=="src")print $(i+1)}')
if [[ ! -s $etc/key.pem && ! -s $etc/cert.pem ]]; then
 openssl req -x509 -newkey rsa:3072 -nodes -days 365 -subj '/CN=AvenziaPanel' -addext "subjectAltName=IP:$ip,IP:127.0.0.1" -keyout "$etc/key.pem" -out "$etc/cert.pem" 2>/dev/null
fi
chown root:avenziapanel "$etc/"{key,cert}.pem "$etc/panel.env"
chmod 640 "$etc/"{key,cert}.pem "$etc/panel.env"
url="https://github.com/$ORG/AvenziaPanel-Releases/releases/download/v0.0.1-beta.1"
stage=$(mktemp -d "$base/bootstrap.XXXXXX")
trap 'rm -rf -- "$stage"' EXIT
(
 cd "$stage"
 for item in SHA256SUMS SHA256SUMS.sig agent-linux-amd64 agent-linux-amd64.sig; do
   curl --proto '=https' --proto-redir '=https' -fLsS --retry 3 --max-time 180 "$url/$item" -o "$item"
 done
 for item in SHA256SUMS agent-linux-amd64; do
   openssl dgst -sha256 -verify "$etc/release.pub" -signature "$item.sig" "$item"
 done
 grep -E '^[0-9a-f]{64}  agent-linux-amd64$' SHA256SUMS | sha256sum -c -
 install -m700 agent-linux-amd64 "$base/agent.new"
 mv -f "$base/agent.new" "$base/agent"
)
cat >/usr/local/bin/avenziapanel <<'COMMAND'
#!/bin/bash
set -euo pipefail
export PATH=/usr/sbin:/usr/bin:/sbin:/bin
base=/opt/avenziapanel
case "${1:-help}" in
 help) echo 'avenziapanel version|status|start|stop|restart|logs|doctor|backup|update [check|rollback]|activation regenerate|reset-password NOM|uninstall'; exit;;
 version) cat "$base/current/VERSION"; exit;;
 status) systemctl status avenziapanel; exit;;
esac
[[ $EUID = 0 ]] || { echo 'Utilisez sudo'; exit 1; }
agent(){ "$base/agent" "$1"; }
local_account(){ runuser -u avenziapanel -- env PANEL_DB=/var/lib/avenziapanel/panel.db "$base/current/panel" "$@"; }
case "$1" in
 start|stop|restart) systemctl "$1" avenziapanel;;
 logs) journalctl -u avenziapanel -u avenziapanel-updater -n 100;;
 doctor) systemctl is-active avenziapanel avenziapanel-updater.timer; agent health; openssl x509 -in /etc/avenziapanel/cert.pem -noout -dates -fingerprint -sha256;;
 backup) agent backup;;
 update) case "${2:-install}" in install|check) agent "${2:-install}";; rollback) read -rp 'Remplacer la base par la sauvegarde ? OUI : ' answer; [[ $answer = OUI ]] && agent rollback;; *) exit 2;; esac;;
 activation) [[ ${2:-} = regenerate ]] && local_account regenerate;;
 reset-password) local_account reset "${2:?Nom requis}";;
 uninstall)
 read -rp 'Désinstaller et conserver les données, la configuration et les sauvegardes ? OUI : ' answer
 [[ $answer = OUI ]] || exit 1
 systemctl disable --now avenziapanel-request.path avenziapanel-updater.timer avenziapanel.service
 systemctl stop avenziapanel-request.service avenziapanel-updater.service
 rm -f /etc/systemd/system/avenziapanel{.service,-updater.service,-updater.timer,-request.path,-request.service}
 systemctl daemon-reload
 rm -rf -- /opt/avenziapanel
 rm -f /usr/local/bin/avenziapanel
 echo 'Données conservées dans /var/lib, /etc et /var/backups sous avenziapanel.';;
 *) exit 2;;
esac
COMMAND
chmod 755 /usr/local/bin/avenziapanel
cat >/etc/systemd/system/avenziapanel-request.path <<'UNIT'
[Path]
PathExists=/var/lib/avenziapanel/request
Unit=avenziapanel-request.service
[Install]
WantedBy=multi-user.target
UNIT
cat >/etc/systemd/system/avenziapanel-request.service <<'UNIT'
[Unit]
Description=Demandes de maintenance AvenziaPanel
[Service]
Type=oneshot
ExecStart=/opt/avenziapanel/agent request
TimeoutStartSec=10min
UNIT
cat >/etc/systemd/system/avenziapanel-updater.service <<'UNIT'
[Unit]
Description=Vérification et reprise AvenziaPanel
After=network-online.target
[Service]
Type=oneshot
ExecStart=/opt/avenziapanel/agent timer
TimeoutStartSec=10min
UNIT
cat >/etc/systemd/system/avenziapanel-updater.timer <<'UNIT'
[Unit]
Description=Vérification périodique AvenziaPanel
[Timer]
OnBootSec=45s
OnUnitActiveSec=5min
RandomizedDelaySec=40
[Install]
WantedBy=timers.target
UNIT
cat >/etc/systemd/system/avenziapanel.service <<'UNIT'
[Unit]
Description=AvenziaPanel HTTPS
After=network.target

[Service]
User=avenziapanel
Group=avenziapanel
EnvironmentFile=/etc/avenziapanel/panel.env
ExecStart=/opt/avenziapanel/current/panel serve
Restart=on-failure
UMask=0077
NoNewPrivileges=yes
PrivateTmp=yes
ProtectSystem=strict
ProtectHome=yes
ReadWritePaths=/var/lib/avenziapanel
CapabilityBoundingSet=
ProtectKernelTunables=yes
ProtectControlGroups=yes

[Install]
WantedBy=multi-user.target
UNIT
systemctl daemon-reload
"$base/agent" bootstrap
activation=$(runuser -u avenziapanel -- env PANEL_DB="$data/panel.db" "$base/current/panel" init)
systemctl enable avenziapanel.service avenziapanel-updater.timer avenziapanel-request.path
systemctl restart avenziapanel.service
curl -kfSs --retry 10 --retry-connrefused --retry-delay 1 "https://127.0.0.1:$port/health"
systemctl start avenziapanel-updater.timer avenziapanel-request.path
echo "AvenziaPanel $(cat "$base/current/VERSION") en ligne sur https://$ip:$port"
openssl x509 -in "$etc/cert.pem" -noout -fingerprint -sha256
echo "Port TCP $port · $(systemctl is-active avenziapanel.service)"
if [[ -n $activation ]]; then
 echo "Identifiant root · mot de passe provisoire root"
 printf '%s\n' "$activation"
 echo "Changement obligatoire à la première connexion."
else
 echo "Installation existante · comptes conservés."
fi
unset activation
echo "Autorisez TCP $port depuis vos IP de gestion si nécessaire. Pare-feu inchangé."

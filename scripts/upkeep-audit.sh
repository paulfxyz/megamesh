#!/usr/bin/env bash
# megamesh — read-only upkeep audit. Run as root on the server. Changes nothing.
# Prints one PASS/WARN/FAIL line per check; exit code 0 = no FAIL, 1 = at least one FAIL.
# Expectations can be overridden: DOMAIN, EXPECT_IP, EXPECT_PORTS, EXPECT_PEERS, MIN_CERT_DAYS.
set -uo pipefail
[[ -f /etc/megamesh.conf ]] && . /etc/megamesh.conf
DOMAIN="${DOMAIN:-$(hostname -f 2>/dev/null)}"
EXPECT_IP="${EXPECT_IP:-}"
EXPECT_PORTS="${EXPECT_PORTS:-22/tcp 443/tcp 51820/udp}"
MIN_CERT_DAYS="${MIN_CERT_DAYS:-14}"
fails=0; warns=0
ok()   { printf 'PASS  %-22s %s\n' "$1" "$2"; }
warn() { printf 'WARN  %-22s %s\n' "$1" "$2"; warns=$((warns+1)); }
bad()  { printf 'FAIL  %-22s %s\n' "$1" "$2"; fails=$((fails+1)); }

# 1. Host
printf 'INFO  host                   %s | kernel %s | up %s | %s\n' "$(hostname)" "$(uname -r)" "$(uptime -p | sed 's/up //')" "$(. /etc/os-release; echo "$PRETTY_NAME")"
newest=$(rpm -q kernel --qf '%{VERSION}-%{RELEASE}.%{ARCH}\n' 2>/dev/null | sort -V | tail -1)
if [[ -z "$newest" ]]; then :; elif [[ "$newest" == "$(uname -r)" ]]; then ok kernel "running the newest installed kernel"; else warn kernel "running $(uname -r), newer installed: $newest (reboot pending)"; fi
n=$(dnf -q check-update 2>/dev/null | grep -cE '^[A-Za-z0-9]' || true); [[ "${n:-0}" == 0 ]] && ok updates "no pending package updates" || warn updates "${n} package(s) pending"
sec=$(dnf -q updateinfo list security 2>/dev/null | grep -c . || true); [[ "${sec:-0}" == 0 ]] && ok security-advisories "none open" || bad security-advisories "${sec} open"
failed=$(systemctl --failed --no-legend 2>/dev/null | awk '{print $2}' | tr '\n' ' '); [[ -z "${failed// }" ]] && ok systemd "no failed units" || bad systemd "failed: $failed"
d=$(df --output=pcent / | tail -1 | tr -dc 0-9); [[ $d -lt 80 ]] && ok disk "/ at ${d}%" || warn disk "/ at ${d}%"
m=$(free -m | awk 'NR==2{printf "%d", $7*100/$2}'); [[ $m -gt 15 ]] && ok memory "${m}% available" || warn memory "only ${m}% available"
chronyc tracking 2>/dev/null | grep -q 'Leap status *: Normal' && ok time-sync "chrony synchronised" || warn time-sync "chrony not in Normal state"

# 2. Containers and VPN
for c in caddy wg-easy; do
  s=$(docker inspect -f '{{.State.Status}} {{if .State.Health}}{{.State.Health.Status}}{{end}}' "$c" 2>/dev/null)
  [[ "$s" == running* && "$s" != *unhealthy* ]] && ok "container:$c" "$s" || bad "container:$c" "${s:-missing}"
done
printf 'INFO  images                 %s\n' "$(docker ps --format '{{.Names}}={{.Image}}' | tr '\n' ' ')"
peers=$(docker exec wg-easy wg show wg0 peers 2>/dev/null | grep -c .)
[[ -n "${EXPECT_PEERS:-}" && "$peers" != "$EXPECT_PEERS" ]] && warn wg-peers "$peers peers, expected $EXPECT_PEERS" || ok wg-peers "$peers peers"
[[ "$(sysctl -n net.ipv4.ip_forward)" == 1 ]] && ok ip-forward "enabled" || bad ip-forward "disabled, VPN cannot route"

# 3. Firewall and listeners
z=$(firewall-cmd --get-default-zone 2>/dev/null); t=$(firewall-cmd --zone="$z" --query-target=DROP >/dev/null 2>&1 && echo DROP || firewall-cmd --zone="$z" --list-all 2>/dev/null | awk '/target:/{print $2}')
[[ "$t" == DROP ]] && ok firewall-target "zone $z target DROP" || bad firewall-target "zone $z target ${t:-unknown}"
have=$(firewall-cmd --zone="$z" --list-ports 2>/dev/null | tr ' ' '\n' | sort | tr '\n' ' '); want=$(echo $EXPECT_PORTS | tr ' ' '\n' | sort | tr '\n' ' ')
[[ "$have" == "$want" && -z "$(firewall-cmd --zone="$z" --list-services)" ]] && ok firewall-ports "exactly: $have" || bad firewall-ports "have [$have] services [$(firewall-cmd --zone="$z" --list-services)] want [$want]"
listen=$(ss -tulnH | awk '$5 !~ /^(127\.|\[::1\])/ {n=split($5,a,":"); print $1"/"a[n]}' | sort -u | tr '\n' ' ')
for p in $listen; do [[ " $EXPECT_PORTS " == *" ${p#*/}/${p%%/*} "* ]] || bad listeners "unexpected public listener $p"; done; ok listeners "public: $listen"
[[ "$(systemctl is-active fail2ban)" == active ]] && ok fail2ban "$(fail2ban-client status sshd 2>/dev/null | awk '/Currently banned/{print $NF" banned now"}')" || bad fail2ban "not active"

# 4. SSH and accounts
sc=$(sshd -T 2>/dev/null)
chk() { echo "$sc" | grep -qix "$2" && ok "sshd:$1" "$2" || bad "sshd:$1" "expected '$2', got '$(echo "$sc" | grep -i "^$1 " | head -1)'"; }
chk passwordauthentication "passwordauthentication no"; chk kbdinteractiveauthentication "kbdinteractiveauthentication no"; chk permitrootlogin "permitrootlogin without-password"; chk maxauthtries "maxauthtries 3"
k=$(grep -cE '^(ssh|ecdsa|sk-)' /root/.ssh/authorized_keys 2>/dev/null); printf 'INFO  authorized_keys        %s key(s): %s\n' "$k" "$(ssh-keygen -lf /root/.ssh/authorized_keys 2>/dev/null | awk '{print $2" "$NF}' | tr '\n' ';')"
extra=$(awk -F: '$3==0 && $1!="root"{print $1}' /etc/passwd); [[ -z "$extra" ]] && ok uid0 "only root" || bad uid0 "extra UID 0 accounts: $extra"
empty=$(awk -F: '($2=="" ){print $1}' /etc/shadow); [[ -z "$empty" ]] && ok empty-passwords "none" || bad empty-passwords "$empty"
printf 'INFO  last-logins            %s\n' "$(last -F -w 2>/dev/null | grep -v '^$\|wtmp\|^reboot' | head -5 | awk '{print $1"@"$3" "$5" "$6" "$7}' | tr '\n' ';')"
printf 'INFO  selinux                %s (by design on this host)\n' "$(getenforce 2>/dev/null)"

# 5. Certificate and web
end=$(echo | timeout 8 openssl s_client -connect 127.0.0.1:443 -servername "$DOMAIN" 2>/dev/null | openssl x509 -noout -enddate 2>/dev/null | cut -d= -f2)
if [[ -n "$end" ]]; then days=$(( ($(date -d "$end" +%s) - $(date +%s)) / 86400 )); [[ $days -ge $MIN_CERT_DAYS ]] && ok certificate "expires $(date -d "$end" +%F) (${days} days)" || bad certificate "expires in ${days} days"; else bad certificate "none served for $DOMAIN"; fi
code=$(curl -s -o /dev/null -w '%{http_code}' --resolve "$DOMAIN:443:127.0.0.1" "https://$DOMAIN/" 2>/dev/null); [[ "$code" =~ ^(200|30[1-8]|401)$ ]] && ok web-ui "HTTP $code" || bad web-ui "HTTP ${code:-none}"

# 6. DNS as seen from the box
if [[ -n "$EXPECT_IP" ]]; then
  a=$(dig +short A "$DOMAIN" | sort | tr '\n' ' '); [[ "$a" == "$EXPECT_IP " ]] && ok dns-A "$a" || bad dns-A "got [$a] expected [$EXPECT_IP]"
  [[ -z "$(dig +short AAAA "$DOMAIN")" ]] && ok dns-AAAA "none" || bad dns-AAAA "$(dig +short AAAA "$DOMAIN")"
  r=$(dig +short -x "$EXPECT_IP" | sed 's/\.$//'); [[ "$r" == "$DOMAIN" ]] && ok dns-PTR "$r" || bad dns-PTR "got [$r]"
  [[ "$(curl -s4 --max-time 8 https://ifconfig.me 2>/dev/null)" == "$EXPECT_IP" ]] && ok egress-ip "box exits as $EXPECT_IP" || warn egress-ip "outbound address differs or lookup failed"
fi

# 7. Upgrade machinery
systemctl is-enabled megamesh-upgrade.timer >/dev/null 2>&1 && ok upgrade-timer "next: $(systemctl list-timers megamesh-upgrade.timer --no-legend | awk '{print $1,$2,$3}')" || bad upgrade-timer "not enabled"
last=$(journalctl -u megamesh-upgrade -o cat --no-pager -n 400 2>/dev/null | grep -E 'megamesh-upgrade: (✔|✖|↻|no reboot)' | tail -1); [[ "$last" == *✖* ]] && bad last-upgrade "$last" || ok last-upgrade "${last:-no run recorded}"
printf 'INFO  installer              %s\n' "$(grep -m1 -E '^## ' /root/megamesh/CHANGELOG.md 2>/dev/null || echo unknown)"
printf '\nSUMMARY: %d fail, %d warn\n' "$fails" "$warns"
[[ $fails -eq 0 ]]

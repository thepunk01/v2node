#!/bin/bash
set -Eeuo pipefail
umask 077
[[ $EUID -eq 0 ]] || { echo "Run as root"; exit 1; }
repo=thepunk01/v2node
tag="${1:-}"
[[ "$tag" =~ ^mieru-[0-9]+(-[a-zA-Z0-9.-]+)?$ ]] || { echo "Specify a release tag, e.g. mieru-2-test"; exit 1; }
case "$(uname -m)" in
 x86_64|amd64) arch=64 ;;
 aarch64|arm64) arch=arm64-v8a ;;
 *) echo "Unsupported architecture"; exit 1 ;;
esac
for cmd in curl unzip sha256sum systemctl flock; do command -v "$cmd" >/dev/null; done
exec 9>/run/v2node-upgrade.lock
flock -n 9
bin=/usr/local/v2node/v2node
[[ -x "$bin" && -f /etc/v2node/config.json ]]
systemctl is-active --quiet v2node
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
asset="v2node-linux-${arch}.zip"
url="https://github.com/${repo}/releases/download/${tag}"
curl -fLS --retry 3 "$url/$asset" -o "$tmp/$asset"
curl -fLS --retry 3 "$url/$asset.sha256" -o "$tmp/$asset.sha256"
(cd "$tmp"; sha256sum -c "$asset.sha256")
unzip -p "$tmp/$asset" v2node > "$tmp/v2node"
chmod 755 "$tmp/v2node"
"$tmp/v2node" version
backup="/root/v2node-backup-$(date +%Y%m%d-%H%M%S)-$$"
mkdir -m 700 "$backup"
cp -a "$bin" "$backup/v2node"
cp -a /etc/v2node "$backup/config"
echo "Backup: $backup"
install -m 755 "$tmp/v2node" "$bin.new"
rollback() {
  trap - ERR
  echo "Upgrade failed; restoring previous binary"
  install -m 755 "$backup/v2node" "$bin.rollback"
  mv -f "$bin.rollback" "$bin"
  systemctl restart v2node
  exit 1
}
trap rollback ERR
mv -f "$bin.new" "$bin"
systemctl restart v2node
pid=$(systemctl show -p MainPID --value v2node)
[[ "$pid" =~ ^[1-9][0-9]*$ ]]
for i in {1..6}; do
 sleep 5
 systemctl is-active --quiet v2node
 [[ "$(systemctl show -p MainPID --value v2node)" == "$pid" ]]
done
trap - ERR
"$bin" version
echo "Upgrade complete. Verify real client connectivity and panel traffic reporting."
echo "Rollback binary: $backup/v2node"

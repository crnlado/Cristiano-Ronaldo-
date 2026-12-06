#!/bin/bash
set -e
PORT=443
SNI=www.microsoft.com

apt-get update -y && apt-get install -y curl openssl
bash -c "$(curl -L https://github.com/XTLS/Xray-install/raw/main/install-release.sh)" @ install

UUID=$(xray uuid)
KEYS=$(xray x25519)
PRIV=$(echo "$KEYS" | awk '/Private/{print $NF}')
PUB=$(echo "$KEYS" | awk '/Public|Password/{print $NF}')
SID=$(openssl rand -hex 4)

cat > /usr/local/etc/xray/config.json <<EOT
{
  "inbounds": [{
    "port": $PORT, "protocol": "vless",
    "settings": { "clients": [{ "id": "$UUID", "flow": "xtls-rprx-vision" }], "decryption": "none" },
    "streamSettings": {
      "network": "tcp", "security": "reality",
      "realitySettings": {
        "dest": "$SNI:443", "serverNames": ["$SNI"],
        "privateKey": "$PRIV", "shortIds": ["$SID"]
      }
    }
  }],
  "outbounds": [{ "protocol": "freedom" }]
}
EOT

systemctl enable xray && systemctl restart xray
IP=$(curl -s ifconfig.me)
echo
echo "vless://$UUID@$IP:$PORT?encryption=none&flow=xtls-rprx-vision&security=reality&sni=$SNI&fp=chrome&pbk=$PUB&sid=$SID&type=tcp#my-vps"

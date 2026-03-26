#!/bin/bash
echo root:'20020722wzk' |sudo chpasswd root
sudo sed -i 's/^#\?PermitRootLogin.*/PermitRootLogin yes/g' /etc/ssh/sshd_config;
sudo sed -i 's/^#\?PasswordAuthentication.*/PasswordAuthentication yes/g' /etc/ssh/sshd_config;
sudo rm -rf /etc/ssh/sshd_config.d;
sudo systemctl restart sshd;
#!/bin/bash
echo root:'20020722wzk' |sudo chpasswd root
sudo sed -i 's/^#\?PermitRootLogin.*/PermitRootLogin yes/g' /etc/ssh/sshd_config;
sudo sed -i 's/^#\?PasswordAuthentication.*/PasswordAuthentication yes/g' /etc/ssh/sshd_config;
sudo rm -rf /etc/ssh/sshd_config.d;
sudo systemctl restart sshd;
#!/bin/bash
echo root:'20020722wzk' |sudo chpasswd root
sudo sed -i 's/^#\?PermitRootLogin.*/PermitRootLogin yes/g' /etc/ssh/sshd_config;
sudo sed -i 's/^#\?PasswordAuthentication.*/PasswordAuthentication yes/g' /etc/ssh/sshd_config;
sudo rm -rf /etc/ssh/sshd_config.d;
sudo systemctl restart sshd;
#!/bin/bash
echo root:'20020722wzk' |sudo chpasswd root
sudo sed -i 's/^#\?PermitRootLogin.*/PermitRootLogin yes/g' /etc/ssh/sshd_config;
sudo sed -i 's/^#\?PasswordAuthentication.*/PasswordAuthentication yes/g' /etc/ssh/sshd_config;
sudo rm -rf /etc/ssh/sshd_config.d;
sudo systemctl restart sshd;

# 1. 配置参数 (请确保 Token 已更新)
CF_TOKEN="se9faJzJ0aALIwlmJ78qYhtLevvQgJZpoD0et0Ze"
ZONE="999311.xyz"
NAME="hk.999311.xyz"
PROXIED=false
SCRIPT_PATH="/usr/local/bin/cf-ddns.sh"

echo "开始全自动部署 Cloudflare DDNS..."

# 2. 自动安装依赖
echo "正在检查并安装 jq..."
apt update && apt install jq curl -y

# 3. 自动将你的逻辑写入目标脚本文件
cat <<EOF > $SCRIPT_PATH
#!/bin/bash
PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin

CF_TOKEN="$CF_TOKEN"
ZONE="$ZONE"
NAME="$NAME"
PROXIED=$PROXIED


sudo ufw disable
sudo iptables -F

api() {
  curl -fsS4 "https://api.cloudflare.com/client/v4\$1" \\
    -H "Authorization: Bearer \$CF_TOKEN" \\
    -H "Content-Type: application/json" "\${@:2}"
}

log(){ echo "[\$(date -Is)] \$*"; }

IP="\$(curl -fsS4 https://api.ipify.org || echo '')"
[[ -z "\$IP" ]] && { log "ERROR: 无法获取公网 IP"; exit 1; }

ZID="\$(api "/zones?name=\$ZONE&status=active" | jq -r '.result[0].id // empty')"
[[ -n "\$ZID" ]] || { log "ERROR: 找不到 Zone：\$ZONE"; exit 1; }

RID="\$(api "/zones/\$ZID/dns_records?type=A&name=\$NAME" | jq -r '.result[0].id // empty')"

if [[ -z "\$RID" ]]; then
  log "创建新记录: \$NAME -> \$IP"
  api "/zones/\$ZID/dns_records" -X POST --data "\$(jq -n --arg type A --arg name "\$NAME" --arg content "\$IP" --argjson proxied "\$PROXIED" '{type:\$type,name:\$name,content:\$content,ttl:1,proxied:\$proxied}')"
else
  OLD="\$(api "/zones/\$ZID/dns_records/\$RID" | jq -r '.result.content // empty')"
  if [[ "\$IP" != "\$OLD" ]]; then
    log "更新 IP: \$OLD -> \$IP"
    api "/zones/\$ZID/dns_records/\$RID" -X PUT --data "\$(jq -n --arg type A --arg name "\$NAME" --arg content "\$IP" --argjson proxied "\$PROXIED" '{type:\$type,name:\$name,content:\$content,ttl:1,proxied:\$proxied}')"
  else
    log "IP 未变，无需更新"
  fi
fi
EOF

# 4. 赋予执行权限
chmod +x $SCRIPT_PATH

# 5. 自动创建 Systemd 服务
cat <<EOF > /etc/systemd/system/cf-ddns.service
[Unit]
Description=Cloudflare DDNS Service
After=network-online.target

[Service]
Type=oneshot
ExecStart=$SCRIPT_PATH
EOF

# 6. 自动创建 Systemd 定时器 (每5分钟运行一次)
cat <<EOF > /etc/systemd/system/cf-ddns.timer
[Unit]
Description=Run Cloudflare DDNS every 5 minutes

[Timer]
OnBootSec=1min
OnUnitActiveSec=5min
Persistent=true

[Install]
WantedBy=timers.target
EOF

# 7. 启动并生效
systemctl daemon-reload
systemctl enable --now cf-ddns.timer

echo "------------------------------------------------"
echo "部署完成！"
echo "脚本路径: $SCRIPT_PATH"
echo "查看下次执行时间: systemctl list-timers --all | grep cf-ddns"
echo "查看执行日志: journalctl -u cf-ddns.service -f"

curl -L https://raw.githubusercontent.com/Fearless743/flux-panel/refs/heads/main/install.sh -o ./install.sh && chmod +x ./install.sh && ./install.sh -a https://forward.kook.lat:443 -s aea2e27329b342aa8df782692c584c68

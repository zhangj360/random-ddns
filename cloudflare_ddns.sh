#!/bin/bash

# === Cloudflare DDNS 自动更新 ===
# 替换以下内容为你的实际信息
CF_EMAIL="cloudflare注册邮箱"
CF_API_KEY="你的token"
ZONE_NAME="你的域名"
RECORD_NAME="你的域名"

# === 自动检测公网 IPv4 ===
IP=$(curl -4 -s https://api.ipify.org)
if [[ -z "$IP" ]]; then
  echo "❌ 无法获取公网 IPv4 地址"
  exit 1
fi

# === 获取 Zone ID ===
ZONE_ID=$(curl -s -X GET "https://api.cloudflare.com/client/v4/zones?name=${ZONE_NAME}" \
  -H "X-Auth-Email: ${CF_EMAIL}" \
  -H "X-Auth-Key: ${CF_API_KEY}" \
  -H "Content-Type: application/json" | jq -r '.result[0].id')

# === 获取 Record ID ===
RECORD_ID=$(curl -s -X GET "https://api.cloudflare.com/client/v4/zones/${ZONE_ID}/dns_records?name=${RECORD_NAME}" \
  -H "X-Auth-Email: ${CF_EMAIL}" \
  -H "X-Auth-Key: ${CF_API_KEY}" \
  -H "Content-Type: application/json" | jq -r '.result[0].id')

# === 更新 IP ===
UPDATE=$(curl -s -X PUT "https://api.cloudflare.com/client/v4/zones/${ZONE_ID}/dns_records/${RECORD_ID}" \
  -H "X-Auth-Email: ${CF_EMAIL}" \
  -H "X-Auth-Key: ${CF_API_KEY}" \
  -H "Content-Type: application/json" \
  --data "{\"type\":\"A\",\"name\":\"${RECORD_NAME}\",\"content\":\"${IP}\",\"ttl\":120,\"proxied\":false}")

if echo "$UPDATE" | grep -q '"success":true'; then
  echo "✅ Cloudflare DDNS 已更新：$RECORD_NAME -> $IP"
else
  echo "❌ 更新失败：$UPDATE"
fi
#!/bin/bash
# SplitGasto 2026 - Deploy del Worker a Cloudflare Workers
# Uso: CF_API_TOKEN="tu_token" CF_ACCOUNT_ID="tu_account_id" bash DEPLOY.sh
set -e

if [ -z "$CF_API_TOKEN" ] || [ -z "$CF_ACCOUNT_ID" ]; then
  echo "ERROR: Define CF_API_TOKEN y CF_ACCOUNT_ID primero"
  echo "   export CF_API_TOKEN='...'"
  echo "   export CF_ACCOUNT_ID='...'"
  exit 1
fi

echo "=== Desplegando Worker + assets con wrangler deploy ==="
CLOUDFLARE_API_TOKEN="$CF_API_TOKEN" \
CLOUDFLARE_ACCOUNT_ID="$CF_ACCOUNT_ID" \
npx wrangler deploy

echo "Deploy completado"

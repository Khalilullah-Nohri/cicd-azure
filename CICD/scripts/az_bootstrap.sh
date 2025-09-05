#!/usr/bin/env bash
set -euo pipefail


# === CHANGE ME ===
RG="rg-cicd-demo"
LOC="westeurope" # or your nearest region
ACR="cicddemoacr123" # must be globally unique
PLAN="appservice-plan-demox"
APP="webapp-cicd-demo"
RUNTIME_PORT=8000 # 8000 for FastAPI, 3000 for Node


az group create -n "$RG" -l "$LOC"
az acr create -n "$ACR" -g "$RG" --sku Basic --admin-enabled false


# Service principal with push perms to ACR
SP_JSON=$(az ad sp create-for-rbac \
    --name sp-cicd-demo \
    --role acrpush \
--scopes $(az acr show -n "$ACR" --query id -o tsv))
echo "$SP_JSON" > sp.json


# App Service plan + Web App for Containers
az appservice plan create -g "$RG" -n "$PLAN" --is-linux --sku B1
az webapp create -g "$RG" -p "$PLAN" -n "$APP" \
-i "$ACR.azurecr.io/demo:placeholder" --runtime-version ""


# Create staging slot for blue‑green
az webapp deployment slot create -g "$RG" -n "$APP" --slot staging


# Configure container settings (port)
az webapp config appsettings set -g "$RG" -n "$APP" \
--settings WEBSITES_PORT=$RUNTIME_PORT
az webapp config appsettings set -g "$RG" -n "$APP" --slot staging \
--settings WEBSITES_PORT=$RUNTIME_PORT


echo "Bootstrap complete. Save sp.json safely for Jenkins credentials."
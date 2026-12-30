#!/bin/bash
# make.sh - set the scene for the practical trial exam (README.md) on the lab's cluster. Run it once, as root on vault1.
set -euo pipefail
cd "$(dirname "$0")"
source ./common.sh
if v secrets list -format=json | jq -e '."shop/"' >/dev/null; then echo "already made: clean up first (see README.md)"; exit 1; fi
v secrets enable -path=shop kv-v2
sleep 2 # kv-v2 prepares its storage
v kv put shop/app/web color=blue >/dev/null
v kv put shop/app/payroll salary=1138 >/dev/null
v auth list -format=json | jq -e '."userpass/"' >/dev/null || v auth enable userpass
v write auth/userpass/users/nina password=trial
v secrets enable -path=trial-transit transit
v write -f trial-transit/keys/orders >/dev/null
v write -field=ciphertext trial-transit/encrypt/orders plaintext="$(printf 'order 1138' | base64)" > e-old.txt
echo "Ready. Read README.md, and start the clock."

#!/usr/bin/env bash
set -euo pipefail

RPC="${ANCHOR_PROVIDER_URL:-}"
if [ -z "$RPC" ] && [ -f .env ]; then
  # shellcheck disable=SC1091
  source .env
  RPC="$ANCHOR_PROVIDER_URL"
fi
FUNDER="$HOME/.config/solana/id.json"

KEYPAIR="$(mktemp /tmp/prv-test-wallet-XXXXXX.json)"
TMPDIR="$(dirname "$KEYPAIR")"
trap 'rm -f "$KEYPAIR"' EXIT

solana-keygen new --no-bip39-passphrase --force -o "$KEYPAIR" >/dev/null 2>&1
ADDR="$(solana-keygen pubkey "$KEYPAIR")"
echo "Fresh test wallet: $ADDR"

solana transfer --from "$FUNDER" "$ADDR" 2 --allow-unfunded-recipient --url "$RPC"

ANCHOR_PROVIDER_URL="$RPC" ANCHOR_WALLET="$KEYPAIR" \
  pnpm exec ts-mocha -p ./tsconfig.json -t 1000000 "tests/**/*.ts"
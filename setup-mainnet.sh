#!/bin/bash
# Run in your own terminal (needs network and a TTY): bash setup-mainnet.sh
# Builds Pearl, creates a mainnet wallet, starts pearld + oyster.
set -euo pipefail
cd "$(dirname "$0")"
umask 077
export GOTOOLCHAIN=auto

step() { printf '\n== %s\n' "$*"; }

step "1/5 toolchains"
command -v go >/dev/null || brew install go
command -v task >/dev/null || brew install go-task

step "2/5 build pearld, prlctl, oyster, oystercli"
task build:blockchain

step "3/5 config (existing files are kept)"
APP="$HOME/Library/Application Support"
USER_RPC="pearl$(openssl rand -hex 4)"
PASS_RPC="$(openssl rand -hex 24)"
mkdir -p "$APP/Pearld" "$APP/Oyster" "$APP/Prlctl"
existing=0
for f in "$APP/Pearld/pearld.conf" "$APP/Oyster/oyster.conf" "$APP/Prlctl/prlctl.conf"; do
	[ -f "$f" ] && existing=$((existing + 1))
done
if [ "$existing" -eq 0 ]; then
	printf '[Application Options]\nrpcuser=%s\nrpcpass=%s\nrpclisten=127.0.0.1:44107\nrpclisten=[::1]:44107\ntxindex=1\n' \
		"$USER_RPC" "$PASS_RPC" >"$APP/Pearld/pearld.conf"
	printf '[Application Options]\nusername=%s\npassword=%s\npearldusername=%s\npearldpassword=%s\nrpcconnect=127.0.0.1:44107\nrpclisten=127.0.0.1:44207\nrpclisten=[::1]:44207\n' \
		"$USER_RPC" "$PASS_RPC" "$USER_RPC" "$PASS_RPC" >"$APP/Oyster/oyster.conf"
	printf '[Application Options]\nrpcuser=%s\nrpcpass=%s\nrpcserver=127.0.0.1\n' \
		"$USER_RPC" "$PASS_RPC" >"$APP/Prlctl/prlctl.conf"
elif [ "$existing" -ne 3 ]; then
	echo "Only $existing of 3 config files exist under $APP. Make their RPC credentials match, or move them aside, then rerun." >&2
	exit 1
fi

step "4/5 wallet (write the seed on paper; it is shown once)"
if [ -f "$APP/Oyster/mainnet/wallet.db" ]; then
	echo "Wallet already exists, not touching it."
else
	./bin/oyster --create
fi

step "5/5 start pearld + oyster"
mkdir -p "$HOME/pearl-logs"
if pgrep -x pearld >/dev/null; then
	echo "pearld already running"
else
	nohup ./bin/pearld >"$HOME/pearl-logs/pearld.out" 2>&1 &
fi
for _ in $(seq 60); do [ -f "$APP/Pearld/rpc.cert" ] && break; sleep 1; done
if pgrep -x oyster >/dev/null; then
	echo "oyster already running"
else
	nohup ./bin/oyster >"$HOME/pearl-logs/oyster.out" 2>&1 &
fi
sleep 10
pgrep -x pearld >/dev/null || { echo "pearld exited:"; tail -20 "$HOME/pearl-logs/pearld.out"; exit 1; }
pgrep -x oyster >/dev/null || { echo "oyster exited:"; tail -20 "$HOME/pearl-logs/oyster.out"; exit 1; }
./bin/prlctl getblockchaininfo || echo "node RPC not ready yet"
echo "Receive address:"
./bin/prlctl --wallet getnewaddress || echo "wallet not ready yet; rerun later: ./bin/prlctl --wallet getnewaddress"

step "optional components (failures here do not affect the node or wallet)"
failed=()
opt() { local name=$1; shift; echo "-- $name"; "$@" || failed+=("$name"); }
opt "dnsseed + spv" go build ./coredns-dnsseed/... ./spv/...
opt "pearl-blake3" cargo build --release --manifest-path pearl-blake3/Cargo.toml
opt "gateway + py-pearl-mining" uv sync --frozen --package pearl-gateway --package miner-base --no-install-package cuda-bindings --no-install-package cuda-python
opt "desktop wallet" bash -c 'cd apps && pnpm install --frozen-lockfile && pnpm build'
if [ "${#failed[@]}" -gt 0 ]; then echo "Failed: ${failed[*]}"; else echo "All optional components built."; fi
echo "Logs: $HOME/pearl-logs    Stop: pkill -INT -x oyster; pkill -INT -x pearld"

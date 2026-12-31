#!/usr/bin/env bash
set -euo pipefail
DEVICE=/Users/lume/agent/repos/UniXNU-sheng
UNIXNU=/Users/lume/agent/repos/UniXNU
UEFI=/Users/lume/agent/repos/uefi-sheng
IPSW_URL='https://updates.cdn-apple.com/2026FallFCS/6074e110-d48d-40c2-b0e8-b611520941a3/iPad17,1,iPad17,2,iPad17,3,iPad17,4_27.0.1_24A446_Restore.ipsw'
LOG=/Users/lume/agent/repos/UniXNU-sheng/package-ipados27.log

export DEVELOPER_DIR=/Applications/Xcode-27.2.app/Contents/Developer
export UNIXNU_NATIVEMETAL_DIR=/Users/lume/agent/repos/NativeMetal
export NATIVE_METAL_DIR=/Users/lume/agent/repos/NativeMetal
export CLANG_BIN=/Users/lume/agent/repos/uefi-toolchain/
export UNIXNU_UNIQUE_CHIP_ID=00000001
export UNIXNU_LAB_PASSWORD=password
export PATH="$HOME/.cargo/bin:$(brew --prefix bison)/bin:$PATH"

exec > >(tee -a "$LOG") 2>&1
echo "=== resume $(date -u +%Y-%m-%dT%H:%M:%SZ) ==="
echo "FREE_AT_RESUME=$(df -h /Users/lume/agent | tail -1)"
echo "device=$(git -C "$DEVICE" rev-parse HEAD)"
echo "unixnu=$(git -C "$UNIXNU" rev-parse HEAD)"
echo "nativemetal=$(git -C "$UNIXNU_NATIVEMETAL_DIR" rev-parse HEAD)"
echo "uefi=$(git -C "$UEFI" rev-parse HEAD)"

cd "$DEVICE"
# Skip deps/IPSW refetch when resuming with a warm out/ipsw cache and populated feeds.
scripts/package.sh --no-deps --os 27 --page-size 16k --ram all --gpu-backend native \
  --unixnu "$UNIXNU" --uefi "$UEFI" --init-data -- \
  --ipsw "$IPSW_URL"

WORK="$UNIXNU/out/sheng/ipados-27.0.1-24A446/sheng_ipados27"
if [ ! -f "$WORK/userdata/userdata-root.img" ]; then
  echo "=== building userdata-root (not produced by release) ==="
  echo "FREE_BEFORE_USERDATA=$(df -h /Users/lume/agent | tail -1)"
  python3 "$UNIXNU/unixnu" build userdata -D "$DEVICE" --os 27 --ipsw "$IPSW_URL"
fi

echo "FREE_AFTER_BUILD=$(df -h /Users/lume/agent | tail -1)"
echo "=== build finished $(date -u +%Y-%m-%dT%H:%M:%SZ) ==="
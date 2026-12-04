#!/usr/bin/env bash
# Prebuild for the Oniro App Store workflow
# (eclipse-oniro4openharmony/oniro-app-store-actions, input `prebuild`).
#
# The store workflow runs hvigor only. hvigor cannot build the Cangjie module
# without DevEco's Cangjie plugin, so this script builds it first and leaves
# entry/libs/arm64-v8a/libohos_app_cangjie_entry.so for hvigor to pack:
#   1. fetch the Cangjie SDK (pinned by sha256) matching the runtime that
#      OpenHarmony 7.0 devices ship (cjc 1.2.0-alpha.21);
#   2. run hvigor once, for libentry.so and the restool resource id map that
#      the Cangjie code links against and its @r macro reads;
#   3. build the Cangjie module with cjpm and strip its debug info.
#
# Environment (set by the store workflow): ONIRO_CMD_TOOLS_PATH,
# OHOS_BASE_SDK_HOME, OHOS_SDK_API, OHOS_NDK_HOME.
set -euo pipefail

CANGJIE_SDK_URL=https://github.com/frankplus/cangjie-sdk-ohos/releases/download/1.2.0-alpha.21-ohos7.0/cangjie-sdk-1.2.0-alpha.21-ohos7.0-linux-x64.tar.xz
CANGJIE_SDK_SHA256=2b11208df2387b024d127f80c41ab903bf72dab704f75c87bf69de7c2765670c

APP=$(cd "$(dirname "$0")/.." && pwd)
TOOLS=${ONIRO_CMD_TOOLS_PATH:?}/bin
WORK=${RUNNER_TEMP:-${TMPDIR:-/tmp}}/cangjie
: "${OHOS_NDK_HOME:?}"

if [ ! -x "$WORK/cangjie-sdk/build-tools/bin/cjc" ]; then
  mkdir -p "$WORK"
  archive=$WORK/cangjie-sdk.tar.xz
  curl -fsSL --retry 5 --retry-all-errors --connect-timeout 30 -o "$archive" "$CANGJIE_SDK_URL"
  echo "$CANGJIE_SDK_SHA256  $archive" | sha256sum -c -
  tar -xJf "$archive" -C "$WORK"
  rm -f "$archive"
fi
export CANGJIE_SDK=$WORK/cangjie-sdk
"$CANGJIE_SDK/build-tools/bin/cjc" --version

cd "$APP"
"$TOOLS/ohpm" install --all
"$TOOLS/hvigorw" assembleHap --mode module -p product=default -p module=entry@default --no-daemon

# Telegram API credentials, from the workflow's prebuild-secrets (repository
# secret ONIRO_PREBUILD_SECRETS: TELEGRAM_API_ID=... and TELEGRAM_API_HASH=...
# lines). They never enter the repository. Without them (pull requests from
# forks, local builds) the app builds but cannot log in.
config=entry/src/main/cangjie/core/mtproto/MTProtoConfig.cj
if [ -n "${TELEGRAM_API_ID:-}${TELEGRAM_API_HASH:-}" ]; then
  if [[ ! "${TELEGRAM_API_ID:-}" =~ ^[1-9][0-9]{0,9}$ ]] || [[ ! "${TELEGRAM_API_HASH:-}" =~ ^[0-9a-f]{32}$ ]]; then
    echo "TELEGRAM_API_ID must be a number and TELEGRAM_API_HASH 32 hex digits" >&2
    exit 1
  fi
  sed -i -e "s/^\(    public static let PROD_API_ID: Int64 = \)0\$/\1$TELEGRAM_API_ID/" \
         -e "s/^\(    public static let PROD_API_HASH: String = \)\"\"\$/\1\"$TELEGRAM_API_HASH\"/" "$config"
  if [ "$(grep -c -e "PROD_API_ID: Int64 = $TELEGRAM_API_ID\$" -e "PROD_API_HASH: String = \"$TELEGRAM_API_HASH\"\$" "$config")" != 2 ]; then
    echo "could not set the credentials in $config" >&2
    exit 1
  fi
  echo "Telegram API credentials set"
else
  echo "::warning::No Telegram API credentials (TELEGRAM_API_ID/TELEGRAM_API_HASH): the app will not be able to log in"
fi

export OHOS_SYS_ID_DEFINED=$OHOS_NDK_HOME/../toolchains/id_defined.json
bash scripts/oniro-build-cangjie.sh

so=entry/libs/arm64-v8a/libohos_app_cangjie_entry.so
"$OHOS_NDK_HOME/llvm/bin/llvm-strip" --strip-debug "$so"
ls -l "$so"

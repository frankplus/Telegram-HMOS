#!/usr/bin/env bash
# Build Telegram-HMOS's Cangjie module (libohos_app_cangjie_entry.so) without
# the DevEco Cangjie Hvigor plugin, using the Cangjie SDK built from the
# OpenHarmony 7.0 tree (cjc 1.2.0-alpha.21 = the device's runtime).
#
# Needs a previous hvigor pass (C++ libs + restool id map), then copies the
# result into entry/libs/arm64-v8a so the next hvigor pass packs it.
set -euo pipefail

HERE=$(cd "$(dirname "$0")/../.." && pwd)
APP=${APP:-$HERE/Telegram-HMOS}
CJ=${CJ:-$HERE/cangjie-sdk-oh7.0}
NATIVE=${NATIVE:-/home/mrfrank/setup-ohos-sdk/linux/26/native}
SYS_IDS=${SYS_IDS:-$HOME/command-line-tools-26/sdk/default/openharmony/toolchains/id_defined.json}
ENTRY=$APP/entry
API=$CJ/api/lib/linux_ohos_aarch64_cjnative

# Compiler, cjpm and the host runtime the macros run on.
export CANGJIE_HOME=$CJ/build-tools
export PATH=$CANGJIE_HOME/bin:$CANGJIE_HOME/tools/bin:$PATH
export LD_LIBRARY_PATH=$CANGJIE_HOME/runtime/lib/linux_x86_64_cjnative:$CANGJIE_HOME/tools/lib:$CJ/api/macro/ohos${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}

# Variables the project's cjpm.toml expects from the Hvigor plugin.
export DEVECO_CANGJIE_HOME=$CJ
export DEVECO_OH_NATIVE_HOME=$NATIVE
export AARCH64_LIBS=$API/ohos
export AARCH64_KIT_LIBS=$API/kit
export AARCH64_MACRO_LIBS=$CJ/api/macro/ohos
export COMPILE_CONDITION_ENTRY='oniro_build=manual'

# Inputs of the @r / @rawfile resource macros (ohos.arkui.state_macro_manage).
export bundleName=$(sed -n 's/.*"bundleName": *"\([^"]*\)".*/\1/p' "$APP/AppScope/app.json5")
export moduleName=entry
export moduleType=entry
export idDefined=$ENTRY/build/default/intermediates/res/default/ids_map/id_defined.json
export ohosSysIdDefined=$SYS_IDS
export hosSysIdDefined=
export rawfileRes=$ENTRY/src/main/resources/rawfile

# The @Interop macro scans these source roots and writes an
# ark_interop_helper.cj (getLibName) into each package that uses it.
export CJ_LSP_INTEROP_PATH=$ENTRY/src/main/cangjie

for f in "$idDefined" "$ENTRY/build/default/intermediates/cmake/default/obj/arm64-v8a/libentry.so"; do
  [ -e "$f" ] || { echo "missing $f: run hvigor assembleHap once first" >&2; exit 1; }
done

cd "$ENTRY"
cjpm build --target aarch64-linux-ohos ${CJPM_ARGS:-}

out=$(find target -path '*aarch64-linux-ohos*' -name 'libohos_app_cangjie_entry.so' | head -1)
[ -n "$out" ] || { echo "no libohos_app_cangjie_entry.so under $ENTRY/target" >&2; exit 1; }
cp -v "$out" "$ENTRY/libs/arm64-v8a/"

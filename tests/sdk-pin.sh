#!/bin/sh
# Verify the explicitly supported local SDK inputs before loading native code.
set -eu
sdk=$1
check() {
  actual=$(sha256sum "$2") || exit 1
  [ "${actual%% *}" = "$1" ] || { echo "SDK identity mismatch: $2" >&2; exit 1; }
}
check 862dcb600e426104fcd740714a1d274a63bebe932f818243975cdb433ddb8f1c "$sdk/lib/libjinn.so"
check 2a238af95b8b3f161a530a19a91bda8e6f6a73409d961e44e33e190688b0f33a "$sdk/include/jinn.h"
check c3e155f0dc348d0ad8ecdef175a21bbc8754f3f0ef089e9e9ef72eb58a7d548a "$sdk/include/jinn_rt.h"
check 408c4b4a57a807d8d71c7a748f1db8c70884206fc3c1894f0b54b6f9619c294a "$sdk/include/jinn_sdk.h"
echo 'SDK pinned inputs: pass'

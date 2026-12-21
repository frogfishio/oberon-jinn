#!/bin/sh
# Verify the released Linux SDK and every generator resource before use.
set -eu
sdk=$1
case "$sdk" in /*) ;; *) echo 'absolute SDK path required' >&2; exit 2;; esac
check() {
  actual=$(sha256sum "$2") || exit 1
  [ "${actual%% *}" = "$1" ] || { echo "SDK identity mismatch: $2" >&2; exit 1; }
}
check 04b82a3a95c66b1411d36b2f9b41bad4ace88e36bc00ed2e6df93e357d9adcde "$sdk/../bin/jinnc"
check 99f38d5c5202d2d680e1ba4a9e3bc7d292544508b3304be5a0da4ee4cd0e6904 "$sdk/../manifests/sdk.json"
check 9539db8ce23db470e6c64f236281c39c069a32c5f808deb658af0d873510e752 "$sdk/lib/libjinn.so"
check 2e25a0d069f94af962196d54eb0e7ae4c917a82f4e7f17d1b69e1eb7090fe78e "$sdk/lib/libjinn.a"
check 2a238af95b8b3f161a530a19a91bda8e6f6a73409d961e44e33e190688b0f33a "$sdk/include/jinn.h"
check c3e155f0dc348d0ad8ecdef175a21bbc8754f3f0ef089e9e9ef72eb58a7d548a "$sdk/include/jinn_rt.h"
check a949bc83c44ff9d63fe07230cb3568d5e396494ff94063086767de7d6854a0c7 "$sdk/include/jinn_sdk.h"
check b38cb8af2baa1369d9fa6296bfaf19c92896f828e0841fb38dad7ae7e8be6025 "$sdk/include/jinn_kit_tree.h"
check 6d72458c7495c4621544e8ea0048b4c98161605ea9709efa0647806a5ab93ea1 "$sdk/share/jinn/resources.json"
python3 - "$sdk/share/jinn" <<'PY'
import hashlib, json, pathlib, sys
root = pathlib.Path(sys.argv[1])
manifest = json.loads((root / 'resources.json').read_bytes())
expected = {}
for item in manifest['files']:
    path = pathlib.PurePosixPath(item['path'])
    if path.is_absolute() or '..' in path.parts or str(path) in expected:
        raise SystemExit('invalid SDK resource path')
    expected[str(path)] = item['sha256']
actual = {p.relative_to(root).as_posix() for p in root.rglob('*') if p.is_file()}
if actual != set(expected) | {'resources.json'}:
    raise SystemExit('SDK resource file set mismatch')
for name, digest in expected.items():
    path = root / name
    if path.is_symlink() or hashlib.sha256(path.read_bytes()).hexdigest() != digest:
        raise SystemExit('SDK resource identity mismatch: ' + name)
print('SDK 1.0.0 identity and resources: pass')
PY

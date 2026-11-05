#!/bin/bash
# Native macOS (arm64) equivalent of bundle_default.sh: Rosetta-run clang in the linux/amd64 container kept segfaulting.
# Assumes deps/ already downloaded and patched (download-deps.sh + patch.sh); fetches the macOS SDK/NDK if missing.
# The jars are libmpv.so + the unchanged libmediakitandroidhelper.so, taken from the previous release jars (no Gradle).
set -euo pipefail
W="$(cd "$(dirname "$0")" && pwd)"; cd "$W/../buildscripts"
TC=/Volumes/SSD2TB-Samsung/Projects/libmpv-darwin-build/watchtranslate/tc
mkdir -p "$W/shim" && printf '#!/bin/sh\nexec "$@"\n' > "$W/shim/sudo" && chmod +x "$W/shim/sudo"   # scripts call sudo; no root needed here
export PATH="$W/shim:$TC/venv/bin:$TC/nasm/bin:/opt/homebrew/bin:$PATH"
export TRAVIS=1   # skip brew installs inside download-sdk.sh
[ -d sdk/android-sdk-mac/ndk ] || ./include/download-sdk.sh
cp flavors/default.sh scripts/ffmpeg.sh
./build.sh --clean
NDK=sdk/android-sdk-mac/ndk/25.2.9519653/toolchains/llvm/prebuilt/darwin-x86_64/bin
OUT="$PWD/artifacts/default"; rm -rf "$OUT" "$W/jar"; mkdir -p "$OUT" "$W/jar"
for a in arm64-v8a armeabi-v7a x86 x86_64; do
  $NDK/llvm-strip --strip-all prefix/$a/usr/local/lib/libmpv.so
  (cd "$W/jar" && gh release download wt-v1.1.7-fmp4seek.1 -R watchtranslate/libmpv-android-video-build -p "default-$a.jar" -O prev-$a.jar \
     && mkdir -p $a && unzip -q -o prev-$a.jar "lib/$a/libmediakitandroidhelper.so" -d $a)
  cp prefix/$a/usr/local/lib/libmpv.so "$W/jar/$a/lib/$a/"
  (cd "$W/jar/$a" && zip -q -X -r "$OUT/default-$a.jar" lib)
done
cd "$OUT" && shasum -a 256 *.jar && ls -la

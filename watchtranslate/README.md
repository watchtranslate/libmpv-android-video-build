# WatchTranslate build (`wt-v1.1.7-fulldec.1`)

Upstream v1.1.7 + `patches/ffmpeg/mov_reset_fragments_on_pos_reset.patch` (fMP4 HLS seek, release `wt-v1.1.7-fmp4seek.1`)
+ **all FFmpeg decoders, demuxers and parsers** in `flavors/default.sh` (WatchTranslate decision 0125; still LGPL:
`--disable-gpl --disable-nonfree`). Jar names stay `default-*.jar`.

GitHub Actions has no quota, so it is built locally on an arm64 Mac:

    # once: deps/ + patches (Linux container is fine for this step; the compiler must not run under Rosetta — clang segfaulted)
    docker build -t wt-libmpv-android watchtranslate && docker run --rm --platform linux/amd64 -v "$PWD":/src wt-libmpv-android bash -c './include/download-deps.sh && ./patch.sh'
    # build natively (NDK r25c macOS toolchain is universal); jars land in buildscripts/artifacts/default
    brew install gnu-sed coreutils autoconf automake pkg-config wget libtool
    bash watchtranslate/bundle-mac.sh

`bundle-mac.sh` reuses the unchanged `libmediakitandroidhelper.so` from the previous release jars instead of running Gradle.
`include/path.sh` now picks the NDK of the host OS (`android-sdk-$os`).

#!/bin/sh
# 需要：JDK 17、Android SDK（build-tools 34.0.0、platform android-34）、Xposed API jar（api-82.jar）
# 用法：XPOSED_API=/path/to/api-82.jar ./build.sh
set -e
cd "$(dirname "$0")"
: "${ANDROID_HOME:=/opt/android-sdk}"
: "${XPOSED_API:=$HOME/api-82.jar}"
JAVA_HOME="${JAVA_HOME:-/usr/lib/jvm/java-17-openjdk-arm64}"
export JAVA_HOME
export PATH="$JAVA_HOME/bin:$PATH"
BT="$ANDROID_HOME/build-tools/34.0.0"
AJ="$ANDROID_HOME/platforms/android-34/android.jar"
SRC=app/src/main
OUT=build
rm -rf "$OUT"; mkdir -p "$OUT/classes" "$OUT/gen" "$OUT/dex"
aapt package -f -m -J "$OUT/gen" -M "$SRC/AndroidManifest.xml" -S "$SRC/res" -A "$SRC/assets" -I "$AJ"
javac --release 8 -nowarn -cp "$AJ:$XPOSED_API" -d "$OUT/classes" \
  $(find "$SRC/java" "$OUT/gen" -name '*.java')
java -cp "$BT/lib/d8.jar" com.android.tools.r8.D8 --release --min-api 26 --lib "$AJ" \
  --output "$OUT/dex" $(find "$OUT/classes" -name '*.class')
aapt package -f -M "$SRC/AndroidManifest.xml" -S "$SRC/res" -A "$SRC/assets" -I "$AJ" -F "$OUT/base.apk"
(cd "$OUT/dex" && aapt add ../base.apk classes.dex)
zipalign -f 4 "$OUT/base.apk" "$OUT/aligned.apk"
[ -f debug.keystore ] || cp "${DEBUG_KEYSTORE:-/root/workspace/wxloc/debug.keystore}" . 2>/dev/null
apksigner sign --ks debug.keystore --ks-pass pass:android --key-pass pass:android \
  --out "$OUT/incallfreeform.apk" "$OUT/aligned.apk"
echo "built: $OUT/incallfreeform.apk"

#!/usr/bin/env bash
# Run by GitHub Actions: builds, signs and verifies EiPL-Scorer.apk
set -euo pipefail
RUN="${1:-1}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
KS="$ROOT/android/eipl-release.keystore"; PASS="EiPL2026scorer"
# 1. permanent signing key (created once, then reused so updates keep data)
if [ ! -f "$KS" ]; then
  keytool -genkeypair -keystore "$KS" -storetype PKCS12 -alias eipl -keyalg RSA -keysize 2048 -validity 12000 \
    -storepass "$PASS" -keypass "$PASS" -dname "CN=EiPL Scorer, O=EiPL Ahmedabad, L=Ahmedabad, C=IN"
  cd "$ROOT"
  git config user.name "eipl-build-bot"; git config user.email "actions@users.noreply.github.com"
  git add android/eipl-release.keystore
  git commit -m "Add permanent APK signing key [skip ci]"
  git push   # if this fails the run fails, so no APK is ever released with an unsaved key
fi
# 2. native project
bash "$ROOT/android/prepare.sh" "$RUN" "1.0.$RUN"
# 3. compile
cd "$ROOT/android/android" && ./gradlew assembleRelease --no-daemon
# 4. sign + verify
BT="$ANDROID_HOME/build-tools/$(ls "$ANDROID_HOME/build-tools" | sort -V | tail -1)"
cd "$ROOT"
"$BT/zipalign" -p -f 4 android/android/app/build/outputs/apk/release/app-release-unsigned.apk aligned.apk
"$BT/apksigner" sign --ks "$KS" --ks-key-alias eipl --ks-pass "pass:$PASS" --key-pass "pass:$PASS" --out EiPL-Scorer.apk aligned.apk
"$BT/apksigner" verify --verbose --print-certs EiPL-Scorer.apk
"$BT/aapt2" dump badging EiPL-Scorer.apk | grep -E "^package|sdkVersion|targetSdkVersion|application-label:" || true
ls -la EiPL-Scorer.apk

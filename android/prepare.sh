#!/usr/bin/env bash
# Builds the native Android project from the web app. Usage: prepare.sh <versionCode> <versionName>
set -euo pipefail
cd "$(dirname "$0")"
VC="${1:-1}"; VN="${2:-1.0.$VC}"
rm -rf www android-project && mkdir -p www
cp ../index.html ../manifest.json ../icon-192.png ../icon-512.png www/
npm install --no-audit --no-fund
rm -rf android && npx cap add android
node make-res.js
sed -i "s/versionCode 1/versionCode $VC/; s/versionName \"1.0\"/versionName \"$VN\"/" android/app/build.gradle
# show a version inside the app
sed -i "s/const APP_VERSION='[^']*'/const APP_VERSION='$VN'/" www/index.html
npx cap sync android
grep -n "applicationId\|versionCode\|versionName" android/app/build.gradle

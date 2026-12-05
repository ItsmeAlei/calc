#!/bin/bash
# Builds an UNSIGNED Calculator.ipa (Sideloadly signs it with your Apple ID).
# Requires macOS + Xcode + XcodeGen (brew install xcodegen).
set -e
xcodegen generate
xcodebuild -project Calculator.xcodeproj -scheme Calculator -configuration Release \
  -sdk iphoneos -derivedDataPath build \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY="" clean build
rm -rf Payload Calculator.ipa
mkdir Payload
cp -R build/Build/Products/Release-iphoneos/Calculator.app Payload/
zip -qry Calculator.ipa Payload
echo "Done: Calculator.ipa"

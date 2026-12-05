# Calculator (SwiftUI) → Sideloadly

## Option A: No Mac (GitHub builds it for free)
1. Create a new GitHub repo and upload everything in this folder (keep the .github folder).
2. Open the repo's Actions tab, run "Build IPA" (it also runs on every push).
3. When it finishes, download the "Calculator-ipa" artifact, unzip it to get Calculator.ipa.

## Option B: On a Mac with Xcode
    brew install xcodegen
    ./build.sh
This creates Calculator.ipa.

## Install
Open Sideloadly, plug in your iPhone, drag in Calculator.ipa, enter your Apple ID, click Start.
Then on the iPhone: Settings > General > VPN & Device Management > trust your Apple ID.
With a free Apple ID the app expires after 7 days; re-run Sideloadly to refresh it.

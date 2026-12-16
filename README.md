# MBQuickDemoiOSClient

After cloning, run `xcodegen generate` (or `./setup.sh`) to materialise the
Xcode project — it is not committed.

See [CLAUDE.md](CLAUDE.md) / [AGENT.md](AGENT.md) for project context, and
[docs/bootstrap.md](docs/bootstrap.md) for the full specification.

## What this is

The customer-facing iOS client of Acme Bank's Mobile Sign-In & Accounts
Overview demo slice (native SwiftUI, two screens: Login and Landing — see
`docs/bootstrap.md`). This PR ships the app scaffold: the XcodeGen project,
a configurable base URL, and the fixed colour palette. The Login/Landing
screens and networking layer are future work.

## Run locally

```sh
./setup.sh
```

or manually:

```sh
brew install xcodegen
xcodegen generate
open MBQuickDemoiOSClient.xcodeproj
```

Run the app from Xcode (⌘R). It launches to a single screen showing
"MBQuickDemoiOSClient".

## Configuring the base URL

The app never hardcodes a host — `API_BASE_URL` is a build setting, read
from `Info.plist` at runtime, and defaults to `http://localhost:3000` for
local development against the mock backend.

To point the app at a different host (e.g. a hosted copy for a demo),
either run `setup.sh` with the env var set:

```sh
API_BASE_URL=https://acme-demo.example.com ./setup.sh
```

or hand-edit the gitignored `Config/Secrets.local.xcconfig` yourself and
re-run `xcodegen generate`. Either way, no source file changes — the
default lives in the committed `Config/Secrets.example.xcconfig`, and any
value in `Config/Secrets.local.xcconfig` overrides it.

## Run tests

In Xcode: Product → Test (⌘U), or:

```sh
xcodebuild test -project MBQuickDemoiOSClient.xcodeproj \
  -scheme MBQuickDemoiOSClient \
  -destination 'platform=iOS Simulator,name=iPhone 15'
```

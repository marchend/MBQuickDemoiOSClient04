# MBQuickDemoiOSClient

After cloning, run `xcodegen generate` (or `./setup.sh`) to materialise the
Xcode project — it is not committed.

See [CLAUDE.md](CLAUDE.md) / [AGENT.md](AGENT.md) for project context, and
[docs/bootstrap.md](docs/bootstrap.md) for the full specification.

## What this is

The customer-facing iOS client of Acme Bank's Mobile Sign-In & Accounts
Overview demo slice (native SwiftUI, two screens: Login and Landing — see
`docs/bootstrap.md`). This PR ships only the runnable Hello-World shell;
the Login/Landing screens and networking layer are future work.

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

## Run tests

In Xcode: Product → Test (⌘U), or:

```sh
xcodebuild test -project MBQuickDemoiOSClient.xcodeproj \
  -scheme MBQuickDemoiOSClient \
  -destination 'platform=iOS Simulator,name=iPhone 15'
```

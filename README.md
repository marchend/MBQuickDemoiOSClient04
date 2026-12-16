# MBQuickDemoiOSClient

After cloning, run `xcodegen generate` (or `./setup.sh`) to materialise the
Xcode project — it is not committed.

See [CLAUDE.md](CLAUDE.md) / [AGENT.md](AGENT.md) for project context, and
[docs/bootstrap.md](docs/bootstrap.md) for the full specification.

## What this is

The customer-facing iOS client of Acme Bank's Mobile Sign-In & Accounts
Overview demo slice (native SwiftUI, two screens: Login and Landing — see
`docs/bootstrap.md`). It currently ships the app scaffold (XcodeGen
project, configurable base URL, fixed colour palette), the networking and
session layers, and the **Login screen** — its layout and field states.
Wiring Login to `POST /api/login` and the Landing screen are future work.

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

Run the app from Xcode (⌘R). It launches straight to the Landing screen
(static fixture data — no network call yet, no Log Out action yet). The
Login screen exists — the drawn browser-chrome strip, the Acme hexagon,
the username and password fields, the square "Keep me signed in" checkbox
and the `Sign in` button, which stays inert, and says why, until both
fields have content — but `ContentView` still shows Landing directly,
since Login isn't wired to `POST /api/login` yet and the real Login ↔
Landing swap is a follow-on story.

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

## Generated contract types

The wire types (`Account`, `Customer`, `HomeResponse`, `LoginRequest`,
`LoginResponse`, `ModelErrorResponse`, `Transaction`) are generated from
`contracts/acme-mock-backend-login-v1.openapi.yaml` into
`Generated/acme-mock-backend-login-v1/`, compiled into the app target by
`project.yml`. That tree is authoritative: never hand-edit it, and never
add a parallel hand-rolled Codable for a type it already defines.

That codegen run emitted only the `Models/` directory and not the client
runtime (`Infrastructure/`), so the `JSONEncodable` protocol the generated
models declare conformance to has no definition in-tree and they would not
compile on their own. `Sources/Models/JSONEncodableSupport.swift` is a
shim supplying only that missing runtime piece, deliberately placed
outside `Generated/` rather than patched into it. **Re-running the
generator with the runtime templates included makes that file deletable** —
delete it at that point rather than keeping two definitions of the
protocol.

## Run tests

In Xcode: Product → Test (⌘U), or:

```sh
xcodebuild test -project MBQuickDemoiOSClient.xcodeproj \
  -scheme MBQuickDemoiOSClient \
  -destination 'platform=iOS Simulator,name=iPhone 15'
```

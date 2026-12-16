# Bootstrap Plan — MBQuickDemoiOSClient

## In scope (this PR)

A runnable "Hello World" native iOS shell that proves the XcodeGen + SwiftUI +
XCTest toolchain works end to end. It is NOT the Login/Landing demo app —
that's future work.

**Tech-stack decisions (from docs/bootstrap.md):**
- Language/runtime: Swift 5.9+, iOS 16+ deployment target, iPhone/portrait only
- Framework: SwiftUI, MVVM (view + `ObservableObject` view model on `@MainActor`)
- Project generation: checked-in XcodeGen `project.yml`; `.xcodeproj` NOT committed
- Test framework: XCTest (unit tests only, no UI tests)
- Zero third-party packages
- Networking: `URLSession` + async/await (to be wired in a future PR)

**Directory structure (this PR only):**
```
project.yml
setup.sh
.gitignore
Sources/
  App/
    MBQuickDemoApp.swift          # @main SwiftUI entry point
    ContentView.swift             # single placeholder screen showing project name
  Resources/
    Assets.xcassets/
      Contents.json
      AppIcon.appiconset/Contents.json
  MBQuickDemoiOSClient.entitlements
  PrivacyInfo.xcprivacy
Tests/
  MBQuickDemoiOSClientTests.swift # one trivial test: ContentView initializes
docs/
  bootstrap.md
bootstrap_plan.md
README.md
CLAUDE.md
AGENT.md
.github/workflows/ci.yml          # xcodegen + build (lint/test wiring only)
```

**How to run locally:**
1. `./setup.sh` (installs XcodeGen if missing, runs `xcodegen generate`, opens the project)
2. Or manually: `brew install xcodegen && xcodegen generate`, then open
   `MBQuickDemoiOSClient.xcodeproj` and Run.

**How to run tests:**
- Xcode: Product → Test (⌘U), or `xcodebuild test -scheme MBQuickDemoiOSClient`.

**Definition of Hello World:**
App launches to a single SwiftUI screen showing the text
"MBQuickDemoiOSClient" centered on screen. One XCTest proves the test
target compiles and links against the app module by instantiating
`ContentView`.

## Out of scope — deferred to future work

- Login screen styled to resemble a hosted Okta page (drawn decoration, no
  real Okta/OIDC/SSO) — future PR
- Landing screen (four accounts, five recent transactions) — future PR
- `BankService` protocol + `URLSessionBankService` real HTTP networking
  against `POST /api/login` and `GET /api/home` — future PR
- In-memory `Session` model (token, customerId, firstName) — future PR
- Design system: Palette, AcmeHexagon, OktaMark, BrowserChromeStrip — future PR
- Base-URL configuration plumbing, plain-HTTP localhost ATS exception — future PR
- Date-only `postedDate` decoding, signed-minus money formatting — future PR
- "Keep me signed in" visual toggle, logout (client-side token discard) — future PR
- Real-backend-driven screenshot evidence workflow (§7/§8.4 demo gate) — future PR
- Sign-up, password reset, profile editing, second customer — explicitly deferred by spec
- Account/transaction detail, transfers, payments, pull-to-refresh, search,
  notifications, pagination — explicitly deferred by spec
- Dark mode, iPad, landscape, accessibility audit, localisation — explicitly deferred by spec

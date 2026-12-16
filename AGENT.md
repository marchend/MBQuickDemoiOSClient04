# MBQuickDemoiOSClient

## Overview

The customer-facing iOS half of Acme Bank's Mobile Sign-In & Accounts
Overview demo slice: a native SwiftUI iPhone app with two screens — Login
(styled to resemble, but never integrating with, a hosted Okta page) and
Landing (four accounts, five recent transactions). Authenticates against a
real HTTP mock backend (`MBQuickDemoMockBackend`), never a real identity
provider. Full spec: `docs/bootstrap.md`.

## Tech stack

- Swift 5.9+, SwiftUI, iOS 16+ deployment target, iPhone/portrait only
- MVVM: view + `ObservableObject` view model on `@MainActor`
- `URLSession` + async/await, zero third-party packages
- XcodeGen-generated Xcode project (`project.yml` checked in; `.xcodeproj` is not)
- XCTest (unit tests only, no UI tests)

## Run locally

```sh
./setup.sh
```
or manually: `brew install xcodegen && xcodegen generate`, then open
`MBQuickDemoiOSClient.xcodeproj` in Xcode and Run (⌘R).

## Run tests

Xcode: Product → Test (⌘U), or:
```sh
xcodebuild test -project MBQuickDemoiOSClient.xcodeproj \
  -scheme MBQuickDemoiOSClient \
  -destination 'platform=iOS Simulator,name=iPhone 15'
```

## Directory structure

```
project.yml                 # XcodeGen project spec
setup.sh                    # one-shot materialise + open in Xcode
Sources/
  App/                       MBQuickDemoApp.swift, ContentView.swift  (implemented in this PR)
  Resources/Assets.xcassets  app icon stub                            (implemented in this PR)
  MBQuickDemoiOSClient.entitlements, PrivacyInfo.xcprivacy             (implemented in this PR)
  DesignSystem/              Palette, AcmeHexagon, OktaMark, BrowserChromeStrip (deferred)
  Networking/                BankService protocol, URLSessionBankService, Models (deferred)
  Session/                   in-memory Session (token, customerId, firstName)  (deferred)
  Features/Login/            LoginView, LoginViewModel                         (deferred)
  Features/Landing/          LandingView, LandingViewModel                     (deferred)
Tests/                       MBQuickDemoiOSClientTests.swift (implemented in this PR)
```

## Planned architecture (from docs/bootstrap.md)

- Root view swaps Login <-> Landing, no navigation stack (deferred — future PR)
- Login screen: drawn Okta-page-style decoration (browser chrome strip,
  padlock, "acmebank.okta.com" label) — pixels only, not a WKWebView, not a
  real IdP (deferred — future PR)
- `POST /api/login` and `GET /api/home` against the real mock backend via
  `BankService` protocol + `URLSessionBankService` (deferred — future PR)
- In-memory `Session` (token, customerId, firstName); "Keep me signed in"
  is a visual toggle only; logout discards the token client-side, no
  logout endpoint (deferred — future PR)
- Design system: fixed Palette (navy/white/greys only, money never
  colored), AcmeHexagon, OktaMark, BrowserChromeStrip (deferred — future PR)
- Base URL read from configuration, never a source literal; plain-HTTP
  localhost allowed via ATS exception (deferred — future PR)
- Decoding: `postedDate` as date-only `yyyy-MM-dd`; money with true minus
  sign (−), explicit +/− on transaction amounts (deferred — future PR)
- Hello-World entry point + one compile/link smoke test (implemented in this PR)

## Deferred work

- Login screen (Okta-styled decoration) and Landing screen
- `BankService` networking layer against the real mock backend
- In-memory `Session` model
- Design system components (Palette, AcmeHexagon, OktaMark, BrowserChromeStrip)
- Base-URL configuration plumbing, ATS plain-HTTP exception
- Date-only / signed-money decoding and formatting
- Logout flow, "Keep me signed in" visual toggle
- Real-backend screenshot evidence workflow (§7/§8.4 demo gate)
- Sign-up, password reset, profile editing, second customer
- Account/transaction detail, transfers, payments, pull-to-refresh, search,
  notifications, pagination
- Dark mode, iPad, landscape, accessibility audit, localisation
- Tab bar, navigation stack, UI tests, any third-party package

## Git Workflow

> **Default PR target branch: `develop`.** Every feature/refactor/docs PR
> opens against `develop`. PRs are only opened against `qa`, `uat`, or
> `main` for explicit promotion PRs.

**Branch model (`develop` → `qa` → `uat` → `main`):**

| Branch  | Role                                 | Receives PRs from              | Promotes to |
|---------|--------------------------------------|---------------------------------|-------------|
| develop | Default integration branch           | feature branches               | qa          |
| qa      | First quality gate                   | develop (promotion PR)         | uat         |
| uat     | Pre-prod acceptance                  | qa (promotion PR)              | main        |
| main    | Production / release tags            | uat (promotion PR)             | tagged only |

All feature PRs MUST target `develop`. Never open a feature PR against
`qa`, `uat`, or `main`. Promotions happen via dedicated promotion PRs.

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

Base URL is read from config, not a source literal — see README →
"Configuring the base URL" to point the app at a different host.

## Run tests

Xcode: Product → Test (⌘U), or:
```sh
xcodebuild test -project MBQuickDemoiOSClient.xcodeproj \
  -scheme MBQuickDemoiOSClient \
  -destination 'platform=iOS Simulator,name=iPhone 15'
```

## Directory structure

```
project.yml                 # XcodeGen project spec (info:/configFiles: wired to Config/)
setup.sh                    # materialise + API_BASE_URL override + open in Xcode
Config/
  Info.plist                 $(API_BASE_URL) key, localhost ATS exception, portrait-only
  Secrets.example.xcconfig    committed default API_BASE_URL; #include?s local override
  Secrets.local.xcconfig      gitignored — real/override API_BASE_URL (not committed)
Sources/
  App/                       AcmeBankApp.swift, ContentView.swift  (implemented in this PR)
  Resources/Assets.xcassets  app icon stub                            (implemented in this PR)
  MBQuickDemoiOSClient.entitlements, PrivacyInfo.xcprivacy             (implemented in this PR)
  DesignSystem/              Palette.swift — 8 explicit colour tokens; AcmeHexagon.swift,
                             OktaMark.swift, BrowserChromeStrip.swift — reusable, size-
                             parameterized, pure-vector brand components (implemented)
  Models/                    LoginModels.swift, HomeModels.swift (date-only decoding),
                             JSONEncodableSupport.swift, AccountType.swift (AccountType =
                             Account.ModelType + displayName), CustomerDisplay.swift
                             (Customer fullName/initials/oktaPillText) — see Generated/
                             below (implemented)
  Formatting/                CurrencyFormatting.swift (true minus sign, explicit +/−,
                             masked account numbers, credit "available" line, sign-
                             independent moneyTextColor), DateFormatting.swift (UTC-pinned
                             date-only display)                                (implemented)
  Networking/                BankService protocol, URLSessionBankService        (implemented)
  Session/                   SessionStore — in-memory token/customerId/firstName (implemented)
  Features/Login/            LoginView, LoginViewModel                         (deferred)
  Features/Landing/          LandingView, LandingViewModel, BrandBarView, SignedInCardView,
                             AccountsSectionView, RecentTransactionsSectionView,
                             LogOutBarView — static fixture-backed screen, no networking,
                             no Log Out action yet                             (implemented)
Tests/                       MBQuickDemoiOSClientTests.swift, PaletteTests.swift,
                             ModelDecodingTests.swift, BankServiceTests.swift,
                             SessionStoreTests.swift, AccountTypeTests.swift,
                             CurrencyFormattingTests.swift, DateFormattingTests.swift,
                             LandingViewModelFixtureTests.swift,
                             LandingScreenStructureTests.swift                  (implemented)
Generated/acme-mock-backend-login-v1/
                             Authoritative generated contract types (Account, Customer,
                             HomeResponse, LoginRequest, LoginResponse, ModelErrorResponse,
                             Transaction) — agent-immutable, compiled in via project.yml
```

## Planned architecture (from docs/bootstrap.md)

- Root view swaps Login <-> Landing, no navigation stack (deferred — future PR)
- Login screen: drawn Okta-page-style decoration (browser chrome strip,
  padlock, "acmebank.okta.com" label) — pixels only, not a WKWebView, not a
  real IdP (deferred — future PR)
- `POST /api/login` and `GET /api/home` against the real mock backend via
  `BankService` protocol + `URLSessionBankService` (implemented); wiring
  the screens to call them is still future work
- In-memory `SessionStore` (token, customerId, firstName); "Keep me signed
  in" is a visual toggle only; logout discards the token client-side, no
  logout endpoint (store implemented; screens deferred — future PR)
- Design system: fixed Palette (navy/white/greys only, money never
  colored) — 8 explicit tokens; AcmeHexagon, OktaMark, BrowserChromeStrip
  — reusable, size-parameterized, pure-vector components, no image assets
  (implemented); wiring them into the Login/Landing screens is still
  future work
- Base URL read from configuration via `Config/*.xcconfig`, never a source
  literal; plain-HTTP localhost allowed via a scoped ATS exception
  (implemented)
- Decoding: `postedDate` as date-only `yyyy-MM-dd` via `BankJSONCoding`
  (implemented); signed-money display formatting (true minus sign,
  explicit +/−, never colored by sign) is implemented in
  `CurrencyFormatting`/`DateFormatting` and used throughout the Landing
  screen
- Landing screen renders from a static fixture (`HomeResponse.landingFixture`)
  via `LandingViewModel` — no network call, no Log Out action yet
  (implemented). `ContentView` presents it directly, since the Login
  screen doesn't exist yet — replaced once Login and the real Login ↔
  Landing swap land
- Hello-World entry point + one compile/link smoke test (implemented)

## Deferred work

- Login screen (Okta-styled decoration), the real Login ↔ Landing root
  swap, and wiring the Landing screen to `BankService`/`SessionStore`
  (live `GET /api/home` fetch, Log Out action)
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

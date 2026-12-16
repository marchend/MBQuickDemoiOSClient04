# Bootstrap — MBQuickDemoiOSClient

## What this is

The customer-facing half of Acme Bank's Mobile Sign-In & Accounts Overview demo slice: a native SwiftUI iPhone app with exactly **two screens** — Login and Landing. A customer types the demo credentials, signs in against a real HTTP service, and lands on a screen showing four accounts and five recent transactions.

It must be a *real* app talking to a *real* HTTP service. A screenshot of the Login screen is a screenshot of a native iOS screen.

## The one thing to get right before writing any code

The Login screen is **styled to resemble a hosted Okta page**, because the steering committee recognises that look. That styling is **pixels**: vector shapes and string literals drawn in native code inside our own views, exactly like the Acme hexagon beside them.

- The browser-chrome strip at the top (padlock, `acmebank.okta.com`, the Okta mark) is a **drawn decoration**. It is not a browser, not a `WKWebView`, not a redirect, not a hosted sign-in page. Nothing in it is tappable.
- Authentication is: POST the typed username and password to our own mock service over plain HTTP; that service compares them to a hard-coded fixture. **No identity provider, no SSO, no OAuth or OIDC, no token exchange, no redirect, no web view, no SDK.** This is settled, not a placeholder.
- There is **no Okta configuration at all**: no tenant, no application registration, no client id or secret, no redirect URI, no `okta-swift`, and **no environment variable naming Okta**.

Every third-party name in this project is a label to draw, never a system to integrate with.

## Stack decisions

| Decision | Why |
|---|---|
| Swift 5.9+, SwiftUI, iOS 16+ | Pinned by the brief (§6). |
| iPhone, **portrait only** | Pinned (§6). No iPad, no landscape. |
| MVVM — a view, and a view model as an `ObservableObject` on `@MainActor` | Pinned (§6). |
| Services behind a protocol | Pinned (§6), so they can be stubbed in XCTest. |
| `URLSession` + async/await | Pinned (§6). |
| **Zero third-party packages** | Pinned (§6). No Okta SDK, no networking library, no Keychain wrapper. |
| Xcode project generated from a checked-in **XcodeGen `project.yml`** | Pinned (§6). The `.xcodeproj` is **not committed**; `project.pbxproj` is never hand-edited. |
| XCTest unit tests only | Pinned (§6). No UI tests in this slice. |
| Session held **in memory** | Pinned (§6). "Keep me signed in" is a visual toggle only — confirmed with Acme Bank against §10 Q1. |

## The first runnable shell

```
project.yml              # checked in; .xcodeproj is NOT
Sources/
  App/            AcmeBankApp.swift   # root swaps Login <-> Landing; no NavigationStack
  DesignSystem/   Palette.swift, AcmeHexagon.swift, OktaMark.swift, BrowserChromeStrip.swift
  Networking/     BankService.swift (protocol), URLSessionBankService.swift, Models.swift
  Session/        Session.swift       # in-memory token, customerId, firstName
  Features/
    Login/        LoginView.swift, LoginViewModel.swift
    Landing/      LandingView.swift, LandingViewModel.swift
Tests/
README.md                # first three lines say: xcodegen generate
.github/workflows/ci.yml
```

A fresh clone must come up with `xcodegen generate`, and **the README must say so in its first three lines** (§6).

### Palette — set every value, inherit none

`navy #16223C` · `background #F3F4F6` · `surface #FFFFFF` · `textPrimary #111827` · `textSecondary #6B7280` · `border #E5E7EB`, plus the Login placeholder grey `#8A8F98` and one soft green used **only** for the tick in the Landing pill.

Navy, white and greys only. **Money is never coloured** — a negative balance and a positive one are the same near-black. The brand team was explicit.

**No acceptance criterion in this project is satisfied by "use the platform default."** A default is not a specification: it varies by OS version and cannot be verified. The concrete case that bit the last dry run — the username placeholder must be explicitly `#8A8F98`, because on iOS 26 the default placeholder renders *blue*, reads as a filled-in value, and the screen then looks broken.

### Endpoints this app CONSUMES

Served by `MBQuickDemoMockBackend`. The contract is pinned in brief §5 — build against it even before the service is live.

**`POST /api/login`** — request `{ username, password }`; `200 { token, customerId, firstName }`; `401 { error }`; `400 { error }`.

**`GET /api/home`** — header `Authorization: Bearer <token>`; `200 { customer, accounts[4], recentTransactions[5] }`; `401 { error }`. One call returns everything the Landing screen shows, so the screen renders from a **single request**. Both arrays render in the order received.

The service publishes an OpenAPI 3.0 document at `openapi.yaml` in its repository root; generate against it rather than hand-writing types if you prefer.

There is **no logout endpoint** — logging out discards the in-memory token client-side (§10 Q2, confirmed).

### Base URL

Read from **configuration**, never from a literal in the source (§5). `http://localhost:3000` in the demo environment, but it will be pointed at a hosted copy for the committee session. Allow plain-HTTP localhost in the transport-security settings.

### Decoding notes

`postedDate` is **date-only** `yyyy-MM-dd`. Do not parse it as ISO-8601 with a time component, and do not let a timezone shift the day — `2024-05-20` must render as `May 20, 2024`. Money is a JSON number. Negative amounts display with a **true minus sign (−)**, never a hyphen; transaction amounts carry an explicit `+` or `−`.

## How work here earns "done"

A screen that passes its unit tests against a stubbed service has demonstrated **nothing** about whether the product works — the stub is written by the same author, from the same assumption, as the code it tests. So for every story touching the app/service boundary (§7):

1. Exercise it against the **real backend process**, not a stub, not a mock `URLProtocol`.
2. Evidence is a **screenshot of the real screen showing real data that came over the wire**.
3. **Demonstrate both failure paths** — stop the service and confirm the specified message appears.
4. **Drive it the way a customer will**: launch, type with the on-screen keyboard, tap. No unit test in this project can catch a field that looks filled but is empty, or a button that never enables.
5. If the endpoint isn't live yet, say so in the PR and **leave the story open**. Green unit tests are never enough to call it done.

The demo is gate §8.4: launch, type the demo credentials, sign in, see the four accounts and five transactions, log out to empty fields, sign in again. If anything else slips, that one does not.

## Deferred / explicitly not built

- Real Okta or OIDC, JWTs, refresh tokens, biometric sign-in, Keychain or disk persistence.
- Session surviving app relaunch ("Keep me signed in" is visual only for this slice).
- Sign-up, password reset, profile editing, a second customer.
- Account detail, transaction detail, transfers, payments, pull-to-refresh, search, notifications, pagination.
- Dark mode, iPad, landscape, accessibility audit, localisation.
- Tab bar, navigation stack, UI tests, any third-party package.

## Source

`acme-bank-quick-demo-brief.md` v1.1 — §1, §2, §4, §4.1, §4.2, §5, §6, §7, §8, §9. §10 Q1 and Q2 answered by Acme Bank: "Keep me signed in" is purely visual; logout is client-side only.
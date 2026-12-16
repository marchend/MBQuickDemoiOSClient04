import Foundation

/// Drives the Landing screen (brief §4.2) from a `HomeResponse` — the
/// exact shape `GET /api/home` returns (see
/// `contracts/acme-mock-backend-login-v1.openapi.yaml`, the generated
/// `HomeResponse`/`Customer`/`Account`/`Transaction` types, and
/// `Tests/ModelDecodingTests.swift`).
///
/// This story wires no network call: `summary` is populated once, at
/// init, from a static fixture matching the ticket's exact sample data
/// (`HomeResponse.landingFixture` below). The follow-up story ("[iOS] Load
/// the Landing screen from GET /api/home and implement Log out") replaces
/// only *how* `summary` is populated — a live `BankService.fetchHomeData`
/// call instead of the fixture — and never touches `LandingView` or the
/// section views below it, because they already consume the same
/// `HomeResponse` shape the live fetch decodes into.
@MainActor
final class LandingViewModel: ObservableObject {
    @Published private(set) var summary: HomeResponse

    init(summary: HomeResponse) {
        self.summary = summary
    }

    var customer: Customer { summary.customer }
    /// Rendered in the order given — never `.sorted(by:)`/re-sliced here.
    var accounts: [Account] { summary.accounts }
    /// Rendered in the order given — never `.sorted(by:)`/re-sliced here.
    var transactions: [Transaction] { summary.recentTransactions }
}

extension LandingViewModel {
    /// Fixture-backed default/preview model, matching the ticket's exact
    /// sample data. Used by this story's `LandingView` and its
    /// `#Preview`s, and asserted against literally in
    /// `Tests/LandingViewModelFixtureTests.swift`.
    ///
    /// SCAFFOLDING(MBQDM04-9): this type compiles into the **app** target,
    /// not the test target, so the shipped demo binary carries hard-coded
    /// customer data — which satisfies none of docs/bootstrap.md §7 ("real
    /// data over the wire"). The story that replaces
    /// `ContentView`'s direct presentation with the real Login <-> Landing
    /// swap deletes this accessor and `HomeResponse.landingFixture` below;
    /// any fixture still needed after that belongs in `Tests/`.
    static var preview: LandingViewModel { LandingViewModel(summary: .landingFixture) }
}

extension HomeResponse {
    /// The ticket's exact sample data (brief §3/§5.2), mirrored verbatim
    /// from the `GET /api/home` example in
    /// `contracts/acme-mock-backend-login-v1.openapi.yaml` rather than
    /// invented — customer `cust-1002`, 4 accounts (`acct-11`..`acct-14`),
    /// 5 transactions (`txn-105`..`txn-101`, most-recent-first).
    ///
    /// SCAFFOLDING(MBQDM04-9): ships in the **app** target. Removed by the
    /// same story that removes `LandingViewModel.preview` and
    /// `ContentView`'s direct `LandingView` presentation, once the Landing
    /// screen's data arrives from a live `GET /api/home` call.
    static let landingFixture = HomeResponse(
        customer: Customer(
            customerId: "cust-1002",
            firstName: "Bankuser",
            lastName: "One",
            phoneNumber: "+1-647-555-0198",
            authProvider: "Okta"
        ),
        accounts: [
            Account(
                accountId: "acct-11",
                name: "Everyday Chequing",
                type: .chequing,
                maskedNumber: "3310",
                balance: 1542.88,
                availableBalance: 1542.88,
                currencyCode: "USD"
            ),
            Account(
                accountId: "acct-12",
                name: "Rainy Day Savings",
                type: .savings,
                maskedNumber: "7765",
                balance: 6120.00,
                availableBalance: 6120.00,
                currencyCode: "USD"
            ),
            Account(
                accountId: "acct-13",
                name: "Cashback Mastercard",
                type: .credit,
                maskedNumber: "4490",
                balance: -243.10,
                availableBalance: 4756.90,
                currencyCode: "USD"
            ),
            Account(
                accountId: "acct-14",
                name: "TFSA Investment",
                type: .investment,
                maskedNumber: "8821",
                balance: 23410.55,
                availableBalance: 23410.55,
                currencyCode: "USD"
            ),
        ],
        recentTransactions: [
            Transaction(
                transactionId: "txn-105",
                description: "Toronto Hydro",
                amount: -148.22,
                postedDate: BankJSONCoding.dateOnlyFormatter.date(from: "2024-05-20")!
            ),
            Transaction(
                transactionId: "txn-104",
                description: "Payroll - Acme Corp",
                amount: 2750.00,
                postedDate: BankJSONCoding.dateOnlyFormatter.date(from: "2024-05-17")!
            ),
            Transaction(
                transactionId: "txn-103",
                description: "Loblaws",
                amount: -86.43,
                postedDate: BankJSONCoding.dateOnlyFormatter.date(from: "2024-05-15")!
            ),
            Transaction(
                transactionId: "txn-102",
                description: "Tim Hortons",
                amount: -4.75,
                postedDate: BankJSONCoding.dateOnlyFormatter.date(from: "2024-05-14")!
            ),
            Transaction(
                transactionId: "txn-101",
                description: "Transfer to Savings",
                amount: -500.00,
                postedDate: BankJSONCoding.dateOnlyFormatter.date(from: "2024-05-10")!
            ),
        ]
    )
}

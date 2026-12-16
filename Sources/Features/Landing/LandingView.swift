import SwiftUI

/// One section of the Landing screen's scrollable content, top to bottom
/// (brief §4.2). `LandingView.sections` is the single source of truth
/// both `body` renders from and `LandingScreenStructureTests` asserts
/// against, so the declared order can never drift from what actually
/// renders. The bottom Log Out bar is intentionally **not** one of these
/// — it is pinned outside the scrollable content via `.safeAreaInset`,
/// never part of the list that can scroll away.
enum LandingSection: CaseIterable, Equatable {
    case brandBar
    case greeting
    case signedInCard
    case accounts
    case transactions
}

/// The Landing screen (brief §4.2): brand bar, "Welcome back," + first
/// name, the navy signed-in card, Accounts, Recent Transactions, and a
/// bottom-pinned Log Out bar. Renders entirely from `viewModel` — no
/// network call, no Log Out action, no loading/error UI (all deferred to
/// the follow-up story, "[iOS] Load the Landing screen from GET /api/home
/// and implement Log out").
struct LandingView: View {
    @ObservedObject var viewModel: LandingViewModel

    /// Render order, top to bottom. See `LandingSection` doc comment.
    static let sections = LandingSection.allCases

    static let backgroundColor = Palette.background
    static let greetingLabelText = "Welcome back,"
    static let greetingLabelColor = Palette.textSecondary
    static let greetingNameColor = Palette.textPrimary

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                ForEach(Array(Self.sections.enumerated()), id: \.offset) { _, section in
                    content(for: section)
                }
            }
            .padding(.bottom, 20)
        }
        .background(Self.backgroundColor.ignoresSafeArea())
        .safeAreaInset(edge: .bottom) {
            LogOutBarView()
        }
    }

    @ViewBuilder
    private func content(for section: LandingSection) -> some View {
        switch section {
        case .brandBar:
            BrandBarView()
        case .greeting:
            VStack(alignment: .leading, spacing: 4) {
                Text(Self.greetingLabelText)
                    .font(.system(size: 15))
                    .foregroundColor(Self.greetingLabelColor)
                Text(viewModel.customer.firstName)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(Self.greetingNameColor)
            }
            .padding(.horizontal, 16)
        case .signedInCard:
            SignedInCardView(customer: viewModel.customer)
                .padding(.horizontal, 16)
        case .accounts:
            AccountsSectionView(accounts: viewModel.accounts)
        case .transactions:
            RecentTransactionsSectionView(transactions: viewModel.transactions)
        }
    }
}

#Preview {
    LandingView(viewModel: .preview)
}

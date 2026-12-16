import SwiftUI

/// The Landing screen's "Accounts" section (brief §4.2): a header plus
/// one row per account, rendered in the order `accounts` is given —
/// never re-sorted or re-sliced here. Every row value comes from
/// `CurrencyFormatting`/`Account.ModelType.displayName` — never a literal.
struct AccountsSectionView: View {
    let accounts: [Account]

    static let headerText = "Accounts"
    static let headerColor = Palette.textPrimary
    static let rowBackgroundColor = Palette.surface
    static let dividerColor = Palette.border
    static let typeColor = Palette.textPrimary
    static let secondaryColor = Palette.textSecondary

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(Self.headerText)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(Self.headerColor)
                .padding(.horizontal, 16)

            VStack(spacing: 0) {
                ForEach(Array(accounts.enumerated()), id: \.element.accountId) { index, account in
                    row(for: account)
                    if index != accounts.count - 1 {
                        Rectangle()
                            .fill(Self.dividerColor)
                            .frame(height: 1)
                    }
                }
            }
            .background(Self.rowBackgroundColor)
            .cornerRadius(12)
            .padding(.horizontal, 16)
        }
    }

    private func row(for account: Account) -> some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text("\(account.type.displayName) \u{00B7} \(CurrencyFormatting.maskedAccountNumber(account.maskedNumber))")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(Self.typeColor)
                Text(CurrencyFormatting.secondaryLine(for: account))
                    .font(.system(size: 13))
                    .foregroundColor(Self.secondaryColor)
            }
            Spacer()
            Text(CurrencyFormatting.accountBalanceString(for: account.balance))
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(CurrencyFormatting.moneyTextColor(for: account.balance))
        }
        .padding(16)
    }
}

#Preview {
    AccountsSectionView(accounts: HomeResponse.landingFixture.accounts)
        .background(Palette.background)
}

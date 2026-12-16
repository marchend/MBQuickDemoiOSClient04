import SwiftUI

/// The Landing screen's "Recent Transactions" section (brief §4.2): a
/// header plus one row per transaction, rendered in the order
/// `transactions` is given — never re-sorted or re-sliced here. Every row
/// value comes from `CurrencyFormatting`/`DateFormatting` — never a literal.
struct RecentTransactionsSectionView: View {
    let transactions: [Transaction]

    static let headerText = "Recent Transactions"
    static let headerColor = Palette.textPrimary
    static let rowBackgroundColor = Palette.surface
    static let dividerColor = Palette.border
    static let descriptionColor = Palette.textPrimary
    static let dateColor = Palette.textSecondary

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(Self.headerText)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(Self.headerColor)
                .padding(.horizontal, 16)

            VStack(spacing: 0) {
                ForEach(Array(transactions.enumerated()), id: \.element.transactionId) { index, transaction in
                    row(for: transaction)
                    if index != transactions.count - 1 {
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

    private func row(for transaction: Transaction) -> some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text(transaction.description)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(Self.descriptionColor)
                Text(DateFormatting.string(for: transaction.postedDate))
                    .font(.system(size: 13))
                    .foregroundColor(Self.dateColor)
            }
            Spacer()
            Text(CurrencyFormatting.transactionAmountString(for: transaction.amount))
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(CurrencyFormatting.moneyTextColor(for: transaction.amount))
        }
        .padding(16)
    }
}

#Preview {
    RecentTransactionsSectionView(transactions: HomeResponse.landingFixture.recentTransactions)
        .background(Palette.background)
}

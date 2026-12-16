import Foundation
import SwiftUI

/// Money-string formatting for the Landing screen (brief §4.2/§5.2 /
/// docs/bootstrap.md "Decoding notes"). Every rule below exists because a
/// platform default gets it wrong for this brief:
///
/// - Negative amounts render with a **true minus sign** (`\u{2212}`), never
///   the ASCII hyphen-minus (`-`) a locale-default `NumberFormatter`
///   negative prefix would use.
/// - Transaction amounts always carry an **explicit** `+`/`\u{2212}` sign;
///   account balances only carry a sign when negative (no `+` prefix on a
///   positive balance) — see the ticket's exact sample strings.
/// - Money is never colored by sign (`moneyTextColor` ignores its `amount`
///   parameter entirely, by design — see `CurrencyFormattingTests`).
///
/// Operates on `Account`/`Transaction` — the generated `GET /api/home`
/// types (`Generated/acme-mock-backend-login-v1/.../Models/`) — never a
/// parallel domain model.
enum CurrencyFormatting {
    /// U+2212 MINUS SIGN — never the ASCII hyphen-minus U+002D.
    static let trueMinusSign = "\u{2212}"

    /// Formats a non-negative magnitude with thousands separators and
    /// exactly two decimal places, e.g. `1234.5` -> `"$1,234.50"`. Built
    /// from an explicit `NumberFormatter` configuration (fixed grouping
    /// separator, decimal separator, fraction digits) rather than a
    /// locale-driven `.currency` style, so the output never depends on the
    /// host's locale/region settings.
    private static let magnitudeFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.usesGroupingSeparator = true
        formatter.groupingSeparator = ","
        formatter.groupingSize = 3
        formatter.decimalSeparator = "."
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        return formatter
    }()

    /// `"$1,234.50"` — the absolute value of `amount`, with a leading `$`
    /// and no sign. The building block every other formatter below uses.
    static func magnitudeString(for amount: Double) -> String {
        let absoluteValue = abs(amount)
        let digits = magnitudeFormatter.string(from: NSNumber(value: absoluteValue))
            ?? String(format: "%.2f", absoluteValue)
        return "$\(digits)"
    }

    /// Transaction-row amount: always an explicit `+` or `\u{2212}` sign,
    /// e.g. `-148.22` -> `"\u{2212}$148.22"`, `2750.00` -> `"+$2,750.00"`.
    static func transactionAmountString(for amount: Double) -> String {
        let sign = amount < 0 ? trueMinusSign : "+"
        return "\(sign)\(magnitudeString(for: amount))"
    }

    /// Account-row balance: a true minus sign when negative, **no** sign
    /// prefix when non-negative, e.g. `-243.10` -> `"\u{2212}$243.10"`,
    /// `1542.88` -> `"$1,542.88"`.
    static func accountBalanceString(for amount: Double) -> String {
        guard amount < 0 else {
            return magnitudeString(for: amount)
        }
        return "\(trueMinusSign)\(magnitudeString(for: amount))"
    }

    /// `"\u{2022}\u{2022}\u{2022}\u{2022} 3310"` — the masked account number
    /// shown beside the account type label. `Account.maskedNumber` already
    /// carries only the last four digits (see the generated type / the
    /// `GET /api/home` contract example); this just prepends the mask.
    static func maskedAccountNumber(_ lastFourDigits: String) -> String {
        "\u{2022}\u{2022}\u{2022}\u{2022} \(lastFourDigits)"
    }

    /// The account row's secondary line: for a `CREDIT` account, the
    /// available-credit substitution (`"$4,756.90 available"`) and *no*
    /// currency code; for every other account type, the currency code
    /// (`"USD"`) and no "available" line.
    static func secondaryLine(for account: Account) -> String {
        switch account.type {
        case .credit:
            return "\(magnitudeString(for: account.availableBalance)) available"
        case .chequing, .savings, .investment:
            return account.currencyCode
        }
    }

    /// The single color every money string renders in, regardless of
    /// sign — the brand team's rule that a negative balance and a
    /// positive one must be the same near-black (brief §6 "Palette").
    /// Deliberately ignores `amount`: the parameter exists so call sites
    /// read naturally beside `transactionAmountString`/`accountBalanceString`,
    /// and so a test can assert the same value comes back for a positive
    /// and a negative amount.
    static func moneyTextColor(for _: Double) -> Color {
        Palette.textPrimary
    }
}

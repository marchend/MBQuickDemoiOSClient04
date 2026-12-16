import XCTest
import SwiftUI
import UIKit
@testable import MBQuickDemoiOSClient

/// Covers sign (true minus sign vs. hyphen, explicit `+`), masked account
/// numbers, the credit-card "available" substitution vs. currency code,
/// and `moneyTextColor` equality across signs — all asserted against the
/// ticket's exact literal sample figures, never just a round-trip.
final class CurrencyFormattingTests: XCTestCase {
    // MARK: - True minus sign vs. hyphen (transaction amounts)

    func test_transactionAmountString_negative_usesTrueMinusSign_notHyphen() {
        let result = CurrencyFormatting.transactionAmountString(for: -148.22)

        XCTAssertEqual(result, "\u{2212}$148.22")
        XCTAssertTrue(result.contains("\u{2212}"))
        XCTAssertFalse(result.contains("-"), "must never contain the ASCII hyphen-minus")
    }

    func test_transactionAmountString_positive_usesExplicitPlusSign() {
        XCTAssertEqual(CurrencyFormatting.transactionAmountString(for: 2750.00), "+$2,750.00")
    }

    func test_transactionAmountString_matchesAllFiveTicketSampleTransactions() {
        XCTAssertEqual(CurrencyFormatting.transactionAmountString(for: -148.22), "\u{2212}$148.22")
        XCTAssertEqual(CurrencyFormatting.transactionAmountString(for: 2750.00), "+$2,750.00")
        XCTAssertEqual(CurrencyFormatting.transactionAmountString(for: -86.43), "\u{2212}$86.43")
        XCTAssertEqual(CurrencyFormatting.transactionAmountString(for: -4.75), "\u{2212}$4.75")
        XCTAssertEqual(CurrencyFormatting.transactionAmountString(for: -500.00), "\u{2212}$500.00")
    }

    // MARK: - Account balance sign (minus-only-when-negative, never a bare "+")

    func test_accountBalanceString_negative_usesTrueMinusSign() {
        let result = CurrencyFormatting.accountBalanceString(for: -243.10)

        XCTAssertEqual(result, "\u{2212}$243.10")
        XCTAssertFalse(result.contains("-"))
    }

    func test_accountBalanceString_positive_hasNoSignPrefix() {
        let result = CurrencyFormatting.accountBalanceString(for: 1542.88)

        XCTAssertEqual(result, "$1,542.88")
        XCTAssertFalse(result.hasPrefix("+"))
        XCTAssertFalse(result.contains("\u{2212}"))
    }

    // MARK: - Masked account numbers

    func test_maskedAccountNumber_matchesAllFourTicketSampleAccounts() {
        XCTAssertEqual(CurrencyFormatting.maskedAccountNumber("3310"), "\u{2022}\u{2022}\u{2022}\u{2022} 3310")
        XCTAssertEqual(CurrencyFormatting.maskedAccountNumber("7765"), "\u{2022}\u{2022}\u{2022}\u{2022} 7765")
        XCTAssertEqual(CurrencyFormatting.maskedAccountNumber("4490"), "\u{2022}\u{2022}\u{2022}\u{2022} 4490")
        XCTAssertEqual(CurrencyFormatting.maskedAccountNumber("8821"), "\u{2022}\u{2022}\u{2022}\u{2022} 8821")
    }

    // MARK: - Credit-card "available" vs. currency code

    private let creditAccount = HomeResponse.landingFixture.accounts[2] // Cashback Mastercard, CREDIT
    private let chequingAccount = HomeResponse.landingFixture.accounts[0] // Everyday Chequing

    func test_secondaryLine_creditAccount_showsAvailableBalance_notCurrencyCode() {
        XCTAssertEqual(creditAccount.type, .credit)

        let result = CurrencyFormatting.secondaryLine(for: creditAccount)

        XCTAssertEqual(result, "$4,756.90 available")
        XCTAssertFalse(result.contains("USD"))
    }

    func test_secondaryLine_nonCreditAccount_showsCurrencyCode_notAvailableBalance() {
        XCTAssertNotEqual(chequingAccount.type, .credit)

        let result = CurrencyFormatting.secondaryLine(for: chequingAccount)

        XCTAssertEqual(result, "USD")
        XCTAssertFalse(result.contains("available"))
    }

    // MARK: - moneyTextColor: the one money color (AC9)

    // `moneyTextColor(for:)` ignores its parameter, so asserting that it
    // returns the same color for `+2750` and `−148.22` cannot fail by
    // construction — exactly the tautology `Tests/ViewRenderingTestSupport.swift`'s
    // header warns about. It also leaves the real gap open: the rule can
    // only break in `AccountsSectionView.row(for:)` /
    // `RecentTransactionsSectionView.row(for:)`, where a
    // `.foregroundColor(.red)` on a negative amount would pass every
    // constant-level assertion. That is now covered where it can actually
    // fail — against the rendered section bodies, in
    // `LandingScreenStructureTests.test_renderedAccountsSection_…` /
    // `…_renderedTransactionsSection_…`, with a sign-colored negative
    // control proving those probes can see a violation.
    //
    // What is worth pinning here is the literal hex: this fails if the
    // constant is ever repointed at a different Palette token.
    func test_moneyTextColor_isTheTextPrimaryHex() {
        assertColorMatchesHex(
            CurrencyFormatting.moneyTextColor(for: 0),
            hexRed: 0x11,
            hexGreen: 0x18,
            hexBlue: 0x27
        )
    }
}

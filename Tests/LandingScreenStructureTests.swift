import XCTest
import SwiftUI
import UIKit
@testable import MBQuickDemoiOSClient

/// Structural assertions for the Landing screen that don't fit a single
/// formatter/model unit test: section render order (AC1/3/6), that every
/// color constant the screen's views declare is one of the brief's
/// allowed Palette tokens (AC10, "no money/section is colored outside
/// navy/white/grey/the pill's green tick"), and that the Log Out bar
/// stays visible at the bottom of a short frame even though the
/// scrollable content is far taller (AC11, "pinned to the bottom").
final class LandingScreenStructureTests: XCTestCase {
    // MARK: - Section render order (AC1/3/6)

    func test_sections_areInOrder_brandBar_greeting_signedInCard_accounts_transactions() {
        XCTAssertEqual(
            LandingView.sections,
            [.brandBar, .greeting, .signedInCard, .accounts, .transactions]
        )
    }

    // MARK: - Log Out bar presence (AC11)

    /// Sentence case, exactly as the ticket backticks the label
    /// (`Log out`) and as docs/bootstrap.md writes it ("log out to empty
    /// fields"). Nothing in the spec spells it "Log Out".
    func test_logOutBarView_labelText_isDrawnCharacterForCharacter() {
        XCTAssertEqual(LogOutBarView.labelText, "Log out")
    }

    // MARK: - Palette-only constants (AC10)

    /// Every color constant declared across the Landing screen's own
    /// views, plus `CurrencyFormatting.moneyTextColor` (the money color
    /// every row text uses). If any of these were ever repointed at a raw
    /// literal instead of a named `Palette` token, this fails.
    private var declaredLandingColors: [(String, Color)] {
        [
            ("BrandBarView.backgroundColor", BrandBarView.backgroundColor),
            ("BrandBarView.wordmarkColor", BrandBarView.wordmarkColor),
            ("SignedInCardView.backgroundColor", SignedInCardView.backgroundColor),
            ("SignedInCardView.avatarBackgroundColor", SignedInCardView.avatarBackgroundColor),
            ("SignedInCardView.avatarTextColor", SignedInCardView.avatarTextColor),
            ("SignedInCardView.foregroundColor", SignedInCardView.foregroundColor),
            ("SignedInCardView.tickColor", SignedInCardView.tickColor),
            ("SignedInCardView.pillBorderColor", SignedInCardView.pillBorderColor),
            ("AccountsSectionView.headerColor", AccountsSectionView.headerColor),
            ("AccountsSectionView.rowBackgroundColor", AccountsSectionView.rowBackgroundColor),
            ("AccountsSectionView.dividerColor", AccountsSectionView.dividerColor),
            ("AccountsSectionView.typeColor", AccountsSectionView.typeColor),
            ("AccountsSectionView.secondaryColor", AccountsSectionView.secondaryColor),
            ("RecentTransactionsSectionView.headerColor", RecentTransactionsSectionView.headerColor),
            ("RecentTransactionsSectionView.rowBackgroundColor", RecentTransactionsSectionView.rowBackgroundColor),
            ("RecentTransactionsSectionView.dividerColor", RecentTransactionsSectionView.dividerColor),
            ("RecentTransactionsSectionView.descriptionColor", RecentTransactionsSectionView.descriptionColor),
            ("RecentTransactionsSectionView.dateColor", RecentTransactionsSectionView.dateColor),
            ("LogOutBarView.labelColor", LogOutBarView.labelColor),
            ("LogOutBarView.backgroundColor", LogOutBarView.backgroundColor),
            ("LogOutBarView.topBorderColor", LogOutBarView.topBorderColor),
            ("LandingView.backgroundColor", LandingView.backgroundColor),
            ("LandingView.greetingLabelColor", LandingView.greetingLabelColor),
            ("LandingView.greetingNameColor", LandingView.greetingNameColor),
            ("CurrencyFormatting.moneyTextColor(positive)", CurrencyFormatting.moneyTextColor(for: 1)),
            ("CurrencyFormatting.moneyTextColor(negative)", CurrencyFormatting.moneyTextColor(for: -1)),
        ]
    }

    // The 8 brief-mandated tokens live in `Tests/ViewRenderingTestSupport.swift`
    // (`allowedPaletteTokens`) so this file and the rendered-pixel probes
    // below cannot drift apart.

    func test_everyDeclaredLandingColorConstant_isAnAllowedPaletteToken() {
        for (name, color) in declaredLandingColors {
            let actual = components(of: color)
            let isAllowed = allowedPaletteTokens.contains { token in
                let expected = components(of: token.color)
                return abs(actual.red - expected.red) < 0.01
                    && abs(actual.green - expected.green) < 0.01
                    && abs(actual.blue - expected.blue) < 0.01
            }
            XCTAssertTrue(isAllowed, "\(name) (\(actual)) is not one of the 8 allowed Palette tokens")
        }
    }

    /// `pillTickGreen` must be the ONLY allowed token with any green
    /// component dominance, and it must be exercised by exactly one
    /// declared constant (`SignedInCardView.tickColor`) — otherwise AC10
    /// ("only the pill's tick is non-navy/white/grey") would be violated
    /// by construction.
    func test_pillTickGreen_isUsedOnlyBySignedInCardTick() {
        let greenUsers = declaredLandingColors.filter { _, color in
            let actual = components(of: color)
            let green = components(of: Palette.pillTickGreen)
            return abs(actual.red - green.red) < 0.01
                && abs(actual.green - green.green) < 0.01
                && abs(actual.blue - green.blue) < 0.01
        }
        XCTAssertEqual(greenUsers.map(\.0), ["SignedInCardView.tickColor"])
    }

    // MARK: - The tick actually renders green (reinforces AC9/AC10)

    @MainActor
    func test_renderedSignedInCard_paintsTheTickInTheGreenToken() {
        guard let bitmap = renderBitmap(
            SignedInCardView(customer: HomeResponse.landingFixture.customer)
                .frame(width: 320, height: 300)
        ) else {
            return XCTFail("ImageRenderer produced no image for SignedInCardView")
        }

        let greenPixels = bitmap.opaquePixelCount(matching: Palette.pillTickGreen, accuracy: 0.03)
        XCTAssertGreaterThan(greenPixels, 0, "expected the Okta pill's tick to render in pillTickGreen somewhere")
    }

    // MARK: - Money is never colored — asserted against rendered bodies (AC9)

    /// `CurrencyFormatting.moneyTextColor(for:)` ignores its parameter, so
    /// comparing what it returns for `+2750` and `−148.22` cannot fail and
    /// says nothing about `body`. The rule can only actually break in
    /// `AccountsSectionView.row(for:)` /
    /// `RecentTransactionsSectionView.row(for:)` — a `.foregroundColor(.red)`
    /// on the negative-balance `Text` would satisfy every constant-level
    /// assertion in this file. So render those two sections (the fixture
    /// carries negative *and* positive amounts in each) and assert on the
    /// pixels: the row text must paint in `textPrimary`, and nothing in
    /// the bitmap may be chromatic.
    @MainActor
    private func assertRendersUncoloredMoney(
        _ bitmap: RenderedBitmap,
        _ label: String,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        let moneyPixels = bitmap.opaquePixelCount(matching: Palette.textPrimary, accuracy: 0.06)
        XCTAssertGreaterThan(
            moneyPixels,
            0,
            "\(label): expected the row text to render in textPrimary — if it does not, the money color was repointed",
            file: file,
            line: line
        )

        guard let worst = bitmap.mostChromaticOpaquePixel() else {
            return XCTFail("\(label): rendered no opaque pixels at all", file: file, line: line)
        }
        XCTAssertLessThan(
            worst.chroma,
            maxGreyscalePaletteChroma,
            """
            \(label): a chromatic pixel (chroma \(worst.chroma)) at \
            (\(worst.x), \(worst.y)) — money and section rows must render \
            navy/white/grey only, never colored by sign
            """,
            file: file,
            line: line
        )
    }

    @MainActor
    func test_renderedAccountsSection_paintsMoneyInTextPrimary_andNothingChromatic() {
        guard let bitmap = renderBitmap(
            AccountsSectionView(accounts: HomeResponse.landingFixture.accounts)
                .frame(width: 390)
                .background(Palette.background)
        ) else {
            return XCTFail("ImageRenderer produced no image for AccountsSectionView")
        }

        assertRendersUncoloredMoney(bitmap, "AccountsSectionView")
    }

    @MainActor
    func test_renderedTransactionsSection_paintsMoneyInTextPrimary_andNothingChromatic() {
        guard let bitmap = renderBitmap(
            RecentTransactionsSectionView(transactions: HomeResponse.landingFixture.recentTransactions)
                .frame(width: 390)
                .background(Palette.background)
        ) else {
            return XCTFail("ImageRenderer produced no image for RecentTransactionsSectionView")
        }

        assertRendersUncoloredMoney(bitmap, "RecentTransactionsSectionView")
    }

    /// The same account rows, deliberately colored by sign — precisely
    /// what AC9 forbids. The negative control for the probe above: if the
    /// chroma assertion cannot see this, it could not see a regression in
    /// the real section views either.
    private struct SignColoredAccountRows: View {
        let accounts: [Account]

        var body: some View {
            VStack(spacing: 0) {
                ForEach(accounts, id: \.accountId) { account in
                    HStack {
                        Text(account.name)
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(AccountsSectionView.typeColor)
                        Spacer()
                        Text(CurrencyFormatting.accountBalanceString(for: account.balance))
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(account.balance < 0 ? .red : .green)
                    }
                    .padding(16)
                }
            }
            .frame(width: 390)
            .background(Palette.surface)
        }
    }

    @MainActor
    func test_negativeControl_signColoredMoney_isCaughtByTheChromaProbe() {
        guard let bitmap = renderBitmap(
            SignColoredAccountRows(accounts: HomeResponse.landingFixture.accounts)
        ) else {
            return XCTFail("ImageRenderer produced no image for SignColoredAccountRows")
        }

        guard let worst = bitmap.mostChromaticOpaquePixel() else {
            return XCTFail("the chroma probe is blind: no opaque pixels rendered at all")
        }
        XCTAssertGreaterThan(
            worst.chroma,
            maxGreyscalePaletteChroma,
            "the chroma probe is blind: money colored red/green by sign went unnoticed, so the probes above cannot be trusted"
        )
    }

    // MARK: - Log Out bar pinning (AC11)

    /// A deliberately **unpinned** composition of the same subviews, with
    /// `LogOutBarView` simply appended as the last item inside the
    /// scrollable `VStack` instead of attached via `.safeAreaInset`. This
    /// is the negative control: it proves the probe below can actually
    /// fail, the same way `BrowserChromeStripViewTests`'s interactivity
    /// negative control does.
    private struct UnpinnedLandingLayout: View {
        let viewModel: LandingViewModel

        var body: some View {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    BrandBarView()
                    VStack(alignment: .leading, spacing: 4) {
                        Text(LandingView.greetingLabelText)
                            .font(.system(size: 15))
                            .foregroundColor(LandingView.greetingLabelColor)
                        Text(viewModel.customer.firstName)
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(LandingView.greetingNameColor)
                    }
                    .padding(.horizontal, 16)
                    SignedInCardView(customer: viewModel.customer)
                        .padding(.horizontal, 16)
                    AccountsSectionView(accounts: viewModel.accounts)
                    RecentTransactionsSectionView(transactions: viewModel.transactions)
                    LogOutBarView()
                }
            }
        }
    }

    private let probeWidth: CGFloat = 390

    /// Frame height for the pinning probes. Short enough that the navy
    /// signed-in card can never start inside the frame, tall enough that
    /// the band the Log Out bar occupies starts clear of the brand bar —
    /// whose hexagon is also navy. Neither margin is assumed:
    /// `test_pinningProbeBand_containsNothingButTheLogOutBar` measures
    /// both views and fails with an actionable message if a layout tweak
    /// ever closes the gap.
    private let shortFrameHeight = 120

    /// `view`'s natural rendered height at `probeWidth`.
    @MainActor
    private func renderedHeight(of view: some View) -> Int? {
        renderBitmap(view.frame(width: probeWidth))?.height
    }

    /// The vertical band the Log Out bar itself occupies at the bottom of
    /// a `shortFrameHeight`-tall frame, computed from the bar's own
    /// rendered height rather than a hard-coded "bottom 40pt" strip — so
    /// the assertions below depend on the Log Out bar and nothing above
    /// it, however the bar's font or padding changes.
    @MainActor
    private func logOutBarBand() -> Range<Int>? {
        guard let barHeight = renderedHeight(of: LogOutBarView()) else { return nil }
        return max(0, shortFrameHeight - barHeight)..<shortFrameHeight
    }

    /// Counts opaque pixels matching `LogOutBarView.labelColor` (navy)
    /// inside `band` only.
    private func navyPixelCount(of bitmap: RenderedBitmap, in band: Range<Int>) -> Int {
        var count = 0
        let expected = components(of: LogOutBarView.labelColor)
        for y in band.clamped(to: 0..<bitmap.height) {
            for x in stride(from: 0, to: bitmap.width, by: 2) {
                let pixel = bitmap.sample(atX: x, y: y)
                guard pixel.alpha > 0.9 else { continue }
                if abs(pixel.red - expected.red) < 0.05,
                   abs(pixel.green - expected.green) < 0.05,
                   abs(pixel.blue - expected.blue) < 0.05 {
                    count += 1
                }
            }
        }
        return count
    }

    /// The probes below only count navy inside the Log Out bar's own
    /// band. That is honest only while the brand bar — the one other navy
    /// element that can render in a frame this short — ends strictly
    /// above the band. Measured from both views rather than assumed, so
    /// that growing `BrandBarView`'s hexagon or the bar's padding fails
    /// *here*, with a message naming the fix, instead of (a) making the
    /// negative control report itself "blind" or (b) letting the pinning
    /// probe pass on brand-bar pixels with the bar not pinned at all.
    @MainActor
    func test_pinningProbeBand_containsNothingButTheLogOutBar() {
        guard let barHeight = renderedHeight(of: LogOutBarView()),
              let brandBarHeight = renderedHeight(of: BrandBarView()) else {
            return XCTFail("ImageRenderer produced no image for LogOutBarView / BrandBarView")
        }

        let bandTop = shortFrameHeight - barHeight

        XCTAssertGreaterThan(
            bandTop,
            brandBarHeight,
            """
            the Log Out bar's band (y >= \(bandTop) of a \(shortFrameHeight)pt frame) now \
            overlaps the brand bar (0..<\(brandBarHeight)), whose hexagon is also navy. \
            Raise shortFrameHeight — keeping it below the y where the navy signed-in card \
            starts — rather than loosening the probes below.
            """
        )
    }

    @MainActor
    func test_logOutBar_isPinnedToTheBottom_viaSafeAreaInset() {
        guard let band = logOutBarBand() else {
            return XCTFail("ImageRenderer produced no image for LogOutBarView")
        }
        guard let pinnedBitmap = renderBitmap(
            LandingView(viewModel: .preview)
                .frame(width: probeWidth, height: CGFloat(shortFrameHeight))
        ) else {
            return XCTFail("ImageRenderer produced no image for LandingView")
        }

        // (1) The bar's own opaque background owns the bottom row. The
        //     screen behind it is `LandingView.backgroundColor`
        //     (#F3F4F6), so this fails if the bar is absent or has
        //     scrolled away — it is not a "something navy is near the
        //     bottom" match.
        for x in stride(from: 4, to: pinnedBitmap.width, by: 48) {
            assertPixel(
                pinnedBitmap.sample(atX: x, y: pinnedBitmap.height - 1),
                matches: LogOutBarView.backgroundColor,
                accuracy: 0.02,
                "bottom row at x=\(x) should be the Log Out bar's own background, not the screen background"
            )
        }

        // (2) ...and the bar's navy label renders inside that same band.
        XCTAssertGreaterThan(
            navyPixelCount(of: pinnedBitmap, in: band),
            0,
            "expected the pinned Log Out bar's navy label within y \(band) of a \(shortFrameHeight)pt-tall frame"
        )
    }

    @MainActor
    func test_negativeControl_unpinnedLayout_doesNotShowLogOutBarAtTheBottomOfAShortFrame() {
        // Proves the probe above can actually fail: with the identical
        // subviews but no `.safeAreaInset`, the Log Out bar is hundreds of
        // points below a frame this short and must not appear anywhere in
        // the band it would occupy if it were pinned.
        guard let band = logOutBarBand() else {
            return XCTFail("ImageRenderer produced no image for LogOutBarView")
        }
        guard let unpinnedBitmap = renderBitmap(
            UnpinnedLandingLayout(viewModel: .preview)
                .frame(width: probeWidth, height: CGFloat(shortFrameHeight))
        ) else {
            return XCTFail("ImageRenderer produced no image for UnpinnedLandingLayout")
        }

        XCTAssertEqual(
            navyPixelCount(of: unpinnedBitmap, in: band),
            0,
            "the negative control is blind: navy pixels appeared in y \(band) of the unpinned layout too, so the pinning probe above cannot be trusted"
        )
    }
}

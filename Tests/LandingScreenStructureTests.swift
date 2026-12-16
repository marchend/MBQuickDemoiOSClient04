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

    func test_logOutBarView_labelText_isDrawnCharacterForCharacter() {
        XCTAssertEqual(LogOutBarView.labelText, "Log Out")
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

    /// The 8 brief-mandated tokens (`Tests/PaletteTests.swift`) — the only
    /// colors anything in this app may render.
    private var allowedPaletteTokens: [(String, Color)] {
        [
            ("navy", Palette.navy),
            ("background", Palette.background),
            ("surface", Palette.surface),
            ("textPrimary", Palette.textPrimary),
            ("textSecondary", Palette.textSecondary),
            ("border", Palette.border),
            ("placeholderGrey", Palette.placeholderGrey),
            ("pillTickGreen", Palette.pillTickGreen),
        ]
    }

    func test_everyDeclaredLandingColorConstant_isAnAllowedPaletteToken() {
        for (name, color) in declaredLandingColors {
            let actual = components(of: color)
            let isAllowed = allowedPaletteTokens.contains { _, token in
                let expected = components(of: token)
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

    /// Counts opaque pixels matching `LogOutBarView.labelColor` (navy)
    /// within the bottom `stripHeight` rows of `bitmap`. A short frame
    /// height (well inside the brand bar / greeting area, before the
    /// signed-in card — which is ALSO navy — ever starts rendering) keeps
    /// this a clean probe for the Log Out bar specifically, not a false
    /// match against the card's navy background.
    private func navyPixelCountNearBottom(of bitmap: RenderedBitmap, stripHeight: Int) -> Int {
        var count = 0
        let startY = max(0, bitmap.height - stripHeight)
        for y in startY..<bitmap.height {
            for x in stride(from: 0, to: bitmap.width, by: 2) {
                let pixel = bitmap.sample(atX: x, y: y)
                guard pixel.alpha > 0.9 else { continue }
                let expected = components(of: LogOutBarView.labelColor)
                if abs(pixel.red - expected.red) < 0.05,
                   abs(pixel.green - expected.green) < 0.05,
                   abs(pixel.blue - expected.blue) < 0.05 {
                    count += 1
                }
            }
        }
        return count
    }

    /// A height short enough that, in the real `LandingView`, only the
    /// brand bar + the start of the greeting have had any chance to
    /// render above the bottom-pinned Log Out bar — i.e. strictly before
    /// the signed-in card (which is also navy) could ever appear. This
    /// sidesteps needing to predict the card/account/transaction rows'
    /// exact pixel heights.
    private let shortFrameHeight = 90
    private let bottomStripHeight = 40

    @MainActor
    func test_logOutBar_isPinnedToTheBottom_viaSafeAreaInset() {
        let pinnedView = LandingView(viewModel: .preview)
            .frame(width: 390, height: CGFloat(shortFrameHeight))

        guard let pinnedBitmap = renderBitmap(pinnedView) else {
            return XCTFail("ImageRenderer produced no image for LandingView")
        }

        let pinnedNavyCount = navyPixelCountNearBottom(of: pinnedBitmap, stripHeight: bottomStripHeight)
        XCTAssertGreaterThan(
            pinnedNavyCount,
            0,
            "expected the pinned Log Out bar's navy label to be visible within the bottom \(bottomStripHeight)pt of a \(shortFrameHeight)pt-tall frame"
        )
    }

    @MainActor
    func test_negativeControl_unpinnedLayout_doesNotShowLogOutBarAtTheBottomOfAShortFrame() {
        // Proves the probe above can actually fail: with the identical
        // subviews but no `.safeAreaInset`, the Log Out bar is hundreds of
        // points below a 90pt-tall frame and must not appear near the
        // bottom of it.
        let unpinnedView = UnpinnedLandingLayout(viewModel: .preview)
            .frame(width: 390, height: CGFloat(shortFrameHeight))

        guard let unpinnedBitmap = renderBitmap(unpinnedView) else {
            return XCTFail("ImageRenderer produced no image for UnpinnedLandingLayout")
        }

        let unpinnedNavyCount = navyPixelCountNearBottom(of: unpinnedBitmap, stripHeight: bottomStripHeight)
        XCTAssertEqual(
            unpinnedNavyCount,
            0,
            "the negative control is blind: navy pixels appeared near the bottom of the unpinned layout too, so the pinning probe above cannot be trusted"
        )
    }
}

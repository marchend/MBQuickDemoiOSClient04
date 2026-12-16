import SwiftUI

/// The Landing screen's top brand bar (brief §4.2): the small Acme
/// hexagon mark beside the "Acme Bank" wordmark, on a white background.
/// Reuses `AcmeHexagonView` rather than a second hexagon implementation.
struct BrandBarView: View {
    static let backgroundColor = Palette.surface
    static let wordmarkColor = Palette.textPrimary
    static let wordmarkText = "Acme Bank"

    private let hexagonSize: CGFloat = 32

    var body: some View {
        HStack(spacing: 8) {
            AcmeHexagonView(size: hexagonSize)
            Text(Self.wordmarkText)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(Self.wordmarkColor)
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Self.backgroundColor)
    }
}

#Preview {
    BrandBarView()
}

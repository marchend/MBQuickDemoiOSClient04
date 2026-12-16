import SwiftUI

/// The Landing screen's bottom-pinned Log Out bar (brief §4.2). Static,
/// label-only in this story — `LandingView` pins it below the scrollable
/// content via `.safeAreaInset(edge: .bottom)` so it stays visible
/// regardless of list length. The tap action is wired by the follow-up
/// story ("[iOS] Load the Landing screen from GET /api/home and implement
/// Log out") — there is no `Button`/`.onTapGesture` here.
struct LogOutBarView: View {
    static let labelText = "Log Out"
    static let labelColor = Palette.navy
    static let backgroundColor = Palette.surface
    static let topBorderColor = Palette.border

    var body: some View {
        Text(Self.labelText)
            .font(.system(size: 16, weight: .semibold))
            .foregroundColor(Self.labelColor)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(Self.backgroundColor)
            .overlay(
                Rectangle()
                    .fill(Self.topBorderColor)
                    .frame(height: 1),
                alignment: .top
            )
    }
}

#Preview {
    LogOutBarView()
}

import SwiftUI

/// Hello-World placeholder screen. Proves the SwiftUI + XcodeGen toolchain
/// works end to end. The Login and Landing screens described in
/// docs/bootstrap.md are future work. Uses `Palette` tokens rather than
/// platform defaults, per the brief's "no inherited default" rule.
struct ContentView: View {
    var body: some View {
        ZStack {
            Palette.background
                .ignoresSafeArea()
            Text("MBQuickDemoiOSClient")
                .font(.title)
                .foregroundColor(Palette.textPrimary)
        }
    }
}

#Preview {
    ContentView()
}

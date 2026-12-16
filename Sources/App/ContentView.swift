import SwiftUI

/// Root view. docs/bootstrap.md's eventual shape swaps Login <-> Landing
/// here with no navigation stack, but the Login screen does not exist yet
/// — it is built by the companion story that wires `POST /api/login` and
/// the real swap between the two screens. Until then this presents the
/// Landing screen directly, so the screen this story builds is actually
/// reachable by launching the app — not just visible from its `#Preview`.
/// SCAFFOLDING(MBQDM04-9): replace this direct presentation with the real
/// Login <-> Landing swap once the Login screen lands.
struct ContentView: View {
    var body: some View {
        LandingView(viewModel: .preview)
    }
}

#Preview {
    ContentView()
}

import SwiftUI

/// Root view. docs/bootstrap.md's eventual shape swaps Login <-> Landing
/// here with no navigation stack, but the Login screen does not exist yet
/// — it is built by the companion story that wires `POST /api/login` and
/// the real swap between the two screens. Until then this presents the
/// Landing screen directly, so the screen this story builds is actually
/// reachable by launching the app — not just visible from its `#Preview`.
/// SCAFFOLDING(MBQDM04-9): replace this direct presentation with the real
/// Login <-> Landing swap once the Login screen lands. The owner is
/// whichever story builds the Login screen and the root swap — named here
/// by key *and* by description so the tag survives a re-numbering; if
/// that work in fact lands with "[iOS] Load the Landing screen from GET
/// /api/home and implement Log out", that story removes this instead.
/// The removal surface is bigger than this line: `HomeResponse.landingFixture`
/// and `LandingViewModel.preview` carry the same tag in
/// `Sources/Features/Landing/LandingViewModel.swift` and must go with it,
/// because they compile into the app target, not the tests.
struct ContentView: View {
    var body: some View {
        LandingView(viewModel: .preview)
    }
}

#Preview {
    ContentView()
}

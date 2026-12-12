import SwiftData
import SwiftUI

@main
struct CharliesFaithApp: App {
    @State private var store = AppStore()

    var body: some Scene {
        WindowGroup {
            switch store.state {
            case .ready(let container):
                RootView()
                    .modelContainer(container)
            case .failed:
                StoreUnavailableView(retry: store.retry)
            }
        }
    }
}

/// Shown when the store can't be opened. Plain, and never offers to delete anything.
private struct StoreUnavailableView: View {
    let retry: () -> Void

    var body: some View {
        ContentUnavailableView {
            Label("Couldn't open your data on this phone", systemImage: "externaldrive.badge.exclamationmark")
        } description: {
            Text("Nothing has been deleted. Try again, or restart the phone if it keeps happening.")
        } actions: {
            Button("Retry", action: retry)
                .buttonStyle(.borderedProminent)
        }
    }
}

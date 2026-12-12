import FaithModels
import SwiftUI
import UIKit

/// Owns which practice day the Today tab shows, and moves it on at the 04:00 reset.
///
/// Rechecks the day when the app comes to the front, when the clock or time zone changes, and at
/// the next reset while the app is open. A new day rebuilds the navigation stack, which pops any
/// step screen: each one holds the previous day's record and must not write into it.
struct TodayTab: View {
    @Environment(\.scenePhase) private var scenePhase
    @State private var day = PracticeClock.today()
    /// Bumped on every recheck so the reset timer restarts with a fresh deadline.
    @State private var recheck = 0

    var body: some View {
        NavigationStack {
            TodayView(day: day)
        }
        .id(day)
        .onAppear(perform: refresh)
        .onChange(of: scenePhase) {
            if scenePhase == .active { refresh() }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification)) { _ in
            refresh()
        }
        .onReceive(NotificationCenter.default.publisher(for: .NSSystemTimeZoneDidChange)) { _ in
            refresh()
        }
        .task(id: recheck) {
            // Cancelled (and restarted) by the next recheck, or when the tab goes away.
            try? await Task.sleep(for: .seconds(PracticeClock.secondsUntilNextReset()))
            guard !Task.isCancelled else { return }
            refresh()
        }
    }

    private func refresh() {
        let today = PracticeClock.today()
        if today != day { day = today }
        recheck += 1
    }
}

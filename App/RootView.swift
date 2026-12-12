import SwiftUI

struct RootView: View {
    var body: some View {
        TabView {
            Tab("Today", systemImage: "sun.horizon") {
                TodayTab()
            }
            Tab("Study", systemImage: "book.closed") {
                NavigationStack { StudyHomeView() }
            }
            Tab("Journal", systemImage: "text.book.closed") {
                NavigationStack { JournalView() }
            }
        }
        .tint(Theme.accent)
    }
}

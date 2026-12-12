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
        }
        .tint(Theme.accent)
    }
}

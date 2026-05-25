import SwiftUI

struct ContentView: View {
    @State private var selectedTab: AppTab = .schedule

    var body: some View {
        TabView(selection: $selectedTab) {
            PlaceholderView(title: "홈")
                .tabItem {
                    Label("홈", systemImage: "house.fill")
                }
                .tag(AppTab.home)

            ScheduleView()
                .tabItem {
                    Label("시간표", systemImage: "square.grid.2x2.fill")
                }
                .tag(AppTab.schedule)

            PlaceholderView(title: "게시판")
                .tabItem {
                    Label("게시판", systemImage: "bubble.left.fill")
                }
                .tag(AppTab.board)

            PlaceholderView(title: "채팅")
                .tabItem {
                    Label("채팅", systemImage: "bubble.left.and.bubble.right.fill")
                }
                .tag(AppTab.chat)

            PlaceholderView(title: "혜택")
                .tabItem {
                    Label("혜택", systemImage: "seal.fill")
                }
                .tag(AppTab.benefit)
        }
        .tint(Color(hex: "222222"))
    }
}

private enum AppTab {
    case home
    case schedule
    case board
    case chat
    case benefit
}

#Preview {
    ContentView()
}

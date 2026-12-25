import SwiftUI

struct RootView: View {
    @State private var selectedTab: AppTab = .home

    var body: some View {
        NavigationView {
            Group {
                switch selectedTab {
                case .home:
                    HomeView()
                case .shorts:
                    UnavailableTabView(
                        icon: "play.rectangle.fill",
                        title: "Shorts",
                        message: "Shorts chưa được hỗ trợ trong phiên bản này. Bạn vẫn có thể xem video thông thường từ Trang chủ."
                    )
                case .subscriptions:
                    UnavailableTabView(
                        icon: "play.square.stack",
                        title: "Kênh đăng ký",
                        message: "Danh sách kênh đăng ký cần tính năng tài khoản. Phiên bản hiện tại dùng nguồn Invidious công khai và chưa đồng bộ tài khoản."
                    )
                case .you:
                    SettingsView()
                }
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                YouTubeTabBar(selection: $selectedTab)
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
        .preferredColorScheme(.dark)
        .tint(.red)
    }
}

private enum AppTab: Hashable {
    case home
    case shorts
    case subscriptions
    case you
}

private struct YouTubeTabBar: View {
    @Binding var selection: AppTab

    var body: some View {
        HStack(spacing: 0) {
            tab(.home, title: "Trang chủ", icon: "house.fill")
            tab(.shorts, title: "Shorts", icon: "play.rectangle")
            tab(.subscriptions, title: "Kênh đăng ký", icon: "play.square.stack")
            tab(.you, title: "Bạn", icon: "person.crop.circle")
        }
        .padding(.top, 9)
        .padding(.bottom, 4)
        .background(Color(.systemBackground).overlay(alignment: .top) {
            Rectangle().fill(Color.white.opacity(0.12)).frame(height: 0.5)
        })
    }

    private func tab(_ tab: AppTab, title: String, icon: String) -> some View {
        Button {
            selection = tab
        } label: {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 19, weight: selection == tab ? .semibold : .regular))
                    .frame(height: 22)
                Text(title)
                    .font(.system(size: 10, weight: selection == tab ? .semibold : .regular))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .foregroundColor(selection == tab ? .primary : .secondary)
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(PlainButtonStyle())
    }
}

private struct UnavailableTabView: View {
    let icon: String
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 42, weight: .light))
                .foregroundColor(.secondary)
            Text(title).font(.title3.weight(.semibold))
            Text(message)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 420)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(28)
        .background(Color(.systemBackground))
        .navigationBarHidden(true)
    }
}
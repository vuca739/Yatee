import SwiftUI

struct RootView: View {
    var body: some View {
        NavigationView {
            HomeView()
            VStack(spacing: 12) {
                Image(systemName: "play.rectangle.fill")
                    .font(.system(size: 54))
                    .foregroundColor(.red)
                Text("Chọn một video để xem")
                    .font(.title3)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(.systemBackground))
        }
        .navigationViewStyle(DoubleColumnNavigationViewStyle())
    }
}
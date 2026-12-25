import SwiftUI

@main
struct YouTubeApp: App {
    @StateObject private var client = InvidiousClient.shared

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(client)
                .preferredColorScheme(.dark)
        }
    }
}
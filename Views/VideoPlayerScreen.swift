import SwiftUI
import AVKit
import AVFoundation

@MainActor
final class VideoPlaybackModel: ObservableObject {
    @Published var details: VideoDetails?
    @Published var player: AVPlayer?
    @Published var selectedChoiceID: String?
    @Published var errorMessage: String?
    @Published var isLoading = false

    private let video: Video
    private let client = InvidiousClient.shared

    init(video: Video) { self.video = video }

    var choices: [StreamChoice] { details?.playbackChoices ?? [] }

    func load() async {
        guard details == nil else { return }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            let loaded = try await client.videoDetails(id: video.videoId)
            details = loaded
            guard let choice = loaded.playbackChoices.first else {
                errorMessage = "Nguồn này không cung cấp luồng phát trực tiếp cho video. Hãy đổi Invidious instance."
                return
            }
            play(choice)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func play(_ choice: StreamChoice) {
        selectedChoiceID = choice.id
        let asset = AVURLAsset(url: choice.url, options: ["AVURLAssetHTTPHeaderFieldsKey": [
            "User-Agent": "Mozilla/5.0 (iPad; CPU OS 16_0 like Mac OS X) AppleWebKit/605.1.15"
        ]])
        let item = AVPlayerItem(asset: asset)
        let newPlayer = AVPlayer(playerItem: item)
        newPlayer.automaticallyWaitsToMinimizeStalling = true
        player?.pause()
        player = newPlayer
        newPlayer.play()
    }

    func stop() {
        player?.pause()
        player = nil
    }
}

struct VideoPlayerScreen: View {
    let video: Video
    @StateObject private var model: VideoPlaybackModel

    init(video: Video) {
        self.video = video
        _model = StateObject(wrappedValue: VideoPlaybackModel(video: video))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Group {
                    if let player = model.player {
                        PlayerController(player: player)
                            .aspectRatio(16 / 9, contentMode: .fit)
                    } else {
                        ZStack {
                            Color.black
                            if model.isLoading { ProgressView().tint(.white) }
                            else { Image(systemName: "play.slash").font(.largeTitle).foregroundColor(.white) }
                        }
                        .aspectRatio(16 / 9, contentMode: .fit)
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 10))

                if let error = model.errorMessage {
                    Label(error, systemImage: "exclamationmark.triangle.fill")
                        .font(.footnote)
                        .foregroundColor(.orange)
                }

                VStack(alignment: .leading, spacing: 7) {
                    Text(model.details?.title ?? video.title)
                        .font(.title3.bold())
                    HStack {
                        Text(model.details?.author ?? video.author ?? "")
                        Spacer()
                        if let count = model.details?.viewCount ?? video.viewCount {
                            Text("\(count.formatted()) lượt xem")
                        }
                    }
                    .font(.caption)
                    .foregroundColor(.secondary)
                }

                if !model.choices.isEmpty {
                    Menu {
                        ForEach(model.choices) { choice in
                            Button {
                                model.play(choice)
                            } label: {
                                if model.selectedChoiceID == choice.id {
                                    Label(choice.title, systemImage: "checkmark")
                                } else { Text(choice.title) }
                            }
                        }
                    } label: {
                        Label("Chất lượng: \(selectedQuality)", systemImage: "slider.horizontal.3")
                            .font(.subheadline.weight(.medium))
                    }
                }

                if let description = model.details?.description, !description.isEmpty {
                    Text(description)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .textSelection(.enabled)
                }

                if let recommendations = model.details?.recommendedVideos, !recommendations.isEmpty {
                    Divider()
                    Text("Video đề xuất").font(.headline)
                    ForEach(recommendations) { item in
                        NavigationLink(destination: VideoPlayerScreen(video: item)) {
                            VideoRow(video: item)
                        }
                    }
                }
            }
            .padding()
        }
        .navigationBarTitleDisplayMode(.inline)
        .task {
            try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .moviePlayback, options: [])
            try? AVAudioSession.sharedInstance().setActive(true)
            await model.load()
        }
        .onDisappear { model.stop() }
    }

    private var selectedQuality: String {
        model.choices.first(where: { $0.id == model.selectedChoiceID })?.title ?? "—"
    }
}

struct PlayerController: UIViewControllerRepresentable {
    let player: AVPlayer

    func makeUIViewController(context: Context) -> AVPlayerViewController {
        let controller = AVPlayerViewController()
        controller.player = player
        controller.videoGravity = .resizeAspect
        controller.allowsPictureInPicturePlayback = true
        controller.canStartPictureInPictureAutomaticallyFromInline = true
        return controller
    }

    func updateUIViewController(_ controller: AVPlayerViewController, context: Context) {
        if controller.player !== player { controller.player = player }
    }
}
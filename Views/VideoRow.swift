import SwiftUI

struct VideoRow: View {
    let video: Video

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ZStack(alignment: .bottomTrailing) {
                thumbnail
                    .aspectRatio(16 / 9, contentMode: .fit)
                    .frame(maxWidth: .infinity)
                    .clipped()
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                if let duration = video.durationText {
                    Text(duration)
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .monospacedDigit()
                        .foregroundColor(.white)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 3)
                        .background(Color.black.opacity(0.82))
                        .clipShape(RoundedRectangle(cornerRadius: 4))
                        .padding(7)
                }
            }

            HStack(alignment: .top, spacing: 10) {
                channelAvatar
                VStack(alignment: .leading, spacing: 5) {
                    Text(video.title)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.primary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)

                    Text(video.author ?? "Kênh không rõ")
                        .lineLimit(1)
                    HStack(spacing: 5) {
                        if let views = video.viewCountText {
                            Text(views)
                        } else if let count = video.viewCount {
                            Text("\(count.formatted()) lượt xem")
                        }
                        if video.publishedText != nil {
                            Text("·")
                            Text(video.publishedText!)
                        }
                    }
                    .lineLimit(1)
                }
                .font(.caption)
                .foregroundColor(.secondary)

                Spacer(minLength: 0)
            }
        }
        .contentShape(Rectangle())
    }

    private var thumbnail: some View {
        AsyncImage(url: video.thumbnailURL) { phase in
            switch phase {
            case .success(let image):
                image.resizable().scaledToFill()
            case .failure:
                Color.gray.opacity(0.22)
                    .overlay(Image(systemName: "play.rectangle").font(.largeTitle).foregroundColor(.secondary))
            case .empty:
                Color.gray.opacity(0.16).overlay(ProgressView())
            @unknown default:
                Color.gray.opacity(0.16)
            }
        }
    }

    private var channelAvatar: some View {
        ZStack {
            Circle().fill(Color(.tertiarySystemFill))
            Text(String((video.author ?? "Y").prefix(1)).uppercased())
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.secondary)
        }
        .frame(width: 36, height: 36)
    }
}
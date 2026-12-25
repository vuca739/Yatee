import SwiftUI

struct VideoRow: View {
    let video: Video

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            ZStack(alignment: .bottomTrailing) {
                AsyncImage(url: video.thumbnailURL) { phase in
                    switch phase {
                    case .success(let image):
                        image.resizable().scaledToFill()
                    case .failure:
                        Color.gray.opacity(0.25)
                            .overlay(Image(systemName: "play.rectangle").font(.largeTitle).foregroundColor(.secondary))
                    case .empty:
                        Color.gray.opacity(0.18)
                            .overlay(ProgressView())
                    @unknown default:
                        Color.gray.opacity(0.18)
                    }
                }
                .frame(width: 168, height: 94)
                .clipped()
                if let duration = video.durationText {
                    Text(duration)
                        .font(.caption2.bold())
                        .padding(.horizontal, 5)
                        .padding(.vertical, 3)
                        .background(Color.black.opacity(0.8))
                        .clipShape(RoundedRectangle(cornerRadius: 4))
                        .padding(5)
                }
            }
            VStack(alignment: .leading, spacing: 5) {
                Text(video.title)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(3)
                    .foregroundColor(.primary)
                Text(video.author ?? "Kênh không rõ")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
                HStack(spacing: 6) {
                    if let views = video.viewCountText {
                        Text(views)
                    } else if let count = video.viewCount {
                        Text("\(count.formatted()) lượt xem")
                    }
                    if let published = video.publishedText {
                        Text("•")
                        Text(published)
                    }
                }
                .font(.caption2)
                .foregroundColor(.secondary)
            }
            Spacer(minLength: 0)
        }
        .frame(minHeight: 94)
        .contentShape(Rectangle())
    }
}
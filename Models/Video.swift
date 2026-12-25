import Foundation

struct Video: Decodable, Identifiable, Hashable {
    let videoId: String
    let title: String
    let author: String?
    let authorId: String?
    let lengthSeconds: Int?
    let viewCount: Int64?
    let viewCountText: String?
    let publishedText: String?
    let videoThumbnails: [VideoThumbnail]?

    var id: String { videoId }

    var thumbnailURL: URL? {
        let preferred = videoThumbnails?.sorted {
            ($0.width ?? 0) > ($1.width ?? 0)
        }.first?.url
        if let preferred, let url = URL(string: preferred), url.scheme != nil {
            return url
        }
        return URL(string: "https://i.ytimg.com/vi/\(videoId)/mqdefault.jpg")
    }

    var durationText: String? {
        guard let seconds = lengthSeconds, seconds > 0 else { return nil }
        let hours = seconds / 3600
        let minutes = (seconds % 3600) / 60
        let remainder = seconds % 60
        if hours > 0 { return String(format: "%d:%02d:%02d", hours, minutes, remainder) }
        return String(format: "%d:%02d", minutes, remainder)
    }
}

struct VideoThumbnail: Decodable, Hashable {
    let quality: String?
    let url: String
    let width: Int?
    let height: Int?
}
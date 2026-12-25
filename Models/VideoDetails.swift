import Foundation

struct VideoDetails: Decodable, Identifiable {
    let videoId: String
    let title: String
    let description: String?
    let author: String?
    let authorId: String?
    let viewCount: Int64?
    let publishedText: String?
    let lengthSeconds: Int?
    let hlsUrl: String?
    let formatStreams: [StreamFormat]?
    let recommendedVideos: [Video]?

    var id: String { videoId }

    var playbackChoices: [StreamChoice] {
        var choices: [StreamChoice] = []
        if let hlsUrl, let url = URL(string: hlsUrl) {
            choices.append(StreamChoice(id: "auto", title: "Tự động (HLS)", url: url))
        }
        let formats = (formatStreams ?? []).compactMap { format -> StreamChoice? in
            guard let url = URL(string: format.url) else { return nil }
            let label = format.qualityLabel ?? format.quality ?? format.container ?? "Video"
            return StreamChoice(id: format.itag ?? format.url, title: label, url: url)
        }
        choices.append(contentsOf: formats.sorted { qualityRank($0.title) > qualityRank($1.title) })
        var seen = Set<String>()
        return choices.filter { seen.insert($0.url.absoluteString).inserted }
    }

    private func qualityRank(_ label: String) -> Int {
        let digits = label.filter(\.isNumber)
        return Int(digits) ?? 0
    }
}

struct StreamFormat: Decodable {
    let url: String
    let itag: String?
    let quality: String?
    let qualityLabel: String?
    let container: String?
}

struct StreamChoice: Identifiable, Hashable {
    let id: String
    let title: String
    let url: URL
}
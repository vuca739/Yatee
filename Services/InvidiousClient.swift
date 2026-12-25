import Foundation
import Combine

@MainActor
final class InvidiousClient: ObservableObject {
    static let shared = InvidiousClient()

    static let publicInstances = [
        "https://invidious.tiekoetter.com",
        "https://yt.chocolatemoo53.com",
        "https://invidious.nerdvpn.de",
        "https://inv.nadeko.net"
    ]

    @Published private(set) var selectedInstance: String
    @Published private(set) var lastUsedInstance: String?

    private let defaultsKey = "selectedInvidiousInstance"
    private let session: URLSession

    private init() {
        let saved = UserDefaults.standard.string(forKey: "selectedInvidiousInstance")
        selectedInstance = Self.normalizedInstance(saved) ?? Self.publicInstances[0]
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = 20
        configuration.timeoutIntervalForResource = 35
        configuration.requestCachePolicy = .useProtocolCachePolicy
        session = URLSession(configuration: configuration)
    }

    func selectInstance(_ value: String) throws {
        guard let normalized = Self.normalizedInstance(value) else {
            throw InvidiousError.invalidInstance
        }
        selectedInstance = normalized
        UserDefaults.standard.set(normalized, forKey: defaultsKey)
    }

    func trending(region: String = "VN") async throws -> [Video] {
        try await request([Video].self, path: "trending", query: [
            URLQueryItem(name: "region", value: region),
            URLQueryItem(name: "hl", value: "vi")
        ])
    }

    func search(_ query: String, page: Int = 1) async throws -> [Video] {
        try await request([Video].self, path: "search", query: [
            URLQueryItem(name: "q", value: query),
            URLQueryItem(name: "type", value: "video"),
            URLQueryItem(name: "page", value: String(page)),
            URLQueryItem(name: "region", value: "VN"),
            URLQueryItem(name: "hl", value: "vi")
        ])
    }

    func videoDetails(id: String) async throws -> VideoDetails {
        try await request(VideoDetails.self, path: "videos/\(id)", query: [
            URLQueryItem(name: "region", value: "VN"),
            URLQueryItem(name: "hl", value: "vi")
        ])
    }

    private func request<T: Decodable>(
        _ type: T.Type,
        path: String,
        query: [URLQueryItem]
    ) async throws -> T {
        let candidates = ([selectedInstance] + Self.publicInstances).reduce(into: [String]()) {
            if !$0.contains($1) { $0.append($1) }
        }
        var lastError: Error = InvidiousError.noWorkingInstance

        for base in candidates {
            do {
                guard var components = URLComponents(string: base + "/api/v1/" + path) else {
                    throw InvidiousError.invalidInstance
                }
                components.queryItems = query
                guard let url = components.url else { throw InvidiousError.invalidInstance }
                var request = URLRequest(url: url)
                request.httpMethod = "GET"
                request.setValue("YouTube-iPad-Client/1.0", forHTTPHeaderField: "User-Agent")
                request.setValue("application/json", forHTTPHeaderField: "Accept")

                let (data, response) = try await session.data(for: request)
                guard let http = response as? HTTPURLResponse else {
                    throw InvidiousError.invalidResponse
                }
                guard (200...299).contains(http.statusCode) else {
                    throw InvidiousError.httpStatus(http.statusCode)
                }
                let decoded = try JSONDecoder().decode(T.self, from: data)
                lastUsedInstance = base
                return decoded
            } catch {
                lastError = error
            }
        }
        throw lastError
    }

    private static func normalizedInstance(_ value: String?) -> String? {
        guard let value = value?.trimmingCharacters(in: .whitespacesAndNewlines),
              !value.isEmpty,
              var components = URLComponents(string: value),
              components.scheme?.lowercased() == "https",
              let host = components.host, !host.isEmpty,
              components.user == nil, components.password == nil else {
            return nil
        }
        components.path = components.path.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        components.query = nil
        components.fragment = nil
        return components.url?.absoluteString.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
    }
}

enum InvidiousError: LocalizedError {
    case invalidInstance
    case invalidResponse
    case httpStatus(Int)
    case noWorkingInstance

    var errorDescription: String? {
        switch self {
        case .invalidInstance:
            return "Địa chỉ Invidious không hợp lệ. Hãy nhập URL HTTPS, ví dụ https://invidious.tiekoetter.com."
        case .invalidResponse:
            return "Máy chủ trả về phản hồi không hợp lệ."
        case .httpStatus(let code):
            return "Máy chủ Invidious báo lỗi HTTP \(code). Hãy thử nguồn khác."
        case .noWorkingInstance:
            return "Không kết nối được các nguồn Invidious công khai. Hãy đổi nguồn hoặc thử lại sau."
        }
    }
}
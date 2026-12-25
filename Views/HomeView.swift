import SwiftUI

@MainActor
final class HomeViewModel: ObservableObject {
    @Published var videos: [Video] = []
    @Published var query = ""
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isSearching = false

    private let client = InvidiousClient.shared

    func loadTrending() async {
        isSearching = false
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            videos = try await client.trending()
        } catch {
            errorMessage = error.localizedDescription
            videos = []
        }
    }

    func search() async {
        let term = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !term.isEmpty else { await loadTrending(); return }
        isSearching = true
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            videos = try await client.search(term)
        } catch {
            errorMessage = error.localizedDescription
            videos = []
        }
    }
}

struct HomeView: View {
    @StateObject private var model = HomeViewModel()
    @EnvironmentObject private var client: InvidiousClient

    var body: some View {
        List {
            if model.isLoading && model.videos.isEmpty {
                HStack { Spacer(); ProgressView("Đang tải video…"); Spacer() }
                    .padding(.vertical, 28)
            }

            if let message = model.errorMessage {
                VStack(alignment: .leading, spacing: 8) {
                    Label("Không tải được nội dung", systemImage: "exclamationmark.triangle.fill")
                        .foregroundColor(.orange)
                    Text(message).font(.footnote).foregroundColor(.secondary)
                    Button("Thử lại") { Task { await reload() } }
                }
                .padding(.vertical, 10)
            }

            ForEach(model.videos) { video in
                NavigationLink(destination: VideoPlayerScreen(video: video)) {
                    VideoRow(video: video)
                }
                .listRowInsets(EdgeInsets(top: 8, leading: 14, bottom: 8, trailing: 14))
            }
        }
        .listStyle(PlainListStyle())
        .navigationTitle(model.isSearching ? "Kết quả tìm kiếm" : "Khám phá")
        .searchable(text: $model.query, prompt: "Tìm video trên YouTube")
        .onSubmit(of: .search) { Task { await model.search() } }
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                NavigationLink(destination: SettingsView()) {
                    Image(systemName: "gearshape")
                }
                .accessibilityLabel("Cài đặt nguồn")
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { Task { await reload() } }) {
                    Image(systemName: "arrow.clockwise")
                }
                .disabled(model.isLoading)
            }
        }
        .task { await model.loadTrending() }
        .refreshable { await reload() }
    }

    private func reload() async {
        if model.isSearching { await model.search() }
        else { await model.loadTrending() }
    }
}
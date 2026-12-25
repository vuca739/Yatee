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
    @State private var isSearchExpanded = false

    private let columns = [
        GridItem(.adaptive(minimum: 290), spacing: 18, alignment: .top)
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                header

                if isSearchExpanded {
                    searchField
                        .transition(.move(edge: .top).combined(with: .opacity))
                }

                HStack {
                    Text(model.isSearching ? "Kết quả tìm kiếm" : "Đề xuất")
                        .font(.title2.weight(.bold))
                    Spacer()
                    if model.isLoading {
                        ProgressView().controlSize(.small)
                    }
                }
                .padding(.top, 2)

                if let message = model.errorMessage {
                    errorCard(message)
                }

                if model.videos.isEmpty && model.isLoading {
                    ProgressView("Đang tải video…")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 48)
                } else if model.videos.isEmpty && model.errorMessage == nil {
                    VStack(spacing: 10) {
                        Image(systemName: "play.rectangle")
                            .font(.system(size: 38, weight: .light))
                            .foregroundColor(.secondary)
                        Text("Chưa có video")
                            .font(.headline)
                        Text("Kéo xuống để tải lại hoặc thử tìm kiếm.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 36)
                } else {
                    LazyVGrid(columns: columns, alignment: .center, spacing: 25) {
                        ForEach(model.videos) { video in
                            NavigationLink(destination: VideoPlayerScreen(video: video)) {
                                VideoRow(video: video)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 10)
            .padding(.bottom, 20)
        }
        .background(Color(.systemBackground))
        .navigationBarHidden(true)
        .refreshable { await reload() }
        .task { if model.videos.isEmpty { await model.loadTrending() } }
        .animation(.easeInOut(duration: 0.2), value: isSearchExpanded)
    }

    private var header: some View {
        HStack(spacing: 8) {
            Image(systemName: "play.rectangle.fill")
                .font(.system(size: 27, weight: .bold))
                .foregroundColor(.red)
            Text("YouTube")
                .font(.system(size: 23, weight: .bold, design: .rounded))
                .tracking(-1.1)
                .foregroundColor(.primary)

            Spacer()

            Button {
                withAnimation { isSearchExpanded.toggle() }
                if !isSearchExpanded { model.query = "" }
            } label: {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 19, weight: .medium))
                    .foregroundColor(.primary)
                    .frame(width: 42, height: 42)
                    .contentShape(Circle())
            }
            .accessibilityLabel("Tìm kiếm")

            NavigationLink(destination: SettingsView()) {
                Image(systemName: "ellipsis")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.primary)
                    .frame(width: 36, height: 42)
            }
            .accessibilityLabel("Cài đặt nguồn")
        }
    }

    private var searchField: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass").foregroundColor(.secondary)
            TextField("Tìm kiếm trên YouTube", text: $model.query)
                .font(.body)
                .submitLabel(.search)
                .autocapitalization(.none)
                .disableAutocorrection(true)
                .onSubmit { Task { await model.search() } }
            if !model.query.isEmpty {
                Button {
                    model.query = ""
                    Task { await model.loadTrending() }
                } label: {
                    Image(systemName: "xmark.circle.fill").foregroundColor(.secondary)
                }
            }
            Button("Tìm") { Task { await model.search() } }
                .font(.subheadline.weight(.semibold))
                .foregroundColor(.red)
                .disabled(model.query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
        .padding(.horizontal, 14)
        .frame(height: 48)
        .background(Color(.secondarySystemBackground))
        .clipShape(Capsule())
    }

    private func errorCard(_ message: String) -> some View {
        VStack(alignment: .leading, spacing: 9) {
            Label("Không tải được nội dung", systemImage: "exclamationmark.triangle.fill")
                .font(.subheadline.weight(.semibold))
                .foregroundColor(.orange)
            Text(message).font(.footnote).foregroundColor(.secondary)
            Button("Thử lại") { Task { await reload() } }
                .font(.subheadline.weight(.semibold))
                .foregroundColor(.red)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func reload() async {
        if model.isSearching { await model.search() }
        else { await model.loadTrending() }
    }
}
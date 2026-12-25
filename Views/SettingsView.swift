import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var client: InvidiousClient
    @State private var customURL = ""
    @State private var errorMessage: String?
    @State private var showSaved = false

    var body: some View {
        Form {
            Section(header: Text("Nguồn Invidious công khai")) {
                ForEach(InvidiousClient.publicInstances, id: \.self) { instance in
                    Button {
                        choose(instance)
                    } label: {
                        HStack {
                            Text(hostName(instance))
                                .foregroundColor(.primary)
                            Spacer()
                            if client.selectedInstance == instance {
                                Image(systemName: "checkmark.circle.fill").foregroundColor(.accentColor)
                            }
                        }
                    }
                }
            }

            Section(header: Text("Nguồn tùy chỉnh"), footer: Text("Chỉ hỗ trợ địa chỉ HTTPS của một Invidious instance. Không cần cài server trên máy tính.")) {
                TextField("https://invidious.example.com", text: $customURL)
                    .textInputAutocapitalization(.never)
                    .disableAutocorrection(true)
                    .keyboardType(.URL)
                Button("Sử dụng nguồn này") {
                    choose(customURL)
                }
            }

            Section {
                HStack {
                    Text("Nguồn đang chọn")
                    Spacer()
                    Text(hostName(client.selectedInstance)).foregroundColor(.secondary)
                }
                if let lastUsed = client.lastUsedInstance {
                    HStack {
                        Text("Nguồn đã phản hồi gần nhất")
                        Spacer()
                        Text(hostName(lastUsed)).foregroundColor(.secondary)
                    }
                }
            }

            Section(footer: Text("Danh sách có thể thay đổi. Public instance có thể chặn kết nối, giới hạn tốc độ hoặc ngừng hoạt động bất cứ lúc nào.")) {
                Link("Danh sách instance chính thức", destination: URL(string: "https://docs.invidious.io/instances/")!)
            }
        }
        .navigationTitle("Cài đặt")
        .alert("Không thể lưu nguồn", isPresented: Binding(
            get: { errorMessage != nil },
            set: { if !$0 { errorMessage = nil } }
        )) {
            Button("Đóng", role: .cancel) { errorMessage = nil }
        } message: {
            Text(errorMessage ?? "")
        }
        .alert("Đã đổi nguồn", isPresented: $showSaved) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Ứng dụng sẽ sử dụng nguồn mới cho lần tải tiếp theo.")
        }
    }

    private func choose(_ value: String) {
        do {
            try client.selectInstance(value)
            showSaved = true
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func hostName(_ value: String) -> String {
        URL(string: value)?.host ?? value
    }
}
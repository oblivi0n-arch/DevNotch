import SwiftUI

struct AboutView: View {
    @StateObject private var store = ContributorsStore()

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 12) {
                Image(nsImage: NSApp.applicationIconImage)
                    .resizable()
                    .frame(width: 48, height: 48)
                VStack(alignment: .leading, spacing: 2) {
                    Text(Bundle.main.appName)
                        .font(.system(size: 15, weight: .semibold))
                    Text("Version \(Bundle.main.appVersion)")
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                }
            }

            Divider()

            Text("Contributors")
                .font(.system(size: 13, weight: .semibold))

            if store.isLoading {
                ProgressView().controlSize(.small)
            } else if store.contributors.isEmpty {
                Text("Failed to load contributors")
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            } else {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 64))], spacing: 12) {
                    ForEach(store.contributors) { c in
                        Link(destination: URL(string: c.htmlUrl)!) {
                            VStack(spacing: 4) {
                                AsyncImage(url: URL(string: c.avatarUrl)) { $0.resizable() }
                                    placeholder: { Circle().fill(Color.secondary.opacity(0.2)) }
                                    .frame(width: 40, height: 40)
                                    .clipShape(Circle())
                                Text(c.login)
                                    .font(.system(size: 10))
                                    .lineLimit(1)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(20)
        .frame(width: 340)
        .task { await store.load(owner: "oblivi0n-arch", repo: "DevNotch") }
    }
}

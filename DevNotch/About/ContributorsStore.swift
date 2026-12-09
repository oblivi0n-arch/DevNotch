import Foundation
import Combine

struct Contributor: Identifiable, Codable {
    let id: Int
    let login: String
    let avatarUrl: String
    let contributions: Int
    let htmlUrl: String

    enum CodingKeys: String, CodingKey {
        case id, login, contributions
        case avatarUrl = "avatar_url"
        case htmlUrl = "html_url"
    }
}

/// Loads the repository's contributors from the GitHub API for the About window.
@MainActor
final class ContributorsStore: ObservableObject {
    @Published var contributors: [Contributor] = []
    @Published var isLoading = false

    func load(owner: String, repo: String) async {
        isLoading = true
        defer { isLoading = false }
        guard let url = URL(string: "https://api.github.com/repos/\(owner)/\(repo)/contributors?per_page=100") else { return }
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            contributors = try JSONDecoder()
                .decode([Contributor].self, from: data)
                .sorted { $0.contributions > $1.contributions }
        } catch {
            print("Failed to fetch contributors: \(error)")
        }
    }
}

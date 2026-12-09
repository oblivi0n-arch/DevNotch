import Foundation

enum ChangelogCategory: String, CaseIterable {
    case added = "Added"
    case fixed = "Fixed"
    case performance = "Performance"
    case changed = "Changed"
    case other = "Other"

    static func category(for type: CommitType?) -> ChangelogCategory {
        switch type {
        case .feat: return .added
        case .fix: return .fixed
        case .perf: return .performance
        case .refactor, .style, .docs, .build, .ci, .chore: return .changed
        case .revert, .test, .none: return .other
        }
    }
}

struct ChangelogSection: Equatable, Identifiable {
    let category: ChangelogCategory
    let entries: [String]

    var id: String { category.rawValue }
    var title: String { category.rawValue }
}

/// What the model is asked for: one readable sentence per commit, nothing else.
struct ReleaseNotesDraft: Decodable {
    let entries: [String]

    static let jsonSchema: [String: Any] = [
        "type": "object",
        "properties": [
            "entries": ["type": "array", "items": ["type": "string"]]
        ],
        "required": ["entries"]
    ]
}

struct ReleaseNotes: Equatable {
    let sections: [ChangelogSection]

    var markdown: String {
        guard !sections.isEmpty else { return "No user-facing changes in this release." }

        return sections
            .map { section in
                (["### \(section.title)"] + section.entries.map { "- \($0)" }).joined(separator: "\n")
            }
            .joined(separator: "\n\n")
    }

    /// Groups rewritten entries by the type parsed from each commit. Falls back to the
    /// raw commit descriptions when the model returns a different number of entries
    /// than there are commits, which small models occasionally do.
    static func build(commits: [ParsedCommit], rewritten: [String]) -> ReleaseNotes {
        let texts = rewritten.count == commits.count
            ? rewritten
            : commits.map(\.description)

        var buckets: [ChangelogCategory: [String]] = [:]

        for (commit, text) in zip(commits, texts) {
            let entry = text.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !entry.isEmpty else { continue }
            buckets[ChangelogCategory.category(for: commit.type), default: []].append(entry)
        }

        let sections = ChangelogCategory.allCases.compactMap { category -> ChangelogSection? in
            guard let entries = buckets[category], !entries.isEmpty else { return nil }
            return ChangelogSection(category: category, entries: entries)
        }

        return ReleaseNotes(sections: sections)
    }

    static func bump(for commits: [ParsedCommit]) -> VersionBump {
        if commits.contains(where: \.isBreaking) { return .major }
        if commits.contains(where: { $0.type == .feat }) { return .minor }
        return .patch
    }
}

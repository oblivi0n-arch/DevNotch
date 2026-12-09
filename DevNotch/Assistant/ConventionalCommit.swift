import Foundation

/// A commit subject decomposed according to the Conventional Commits grammar.
/// The prefix already encodes the classification, so nothing about it needs to
/// be inferred by a language model.
struct ParsedCommit: Equatable {
    let subject: String
    let type: CommitType?
    let scope: String?
    let description: String
    let isBreaking: Bool

    private static let grammar: NSRegularExpression = {
        // <type>[(<scope>)][!]: <description>
        try! NSRegularExpression(pattern: #"^([a-zA-Z]+)(?:\(([^)]*)\))?(!)?:\s*(.+)$"#)
    }()

    static func parse(subject: String, body: String = "") -> ParsedCommit {
        let trimmed = subject.trimmingCharacters(in: .whitespacesAndNewlines)
        let breakingFooter = body.contains("BREAKING CHANGE")

        let range = NSRange(trimmed.startIndex..., in: trimmed)
        guard let match = Self.grammar.firstMatch(in: trimmed, range: range) else {
            return ParsedCommit(
                subject: trimmed,
                type: nil,
                scope: nil,
                description: trimmed,
                isBreaking: breakingFooter
            )
        }

        func group(_ index: Int) -> String? {
            guard let range = Range(match.range(at: index), in: trimmed) else { return nil }
            return String(trimmed[range])
        }

        return ParsedCommit(
            subject: trimmed,
            type: group(1).map { $0.lowercased() }.flatMap(CommitType.init(rawValue:)),
            scope: group(2),
            description: group(4) ?? trimmed,
            isBreaking: group(3) != nil || breakingFooter
        )
    }
}

enum VersionBump: String, CaseIterable, Hashable {
    case major
    case minor
    case patch
}

struct SemanticVersion: Equatable {
    var major: Int
    var minor: Int
    var patch: Int

    var tagName: String { "v\(major).\(minor).\(patch)" }

    init(major: Int, minor: Int, patch: Int) {
        self.major = major
        self.minor = minor
        self.patch = patch
    }

    init?(tag: String) {
        let withoutPrefix = tag.hasPrefix("v") ? String(tag.dropFirst()) : tag
        let core = withoutPrefix.split(separator: "-", maxSplits: 1).first.map(String.init) ?? withoutPrefix
        let parts = core.split(separator: ".")

        guard parts.count == 3,
              let major = Int(parts[0]),
              let minor = Int(parts[1]),
              let patch = Int(parts[2]) else { return nil }

        self.init(major: major, minor: minor, patch: patch)
    }

    func bumped(_ bump: VersionBump) -> SemanticVersion {
        switch bump {
        case .major:
            return SemanticVersion(major: major + 1, minor: 0, patch: 0)
        case .minor:
            return SemanticVersion(major: major, minor: minor + 1, patch: 0)
        case .patch:
            return SemanticVersion(major: major, minor: minor, patch: patch + 1)
        }
    }

    static func next(after lastTag: String?, bump: VersionBump) -> SemanticVersion {
        guard let lastTag, let current = SemanticVersion(tag: lastTag) else {
            return SemanticVersion(major: 0, minor: 1, patch: 0)
        }
        return current.bumped(bump)
    }
}

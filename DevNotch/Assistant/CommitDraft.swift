import Foundation

enum CommitType: String, Codable, CaseIterable {
    case feat, fix, docs, style, refactor, perf, test, chore, build, ci, revert
}

struct CommitDraft: Decodable {
    let type: CommitType
    let scope: String
    let summary: String
    let body: String
    let breakingChange: String

    static let jsonSchema: [String: Any] = [
        "type": "object",
        "properties": [
            "type": ["type": "string", "enum": CommitType.allCases.map(\.rawValue)],
            "scope": ["type": "string"],
            "summary": ["type": "string"],
            "body": ["type": "string"],
            "breakingChange": ["type": "string"]
        ],
        "required": ["type", "scope", "summary", "body", "breakingChange"]
    ]

    var subjectLine: String {
        renderedMessage.split(separator: "\n", maxSplits: 1).first.map(String.init) ?? ""
    }

    var renderedMessage: String {
        var header = type.rawValue

        let cleanScope = scope.trimmingCharacters(in: .whitespacesAndNewlines)
        if !cleanScope.isEmpty {
            header += "(\(cleanScope))"
        }

        var subject = summary.trimmingCharacters(in: .whitespacesAndNewlines)
        while subject.count > 1 && subject.hasSuffix(".") {
            subject.removeLast()
        }
        if let first = subject.first, first.isUppercase {
            subject.replaceSubrange(subject.startIndex...subject.startIndex, with: first.lowercased())
        }
        header += ": \(subject)"

        var parts = [header]

        let cleanBody = body.trimmingCharacters(in: .whitespacesAndNewlines)
        if !cleanBody.isEmpty {
            parts.append(cleanBody)
        }

        let breaking = breakingChange.trimmingCharacters(in: .whitespacesAndNewlines)
        if !breaking.isEmpty {
            parts.append("BREAKING CHANGE: \(breaking)")
        }

        return parts.joined(separator: "\n\n")
    }
}

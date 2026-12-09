import Foundation

enum GitCommitError: LocalizedError {
    case noRepo
    case emptyMessage
    case writeFailed
    case commitFailed(String)
    
    var errorDescription: String? {
        switch self {
        case .noRepo:
            return "No active git repository"
        case .emptyMessage:
            return "Commit message is empty"
        case .writeFailed:
            return "Could not write the commit message to a temp file"
        case .commitFailed(let details):
            return details.isEmpty ? "git commit failed" : details
        }
    }
}

enum GitTagError: LocalizedError {
    case noRepo
    case emptyName
    case invalidName(String)
    case tagExists(String)
    case writeFailed
    case tagFailed(String)
    
    var errorDescription: String? {
        switch self {
        case .noRepo:
            return "No active git repository"
        case .emptyName:
            return "Tag name is empty"
        case .invalidName(let name):
            return "\"\(name)\" is not a valid semantic version tag"
        case .tagExists(let name):
            return "Tag \"\(name)\" already exists"
        case .writeFailed:
            return "Could not write the tag message to a temp file"
        case .tagFailed(let details):
            return details.isEmpty ? "git tag failed" : details
        }
    }
}

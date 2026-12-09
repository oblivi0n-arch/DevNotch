import Foundation

/// Snapshot of the active repository, as shown in the notch.
struct GitStatus: Equatable {
    var branch: String = ""
    var stagedCount: Int = 0
    var modifiedCount: Int = 0
    var untrackedCount: Int = 0
    var conflictedCount: Int = 0
    var lastTag: String = ""
    var repoPath: String = ""
    var isValidRepo: Bool = false
    var hasUpstream: Bool = false
    var aheadCount: Int = 0
    var behindCount: Int = 0
    var operation: GitOperation = .none
    var operationProgress: String = ""
    var lastCommitSubject: String = ""
    var lastCommitRelative: String = ""
    var remoteBranches: [RemoteBranchInfo] = []
    var collisions: [FileCollision] = []
    
    var totalChanges: Int {
        stagedCount + modifiedCount + untrackedCount + conflictedCount
    }
    
    var isDirty: Bool { totalChanges > 0 }
    
    var needsAttention: Bool {
        conflictedCount > 0 || operation != .none || !collisions.isEmpty || (behindCount > 0 && isDirty)
    }
}

enum GitOperation: String, Equatable {
    case none
    case rebasing
    case merging
    case cherryPicking
    case reverting
    case bisecting
    
    var label: String? {
        switch self {
        case .none: return nil
        case .rebasing: return "REBASING"
        case .merging: return "MERGING"
        case .cherryPicking: return "CHERRY-PICKING"
        case .reverting: return "REVERTING"
        case .bisecting: return "BISECTING"
        }
    }
}

struct RemoteBranchInfo: Equatable, Identifiable {
    let name: String
    let author: String
    let relativeDate: String
    let committedAt: Date
    let sha: String
    
    var id: String { name }
}

struct FileCollision: Equatable, Identifiable {
    let branch: String
    let author: String
    let files: [String]
    
    var id: String { branch }
}

extension Agent.Session {
    public enum State: Swift.String, Codable, Sendable {
        case working, idle, waitingForUser, paused, inactive, unknown
    }
}

extension Agent.Session.State {
    var rank: Int {
        switch self {
        case .waitingForUser: 0
        case .working: 1
        case .paused: 2
        case .unknown: 3
        case .idle: 4
        case .inactive: 5
        }
    }
}

public import Time

extension Agent {
    public struct Transcript: Equatable, Sendable {
        public var session: Session
        public var turn: Swift.String?

        public var changed: Time.Instant?

        public var recorded: Time.Instant?

        public init(session: Session, turn: Swift.String? = nil, changed: Time.Instant? = nil, recorded: Time.Instant? = nil) {
            self.session = session
            self.turn = turn
            self.changed = changed
            self.recorded = recorded
        }
    }
}

extension Agent.Transcript: Swift.Hashable {}

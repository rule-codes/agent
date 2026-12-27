extension Agent.Session {
    public struct Provider: RawRepresentable, Equatable, Hashable, Sendable, Codable {
        public let rawValue: Swift.String

        public init(rawValue: Swift.String) {
            self.rawValue = rawValue
        }
    }
}

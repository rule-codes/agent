public import File_System
public import Kernel
public import Time

extension Agent {
    public struct Session: Equatable, Hashable, Sendable, Identifiable {
        public var id: ID
        public var provider: Provider
        public var title: Swift.String
        public var directory: File.Directory?
        public var state: State
        public var updated: Time.Instant
        public var process: Kernel.Process.ID?

        public var basis: Swift.String

        public init(
            id: ID,
            provider: Provider,
            title: Swift.String,
            directory: File.Directory? = nil,
            state: State = .unknown,
            updated: Time.Instant,
            process: Kernel.Process.ID? = nil,
            basis: Swift.String
        ) {
            self.id = id
            self.provider = provider
            self.title = title
            self.directory = directory
            self.state = state
            self.updated = updated
            self.process = process
            self.basis = basis
        }
    }
}

extension Agent.Session {
    public func fresh(at now: Time.Instant) -> Self {
        var result = self
        if process == nil, state == .working || state == .waitingForUser {
            if now.duration(to: updated) < .seconds(-120) || now.duration(to: updated) > .seconds(5) {
                result.state = .unknown
            }
        }
        return result
    }
}

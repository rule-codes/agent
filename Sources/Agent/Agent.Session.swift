public import File_System
public import Kernel
import Product_Macro
public import Time

extension Agent {
    @Memberwise
    public struct Session: Equatable, Hashable, Sendable, Identifiable {
        public var id: ID
        public var provider: Provider
        public var title: Swift.String
        public var directory: File.Directory?
        public var state: State = .unknown
        public var updated: Time.Instant
        public var process: Kernel.Process.ID?

        public var basis: Swift.String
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

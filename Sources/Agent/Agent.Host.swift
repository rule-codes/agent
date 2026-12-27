public import Kernel
public import Time

extension Agent {
    public struct Host: Equatable, Hashable, Sendable {
        public var process: Kernel.Process.ID
        public var started: Time.Instant
        public var provider: Session.Provider

        public init(process: Kernel.Process.ID, started: Time.Instant, provider: Session.Provider) {
            self.process = process
            self.started = started
            self.provider = provider
        }
    }
}

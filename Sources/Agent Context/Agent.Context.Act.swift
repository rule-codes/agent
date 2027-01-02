#if Context
    public import Agent

    extension Agent.Context {
        public struct Act: RawRepresentable, Equatable, Hashable, Sendable {
            public let rawValue: Swift.String

            public init(rawValue: Swift.String) {
                self.rawValue = rawValue
            }
        }
    }
#endif

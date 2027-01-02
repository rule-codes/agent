#if Context
    public import Agent

    extension Agent.Context.Entry {
        public struct ID: RawRepresentable, Equatable, Hashable, Sendable {
            public let rawValue: Swift.String

            public init(rawValue: Swift.String) {
                self.rawValue = rawValue
            }
        }
    }
#endif

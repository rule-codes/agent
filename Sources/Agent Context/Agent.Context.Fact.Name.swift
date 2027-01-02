#if Context
    public import Agent

    extension Agent.Context.Fact {
        public struct Name: RawRepresentable, Equatable, Hashable, Sendable {
            public let rawValue: Swift.String

            public init(rawValue: Swift.String) {
                self.rawValue = rawValue
            }
        }
    }

    extension Agent.Context.Fact.Name {
        public static let act = Self(rawValue: "act")
    }
#endif

#if Context
    public import Agent
    import Product_Macro

    extension Agent.Context {
        @Memberwise
        public struct Fact: Equatable, Hashable, Sendable {
            public let name: Name
            public let value: Swift.String
        }
    }

    extension Agent.Context.Fact {
        public init(_ act: Agent.Context.Act) {
            self.init(name: .act, value: act.rawValue)
        }
    }
#endif

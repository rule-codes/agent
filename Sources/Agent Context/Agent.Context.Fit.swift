#if Context
    public import Agent
    import Product_Macro

    extension Agent.Context {
        @Memberwise
        public struct Fit: Equatable, Hashable, Sendable {
            public let entry: Entry
            public let reasons: [Reason]
        }
    }

    extension Agent.Context.Fit {
        public var isUnknown: Swift.Bool {
            reasons.allSatisfy(\.isUnknown)
        }
    }
#endif

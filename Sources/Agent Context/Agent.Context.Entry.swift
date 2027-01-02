#if Context
    public import Agent
    public import Logic
    import Product_Macro

    extension Agent.Context {
        @Memberwise
        public struct Entry: Equatable, Hashable, Sendable, Identifiable {
            public let id: ID
            public let version: Version
            public let text: Swift.String
            public let condition: Logic.Formula<Fact>
            public let delivery: Delivery
        }
    }
#endif

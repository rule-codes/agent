#if Context
    public import Agent
    import Product_Macro
    public import Time

    extension Agent.Context {
        @Memberwise
        public struct Situation: Equatable, Hashable, Sendable {
            public let moment: Moment
            public let recipient: Recipient
            public let summarized: Time.Instant?
            public let shared: Place
            public let places: [Place]
        }
    }
#endif

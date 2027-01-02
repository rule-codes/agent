#if Context
    public import Agent
    import Product_Macro

    extension Agent.Context {
        @Memberwise
        public struct Recipient: Equatable, Hashable, Sendable {
            public let session: Agent.Session.ID
            public let subagent: Subagent?
        }
    }
#endif

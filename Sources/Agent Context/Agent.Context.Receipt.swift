#if Context
    public import Agent
    import Product_Macro
    public import Time

    extension Agent.Context {
        @Memberwise
        public struct Receipt: Equatable, Hashable, Sendable {
            public let entry: Entry.ID
            public let version: Entry.Version
            public let recipient: Recipient
            public let time: Time.Instant
        }
    }

    extension Agent.Context.Receipt {
        public func counts(in situation: Agent.Context.Situation) -> Swift.Bool {
            guard recipient == situation.recipient else { return false }
            guard let summarized = situation.summarized else { return true }
            return time > summarized
        }
    }
#endif

#if Context
    public import Agent
    public import Interface

    extension Agent.Context {
        @Interface(inputConformances: ["Swift.Equatable", "Swift.Sendable"])
        public struct Entries: Entries.Interface, Sendable {
            public protocol Interface {
                func select(
                    in situation: Agent.Context.Situation,
                    receipts: [Agent.Context.Receipt]
                ) async throws(Agent.Context.Failure) -> Agent.Context.Selection
            }
        }
    }

    extension Agent.Context.Entries {
        public init(holding entries: [Agent.Context.Entry]) {
            self.init(select: { input throws(Agent.Context.Failure) in
                guard !entries.isEmpty else { throw .empty }
                return Agent.Context.Selection(from: entries, in: input.situation, receipts: input.receipts)
            })
        }
    }
#endif

#if Context
    public import Agent
    public import Agent_Context

    extension Agent.Context.Entries {
        public enum Laws {}
    }

    extension Agent.Context.Entries.Laws {
        public static func once(
            _ entries: Agent.Context.Entries,
            in situation: Agent.Context.Situation,
            receipts: [Agent.Context.Receipt]
        ) async throws(Agent.Context.Failure) -> Bool {
            let selection = try await entries.select(in: situation, receipts: receipts)
            let placed = selection.fits.map(\.entry.id) + selection.received + selection.omitted
            return Set(placed).count == placed.count
        }
    }
#endif

#if Context
    public import Agent
    import Product_Macro

    extension Agent.Context {
        @Memberwise
        public struct Selection: Equatable, Hashable, Sendable {
            public let fits: [Fit]
            public let received: [Entry.ID]
            public let omitted: [Entry.ID]
        }
    }

    extension Agent.Context.Selection {
        public init(
            from entries: [Agent.Context.Entry],
            in situation: Agent.Context.Situation,
            receipts: [Agent.Context.Receipt]
        ) {
            let places =
                situation.places.isEmpty
                ? [situation.shared]
                : situation.places.map { $0.union(situation.shared) }
            var versions: [Agent.Context.Entry.ID: Set<Agent.Context.Entry.Version>] = [:]
            if situation.moment != .asked {
                for receipt in receipts where receipt.counts(in: situation) {
                    versions[receipt.entry, default: []].insert(receipt.version)
                }
            }
            var fits: [Agent.Context.Fit] = []
            var received: [Agent.Context.Entry.ID] = []
            var omitted: [Agent.Context.Entry.ID] = []
            for entry in entries {
                let reasons =
                    entry.delivery.moments.contains(situation.moment)
                    ? places.compactMap { Agent.Context.Reason(entry, at: $0) }
                    : []
                if reasons.isEmpty {
                    omitted.append(entry.id)
                } else if entry.delivery != .each, versions[entry.id]?.contains(entry.version) == true {
                    received.append(entry.id)
                } else {
                    fits.append(Agent.Context.Fit(entry: entry, reasons: reasons))
                }
            }
            self.init(fits: fits, received: received, omitted: omitted)
        }
    }
#endif

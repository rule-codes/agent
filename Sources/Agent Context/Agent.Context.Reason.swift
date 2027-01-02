#if Context
    public import Agent
    import Logic
    import Product_Macro

    extension Agent.Context {
        @Memberwise
        public struct Reason: Equatable, Hashable, Sendable {
            public let place: Place
            public let facts: [Fact]
        }
    }

    extension Agent.Context.Reason {
        public init?(_ entry: Agent.Context.Entry, at place: Agent.Context.Place) {
            guard entry.condition(place.value(of:)) != false else { return nil }
            var seen: Set<Agent.Context.Fact> = []
            self.init(
                place: place,
                facts: entry.condition.deciding(place.value(of:)).filter { seen.insert($0).inserted }
            )
        }

        public var isUnknown: Swift.Bool {
            facts.contains { place.value(of: $0) == nil }
        }
    }
#endif

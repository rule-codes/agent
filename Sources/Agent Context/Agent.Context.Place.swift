#if Context
    public import Agent
    import Product_Macro

    extension Agent.Context {
        @Memberwise
        public struct Place: Equatable, Hashable, Sendable {
            public let facts: Set<Fact>
            public let settled: Set<Fact.Name>
        }
    }

    extension Agent.Context.Place {
        public init(complete facts: Set<Agent.Context.Fact>) {
            self.init(facts: facts, settled: Set(facts.map(\.name)))
        }

        public func value(of fact: Agent.Context.Fact) -> Swift.Bool? {
            facts.contains(fact) ? true : settled.contains(fact.name) ? false : nil
        }

        public func union(_ other: Self) -> Self {
            Self(facts: facts.union(other.facts), settled: settled.union(other.settled))
        }
    }
#endif

#if Context
    import Agent
    import Agent_Context
    import Testing

    @Suite struct `Agent.Context.Place Tests` {
        static let name = Agent.Context.Fact.Name(rawValue: "owner")
        static let ours = Agent.Context.Fact(name: name, value: "ours")
        static let other = Agent.Context.Fact(name: name, value: "other")
        static let push = Agent.Context.Fact(Agent.Context.Act(rawValue: "push"))
        static let commit = Agent.Context.Fact(Agent.Context.Act(rawValue: "commit"))

        @Test func `a fact of a settled name is true or false and every other fact is unknown`() {
            let place = Agent.Context.Place(complete: [Self.ours])
            #expect(place.value(of: Self.ours) == true)
            #expect(place.value(of: Self.other) == false)
            #expect(place.value(of: Self.push) == nil)
        }

        @Test func `a name settled without a fact makes its facts false`() {
            let place = Agent.Context.Place(facts: [], settled: [Self.name])
            #expect(place.value(of: Self.ours) == false)
        }

        @Test func `a known fact of a name that is not settled leaves its other facts unknown`() {
            let place = Agent.Context.Place(facts: [Self.push], settled: [])
            #expect(place.value(of: Self.push) == true)
            #expect(place.value(of: Self.commit) == nil)
        }

        @Test func `a union knows what either side knows`() {
            let place = Agent.Context.Place(complete: [Self.ours]).union(Agent.Context.Place(complete: [Self.push]))
            #expect(place == Agent.Context.Place(complete: [Self.ours, Self.push]))
            #expect(place.value(of: Self.commit) == false)
        }

        @Test func `an act is the fact named act`() {
            #expect(Self.push == Agent.Context.Fact(name: .act, value: "push"))
            #expect(Agent.Context.Fact.Name.act.rawValue == "act")
        }
    }
#endif

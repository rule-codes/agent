#if Context
    import Agent
    import Agent_Context
    import Logic
    import Testing
    import Time

    @Suite struct `Agent.Context.Selection Tests` {
        static let now = Time.Instant(secondsSinceUnixEpoch: 1_000_000)
        static let push = Agent.Context.Fact(Agent.Context.Act(rawValue: "push"))
        static let commit = Agent.Context.Fact(Agent.Context.Act(rawValue: "commit"))
        static let ours = Agent.Context.Fact(name: Agent.Context.Fact.Name(rawValue: "owner"), value: "ours")
        static let other = Agent.Context.Fact(name: Agent.Context.Fact.Name(rawValue: "owner"), value: "other")

        static func entry(
            _ id: Swift.String,
            _ condition: Logic.Formula<Agent.Context.Fact> = .always,
            version: Swift.String = "1",
            delivery: Agent.Context.Delivery = .hold
        ) -> Agent.Context.Entry {
            Agent.Context.Entry(
                id: Agent.Context.Entry.ID(rawValue: id),
                version: Agent.Context.Entry.Version(rawValue: version),
                text: "Text of \(id)",
                condition: condition,
                delivery: delivery
            )
        }

        static func recipient() throws -> Agent.Context.Recipient {
            Agent.Context.Recipient(
                session: try #require(Agent.Session.ID("00000000-0000-4000-8000-000000000001")),
                subagent: nil
            )
        }

        static func situation(
            _ moment: Agent.Context.Moment = .call,
            shared: Agent.Context.Place = Agent.Context.Place(complete: []),
            places: [Agent.Context.Place] = [],
            summarized: Time.Instant? = nil
        ) throws -> Agent.Context.Situation {
            Agent.Context.Situation(
                moment: moment,
                recipient: try recipient(),
                summarized: summarized,
                shared: shared,
                places: places
            )
        }

        static func receipt(_ entry: Agent.Context.Entry) throws -> Agent.Context.Receipt {
            Agent.Context.Receipt(entry: entry.id, version: entry.version, recipient: try recipient(), time: now)
        }

        @Test func `a selection names the facts that decided and no others`() throws {
            let entry = Self.entry("a", .all([.any([.atom(Self.push), .atom(Self.commit)]), .not(.atom(Self.other))]))
            let place = Agent.Context.Place(complete: [Self.push, Self.ours])
            let selection = Agent.Context.Selection(from: [entry], in: try Self.situation(places: [place]), receipts: [])
            #expect(selection.fits.map(\.entry) == [entry])
            #expect(selection.fits.map(\.reasons) == [[Agent.Context.Reason(place: place, facts: [Self.push, Self.other])]])
            #expect(selection.fits.map(\.isUnknown) == [false])
        }

        @Test func `a fact that decides twice is named once`() throws {
            let entry = Self.entry("a", .all([.atom(Self.push), .any([.atom(Self.push)])]))
            let shared = Agent.Context.Place(complete: [Self.push])
            let selection = Agent.Context.Selection(from: [entry], in: try Self.situation(shared: shared), receipts: [])
            #expect(selection.fits.flatMap(\.reasons).map(\.facts) == [[Self.push]])
        }

        @Test func `an entry whose condition is unknown is given and marked, with the facts that are not known`() throws {
            let entry = Self.entry("a", .all([.atom(Self.push), .atom(Self.ours)]))
            let shared = Agent.Context.Place(complete: [Self.push])
            let selection = Agent.Context.Selection(from: [entry], in: try Self.situation(shared: shared), receipts: [])
            #expect(selection.fits.map(\.isUnknown) == [true])
            #expect(selection.fits.flatMap(\.reasons).map(\.facts) == [[Self.ours]])
        }

        @Test func `an entry that surely fits one place is not marked for another that is unknown`() throws {
            let entry = Self.entry("a", .atom(Self.ours))
            let known = Agent.Context.Place(complete: [Self.ours])
            let refused = Agent.Context.Place(complete: [Self.other])
            let unknown = Agent.Context.Place(facts: [], settled: [])
            let situation = try Self.situation(places: [unknown, refused, known])
            let fit = try #require(Agent.Context.Selection(from: [entry], in: situation, receipts: []).fits.first)
            #expect(fit.reasons.map(\.place.facts) == [[], [Self.ours]])
            #expect(fit.reasons.map(\.isUnknown) == [true, false])
            #expect(!fit.isUnknown)
        }

        @Test func `facts of two places do not fit an entry together, and shared facts join each place`() throws {
            let entry = Self.entry("a", .all([.atom(Self.push), .atom(Self.ours)]))
            let owner = Agent.Context.Place(complete: [Self.ours, Self.commit])
            let act = Agent.Context.Place(complete: [Self.other, Self.push])
            let apart = try Self.situation(places: [owner, act])
            #expect(Agent.Context.Selection(from: [entry], in: apart, receipts: []).omitted == [entry.id])
            let joined = try Self.situation(
                shared: Agent.Context.Place(complete: [Self.push]),
                places: [Agent.Context.Place(complete: [Self.ours]), Agent.Context.Place(complete: [Self.other])]
            )
            let selection = Agent.Context.Selection(from: [entry], in: joined, receipts: [])
            #expect(selection.fits.flatMap(\.reasons).map(\.place.facts) == [[Self.push, Self.ours]])
        }

        @Test func `a receipt of this version counts and one of another version does not`() throws {
            let old = Self.entry("a", version: "1")
            let new = Self.entry("a", version: "2")
            let situation = try Self.situation()
            let receipts = [try Self.receipt(old)]
            let same = Agent.Context.Selection(from: [old], in: situation, receipts: receipts)
            #expect(same.fits.isEmpty && same.received == [old.id])
            let changed = Agent.Context.Selection(from: [new], in: situation, receipts: receipts)
            #expect(changed.fits.map(\.entry) == [new] && changed.received.isEmpty)
        }

        @Test func `a receipt from before a summary does not count`() throws {
            let entry = Self.entry("a")
            let receipts = [try Self.receipt(entry)]
            let after = try Self.situation(summarized: Self.now + .seconds(1))
            #expect(Agent.Context.Selection(from: [entry], in: after, receipts: receipts).fits.map(\.entry) == [entry])
            let before = try Self.situation(summarized: Self.now - .seconds(1))
            #expect(Agent.Context.Selection(from: [entry], in: before, receipts: receipts).received == [entry.id])
        }

        @Test func `each moment gives the entries delivered at it, and a question gives all`() throws {
            let entries = Agent.Context.Delivery.allCases.map { Self.entry("\($0)", delivery: $0) }
            let expected: [Agent.Context.Moment: [Agent.Context.Delivery]] = [
                .session: [.start],
                .subagent: [.start],
                .call: [.hold, .each],
                .result: [.after],
                .summary: [.summary],
                .asked: [.start, .hold, .each, .after, .summary],
            ]
            for moment in Agent.Context.Moment.allCases {
                let selection = Agent.Context.Selection(from: entries, in: try Self.situation(moment), receipts: [])
                #expect(selection.fits.map(\.entry.delivery) == expected[moment])
                #expect(selection.fits.count + selection.omitted.count == entries.count)
            }
        }

        @Test func `an entry for each act, and an answer to a question, come again despite a receipt`() throws {
            let each = Self.entry("each", delivery: .each)
            let hold = Self.entry("hold")
            let receipts = [try Self.receipt(each), try Self.receipt(hold)]
            let call = Agent.Context.Selection(from: [each, hold], in: try Self.situation(), receipts: receipts)
            #expect(call.fits.map(\.entry) == [each] && call.received == [hold.id])
            let asked = Agent.Context.Selection(from: [each, hold], in: try Self.situation(.asked), receipts: receipts)
            #expect(asked.fits.map(\.entry) == [each, hold])
        }

        @Test func `every entry is a fit, received or left out`() throws {
            let fit = Self.entry("fit", .atom(Self.push))
            let received = Self.entry("received")
            let refused = Self.entry("refused", .atom(Self.commit))
            let never = Self.entry("never", .never)
            let selection = Agent.Context.Selection(
                from: [fit, received, refused, never],
                in: try Self.situation(shared: Agent.Context.Place(complete: [Self.push])),
                receipts: [try Self.receipt(received)]
            )
            #expect(selection.fits.map(\.entry) == [fit])
            #expect(selection.received == [received.id])
            #expect(selection.omitted == [refused.id, never.id])
        }
    }
#endif

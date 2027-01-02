#if Context
    import Agent
    import Agent_Context
    import Agent_Test_Support
    import Logic
    import Testing

    @Suite struct `Agent.Context.Entries Tests` {
        static func situation() throws -> Agent.Context.Situation {
            Agent.Context.Situation(
                moment: .session,
                recipient: Agent.Context.Recipient(
                    session: try #require(Agent.Session.ID("00000000-0000-4000-8000-000000000001")),
                    subagent: nil
                ),
                summarized: nil,
                shared: Agent.Context.Place(complete: []),
                places: []
            )
        }

        static func entry(_ id: Swift.String) -> Agent.Context.Entry {
            Agent.Context.Entry(
                id: Agent.Context.Entry.ID(rawValue: id),
                version: Agent.Context.Entry.Version(rawValue: "1"),
                text: "Text",
                condition: .always,
                delivery: .start
            )
        }

        @Test func `a selection that places each entry once holds`() async throws {
            let entries = Agent.Context.Entries(holding: [Self.entry("a"), Self.entry("b")])
            #expect(try await Agent.Context.Entries.Laws.once(entries, in: try Self.situation(), receipts: []))
        }

        @Test func `a selection that places an entry twice does not hold`() async throws {
            let entries = Agent.Context.Entries(holding: [Self.entry("a"), Self.entry("a")])
            #expect(try await !Agent.Context.Entries.Laws.once(entries, in: try Self.situation(), receipts: []))
        }

        @Test func `held entries answer the selection from them`() async throws {
            let entry = Self.entry("a")
            let selection = try await Agent.Context.Entries(holding: [entry]).select(in: try Self.situation(), receipts: [])
            #expect(selection == Agent.Context.Selection(from: [entry], in: try Self.situation(), receipts: []))
            #expect(selection.fits.map(\.entry) == [entry])
        }

        @Test func `no entries at all is a failure and never an empty selection`() async throws {
            let situation = try Self.situation()
            await #expect(throws: Agent.Context.Failure.empty) {
                try await Agent.Context.Entries(holding: []).select(in: situation, receipts: [])
            }
        }
    }
#endif

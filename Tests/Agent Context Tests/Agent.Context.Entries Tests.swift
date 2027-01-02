#if Context
    import Agent
    import Agent_Context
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

        @Test func `held entries answer the selection from them`() async throws {
            let entry = Agent.Context.Entry(
                id: Agent.Context.Entry.ID(rawValue: "a"),
                version: Agent.Context.Entry.Version(rawValue: "1"),
                text: "Text",
                condition: .always,
                delivery: .start
            )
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

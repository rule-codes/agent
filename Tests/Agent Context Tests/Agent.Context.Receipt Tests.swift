#if Context
    import Agent
    import Agent_Context
    import Testing
    import Time

    @Suite struct `Agent.Context.Receipt Tests` {
        static let now = Time.Instant(secondsSinceUnixEpoch: 1_000_000)

        static func receipt(_ recipient: Agent.Context.Recipient, _ time: Time.Instant = now) -> Agent.Context.Receipt {
            Agent.Context.Receipt(
                entry: Agent.Context.Entry.ID(rawValue: "a"),
                version: Agent.Context.Entry.Version(rawValue: "1"),
                recipient: recipient,
                time: time
            )
        }

        static func situation(_ recipient: Agent.Context.Recipient, summarized: Time.Instant?) -> Agent.Context.Situation {
            Agent.Context.Situation(
                moment: .call,
                recipient: recipient,
                summarized: summarized,
                shared: Agent.Context.Place(complete: []),
                places: []
            )
        }

        @Test func `a receipt counts only after the last summary`() throws {
            let session = try #require(Agent.Session.ID("00000000-0000-4000-8000-000000000001"))
            let recipient = Agent.Context.Recipient(session: session, subagent: nil)
            let receipt = Self.receipt(recipient)
            #expect(receipt.counts(in: Self.situation(recipient, summarized: nil)))
            #expect(receipt.counts(in: Self.situation(recipient, summarized: Self.now - .seconds(1))))
            #expect(!receipt.counts(in: Self.situation(recipient, summarized: Self.now)))
            #expect(!receipt.counts(in: Self.situation(recipient, summarized: Self.now + .seconds(1))))
        }

        @Test func `a receipt counts only for the session or subagent that received`() throws {
            let first = try #require(Agent.Session.ID("00000000-0000-4000-8000-000000000001"))
            let second = try #require(Agent.Session.ID("00000000-0000-4000-8000-000000000002"))
            let subagent = Agent.Context.Recipient.Subagent(rawValue: "one")
            let recipients = [
                Agent.Context.Recipient(session: first, subagent: nil),
                Agent.Context.Recipient(session: first, subagent: subagent),
                Agent.Context.Recipient(session: second, subagent: nil),
            ]
            for recipient in recipients {
                let counted = recipients.filter { Self.receipt($0).counts(in: Self.situation(recipient, summarized: nil)) }
                #expect(counted == [recipient])
            }
        }
    }
#endif

import Agent
import Agent_Test_Support
import Standard_Library_Extensions_Test_Support
import Testing

@Suite(.hang) struct `Agent.Sessions.Laws Tests` {
    static func reading(_ ids: [Swift.String]) throws -> Agent.Sessions {
        let read = try ids.map { text in
            Agent.Session(
                id: try #require(Agent.Session.ID(text)),
                provider: .init(rawValue: "example"),
                title: text,
                state: .idle,
                updated: .init(secondsSinceUnixEpoch: 0),
                basis: "fixture"
            )
        }
        return Agent.Sessions { _ in
            AsyncStream { continuation in
                continuation.yield(read)
                continuation.finish()
            }
        }
    }

    @Test func `a reading that names each session once is distinct`() async throws {
        let sessions = try Self.reading(["00000000-0000-4000-8000-000000000001", "00000000-0000-4000-8000-000000000002"])
        #expect(await Agent.Sessions.Laws.distinct(sessions))
    }

    @Test func `a reading that names a session twice is not distinct`() async throws {
        let sessions = try Self.reading(["00000000-0000-4000-8000-000000000001", "00000000-0000-4000-8000-000000000001"])
        #expect(await !Agent.Sessions.Laws.distinct(sessions))
    }
}

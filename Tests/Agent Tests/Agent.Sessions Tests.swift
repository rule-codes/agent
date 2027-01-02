import Agent
import Agent_Test_Support
import Standard_Library_Extensions_Test_Support
import Testing

@Suite(.hang) struct `Agent.Sessions Tests` {
    struct Cancelled: _Concurrency::Clock {
        struct Instant: InstantProtocol {
            var offset: Duration

            func advanced(by duration: Duration) -> Instant { Instant(offset: offset + duration) }
            func duration(to other: Instant) -> Duration { other.offset - offset }
            static func < (lhs: Instant, rhs: Instant) -> Bool { lhs.offset < rhs.offset }
        }

        var now: Instant { Instant(offset: .zero) }
        var minimumResolution: Duration { .zero }

        func sleep(until deadline: Instant, tolerance: Duration?) async throws {
            throw CancellationError()
        }
    }

    @Test func `polling yields what it read, and ends once its sleep is cancelled`() async throws {
        let id = try #require(Agent.Session.ID("00000000-0000-4000-8000-000000000001"))
        let sessions = Agent.Sessions.polling("Fixture", clock: Cancelled()) { title, now in
            [Agent.Session(id: id, provider: .init(rawValue: "example"), title: title, state: .idle, updated: now, basis: "fixture")]
        }
        var titles: [[Swift.String]] = []
        for await batch in sessions() { titles.append(batch.map(\.title)) }
        #expect(titles == [["Fixture"]])
    }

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

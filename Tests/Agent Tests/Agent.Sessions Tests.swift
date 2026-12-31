import Agent
import Standard_Library_Extensions_Test_Support
import Testing

@Suite(.hang) struct `Agent.Sessions Tests` {
    struct Cancelled: _Concurrency::Clock {
        var now: ContinuousClock.Instant { ContinuousClock().now }
        var minimumResolution: Duration { .zero }

        func sleep(until deadline: ContinuousClock.Instant, tolerance: Duration?) async throws {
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
}

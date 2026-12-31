import Agent
import Foundation
import Testing

@Suite struct `Agent.Session Tests` {
    static let now = Time.Instant(secondsSinceUnixEpoch: 1_000_000)
    static let provider = Agent.Session.Provider(rawValue: "example")

    static func session(state: Agent.Session.State, updated: Time.Instant, process: Int32? = nil) throws -> Agent.Session {
        Agent.Session(
            id: try #require(Agent.Session.ID("00000000-0000-4000-8000-000000000001")),
            provider: provider,
            title: "Fixture",
            directory: Agent.Session.directory("/project"),
            state: state,
            updated: updated,
            process: process.map { Kernel.Process.ID(rawValue: $0) },
            basis: "fixture"
        )
    }

    @Test func `a working session without a process goes unknown once it is stale`() throws {
        let session = try Self.session(state: .working, updated: Self.now - .seconds(121))
        #expect(session.fresh(at: Self.now).state == .unknown)
        #expect(session.fresh(at: Self.now - .seconds(2)).state == .working)
        let running = try Self.session(state: .working, updated: Self.now - .seconds(121), process: 42)
        #expect(running.fresh(at: Self.now).state == .working)
    }

    @Test func `what waits for a person comes first, then the newest`() throws {
        let waiting = try Self.session(state: .waitingForUser, updated: Self.now - .seconds(9))
        let old = try Self.session(state: .working, updated: Self.now - .seconds(9))
        let new = try Self.session(state: .working, updated: Self.now)
        #expect([old, new, waiting].sorted(by: Agent.Session.precedes) == [waiting, new, old])
    }

    @Test func `a title is one line, bounded and never empty`() {
        #expect(Agent.Session.title(cleaning: "  Fix the\nbuild  ") == "Fix the build")
        #expect(Agent.Session.title(cleaning: " \n ") == "Unnamed session")
        #expect(Agent.Session.title(cleaning: Swift.String(repeating: "a", count: 200)).count == 160)
    }

    @Test func `an old runtime record cannot claim a reused process number`() throws {
        let session = try Self.session(state: .idle, updated: Self.now - .seconds(100), process: 42)
        let directory = Agent.Directory([session], at: Self.now)
        #expect(directory.session(for: [.runtime(process: .init(42), started: Self.now)]) == nil)
        #expect(directory.session(for: [.runtime(process: .init(42), started: Self.now - .seconds(200))])?.id == session.id)
        #expect(directory.session(for: [.inherited(session.id)])?.id == session.id)
    }

    @Test func `a session decoded from its encoding is the session`() throws {
        let running = try Self.session(state: .working, updated: Self.now, process: 42)
        var bare = try Self.session(state: .idle, updated: Self.now)
        bare.directory = nil
        #expect(try JSONDecoder().decode([Agent.Session].self, from: JSONEncoder().encode([running, bare])) == [running, bare])
    }

    @Test func `the first of two records of one session is the one a directory keeps`() throws {
        let first = try Self.session(state: .idle, updated: Self.now)
        let second = try Self.session(state: .working, updated: Self.now)
        #expect(Agent.Directory([first, second], at: Self.now).session(for: [.inherited(first.id)])?.state == .idle)
    }

    @Test func `a host keeps its process, start and provider`() {
        let host = Agent.Host(process: .init(42), started: Self.now, provider: Self.provider)
        #expect(host.process == .init(42) && host.started == Self.now && host.provider == Self.provider)
    }
}

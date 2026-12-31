import Agent
import Foundation
import Testing

@Suite struct `Agent.Session.ID Tests` {
    static let a = "00000000-0000-4000-8000-00000000000a"
    static let b = "00000000-0000-4000-8000-00000000000b"
    static let names = ["FIRST_SESSION", "SECOND_SESSION"]

    @Test func `an identifier is a hyphenated UUID, in lower case however it was written`() {
        #expect(Agent.Session.ID(Self.a.uppercased())?.description == Self.a)
        #expect(Agent.Session.ID("not-a-uuid") == nil)
    }

    @Test func `an environment names its session only when every identity agrees`() {
        let id = Agent.Session.ID(Self.a)
        #expect(Agent.Session.ID.inherited(from: ["PATH=/bin", "FIRST_SESSION=\(Self.a.uppercased())"], naming: Self.names) == id)
        #expect(Agent.Session.ID.inherited(from: ["SECOND_SESSION=\(Self.a)", "FIRST_SESSION=\(Self.a)"], naming: Self.names) == id)
        #expect(Agent.Session.ID.inherited(from: ["FIRST_SESSION=\(Self.a)", "SECOND_SESSION=\(Self.b)"], naming: Self.names) == nil)
        #expect(Agent.Session.ID.inherited(from: ["FIRST_SESSION=not-a-uuid"], naming: Self.names) == nil)
    }

    @Test func `an identifier is encoded as its text, and other text is none`() throws {
        let id = try #require(Agent.Session.ID(Self.a))
        #expect(try JSONDecoder().decode([Agent.Session.ID].self, from: JSONEncoder().encode([id])) == [id])
        #expect(try JSONDecoder().decode([Swift.String].self, from: JSONEncoder().encode([id])) == [Self.a])
        #expect(throws: DecodingError.self) { try JSONDecoder().decode([Agent.Session.ID].self, from: Data(#"["not-a-uuid"]"#.utf8)) }
    }
}

import Agent
import File_System_Test_Support
import Testing

@Suite struct `Agent.Transcript.Reader Tests` {
    static let id = "00000000-0000-4000-8000-000000000001"

    static func reader(_ folder: File.Directory, age: Duration? = nil) -> Agent.Transcript.Reader {
        Agent.Transcript.Reader(
            folder: folder,
            provider: .init(rawValue: "example"),
            state: .unknown,
            basis: "fixture",
            age: age
        ) { line, transcript in
            switch line {
            case [Byte](utf8: "working"): transcript.session.state = .working
            case [Byte](utf8: "idle"): transcript.session.state = .idle
            default: break
            }
        }
    }

    static func now() -> Time.Instant { Time.Instant.realtime() }

    @Test func `a transcript's appended lines change its session`() throws {
        try File.Directory.temporary { folder in
            let path = folder.path / "rollout-\(Self.id).jsonl"
            try File(path).write.atomic([Byte](utf8: "working\nid").span)
            var reader = Self.reader(folder)
            #expect(reader.read(at: Self.now()).map(\.state) == [.working])
            try File(path).write.append([Byte](utf8: "le\n").span)
            #expect(reader.read(at: Self.now()).map(\.state) == [.idle])
        }
    }

    @Test func `more appended than is read leaves the state unknown`() throws {
        try File.Directory.temporary { folder in
            let path = folder.path / "\(Self.id).jsonl"
            try File(path).write.atomic([Byte](utf8: "working\n").span)
            var reader = Self.reader(folder)
            #expect(reader.read(at: Self.now()).map(\.state) == [.working])
            try File(path).write.append([Byte](repeating: Byte(bitPattern: 65), count: 600_000).span)
            #expect(reader.read(at: Self.now()).map(\.state) == [.unknown])
        }
    }

    @Test func `a file that is not named for a session is none`() throws {
        try File.Directory.temporary { folder in
            try File(folder.path / "notes.jsonl").write.atomic([Byte](utf8: "working\n").span)
            var reader = Self.reader(folder)
            #expect(reader.read(at: Self.now()).isEmpty)
        }
    }

    @Test func `how far back transcripts are read is the caller's to say`() throws {
        try File.Directory.temporary { folder in
            try File(folder.path / "\(Self.id).jsonl").write.atomic([Byte](utf8: "idle\n").span)
            let later = Self.now() + .seconds(2_592_000)
            var unbounded = Self.reader(folder)
            #expect(unbounded.read(at: later).map(\.id.description) == [Self.id])
            var month = Self.reader(folder, age: .seconds(2_678_400))
            #expect(month.read(at: later).map(\.id.description) == [Self.id])
            var day = Self.reader(folder, age: .seconds(86_400))
            #expect(day.read(at: later).isEmpty)
        }
    }

    @Test func `of two transcripts the working session comes first`() throws {
        try File.Directory.temporary { folder in
            let other = "00000000-0000-4000-8000-000000000002"
            try File(folder.path / "\(Self.id).jsonl").write.atomic([Byte](utf8: "idle\n").span)
            try File(folder.path / "\(other).jsonl").write.atomic([Byte](utf8: "working\n").span)
            var reader = Self.reader(folder)
            #expect(reader.read(at: Self.now()).map(\.id.description) == [other, Self.id])
        }
    }
}

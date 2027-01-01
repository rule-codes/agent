public import Byte
public import File_System
import Kernel
public import Time

extension Agent.Transcript {
    public struct Reader: Sendable {
        public let folder: File.Directory
        public let provider: Agent.Session.Provider
        public let state: Agent.Session.State
        public let basis: Swift.String
        public let age: Duration?
        let apply: @Sendable ([Byte], inout Agent.Transcript) -> Void
        var found: [File.Path] = []
        var discovered: Time.Instant?
        var files: [File.Path: Followed] = [:]

        public init(
            folder: File.Directory,
            provider: Agent.Session.Provider,
            state: Agent.Session.State,
            basis: Swift.String,
            age: Duration? = nil,
            apply: @escaping @Sendable ([Byte], inout Agent.Transcript) -> Void
        ) {
            self.folder = folder
            self.provider = provider
            self.state = state
            self.basis = basis
            self.age = age
            self.apply = apply
        }
    }
}

extension Agent.Transcript.Reader {
    public mutating func read(at now: Time.Instant) -> [Agent.Session] {
        if discovered.map({ $0.duration(to: now) >= .seconds(10) }) ?? true {
            discovered = now
            found = Self.recent(in: folder, at: now, age: age)
        }
        var sessions: [Agent.Session.ID: Agent.Session] = [:]
        var files: [File.Path: Followed] = [:]
        for path in found {
            guard let id = Self.id(path), let info = Self.info(path) else { continue }
            var file = self.files[path] ?? followed(path, id: id)
            let size = info.size.underlying
            if file.size != size || file.modified != info.times.modification {
                let batch: File.System.Read.Follow.Batch
                do throws(File.System.Read.Follow.Error) {
                    batch = try file.follow.advance()
                } catch {
                    continue
                }
                if batch.continuity == .broken, file.size != nil {
                    file.transcript.turn = nil
                    file.transcript.changed = nil
                    file.transcript.session.state = state
                }
                for line in batch.lines { apply(line, &file.transcript) }
                file.size = size
                file.modified = info.times.modification
                file.transcript.session.updated = file.transcript.recorded ?? info.times.modification
            }
            files[path] = file
            sessions[id] = file.transcript.session.fresh(at: now)
        }
        self.files = files
        return sessions.values.sorted(by: Agent.Session.precedes)
    }

    func followed(_ path: File.Path, id: Agent.Session.ID) -> Followed {
        let session = Agent.Session(
            id: id,
            provider: provider,
            title: "Unnamed session",
            state: state,
            updated: Time.Instant(secondsSinceUnixEpoch: 0),
            basis: basis
        )
        return Followed(
            follow: File.System.Read.Follow(path: path, head: .init(262_144), tail: .init(262_144)),
            transcript: Agent.Transcript(session: session)
        )
    }
}

public import Kernel
public import Time

extension Agent {
    public struct Directory: Sendable {
        let at: Time.Instant
        let byID: [Session.ID: Session]
        let byProcess: [Kernel.Process.ID: [Session]]

        public init(_ sessions: [Session], at now: Time.Instant) {
            self.at = now
            self.byID = Dictionary(sessions.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
            var byProcess: [Kernel.Process.ID: [Session]] = [:]
            for session in sessions {
                if let process = session.process { byProcess[process, default: []].append(session) }
            }
            self.byProcess = byProcess
        }
    }
}

extension Agent.Directory {
    public func session(for evidence: [Agent.Evidence]) -> Agent.Session? {
        for item in evidence {
            switch item {
            case .inherited(let id):
                if let session = byID[id] { return session.fresh(at: at) }

            case .runtime(let process, let started):
                let found = byProcess[process]?.first { $0.updated >= started && at.duration(to: $0.updated) <= .seconds(5) }
                if let found { return found.fresh(at: at) }
            }
        }
        return nil
    }
}

extension Agent.Directory: Swift.Equatable {}
extension Agent.Directory: Swift.Hashable {}

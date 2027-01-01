import File_System
import Kernel
import Time

extension Agent.Transcript.Reader {
    static func recent(in folder: File.Directory, at now: Time.Instant, age: Duration?) -> [File.Path] {
        var seen = 0
        var recent: [(path: File.Path, modified: Time.Instant)] = []
        do throws(File.Directory.Walk.Error) {
            try folder.walk.files { file in
                seen += 1
                if file.path.string.hasSuffix(".jsonl"), id(file.path) != nil, let info = info(file.path),
                    age.map({ info.times.modification.duration(to: now) <= $0 }) ?? true
                {
                    recent.append((file.path, info.times.modification))
                }
                return seen < 10_000 ? .continue : .break
            }
        } catch {
            return []
        }
        return recent.sorted { $0.modified > $1.modified }.prefix(20).map(\.path)
    }

    static func info(_ path: File.Path) -> File.System.Metadata.Info? {
        do throws(Kernel.File.Stats.Error) {
            let info = try File(path).stat.existing(links: .unfollowed)
            return info?.type == .symbolicLink ? nil : info
        } catch {
            return nil
        }
    }

    static func id(_ path: File.Path) -> Agent.Session.ID? {
        let name = path.string.split(separator: "/").last ?? ""
        let stem = name.split(separator: ".").first ?? ""
        return Agent.Session.ID(Swift.String(stem.suffix(36)))
    }
}

import File_System
import Kernel
import Time

extension Agent.Session: Codable {
    private enum CodingKeys: Swift.String, CodingKey {
        case id, provider, title, directory, state, updated, process, basis
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let number = try container.decodeIfPresent(Swift.String.self, forKey: .process).flatMap { Swift.Int32($0) }
        let process: Kernel.Process.ID? = number.map { Kernel.Process.ID(rawValue: $0) }
        self.init(
            id: try container.decode(ID.self, forKey: .id),
            provider: try container.decode(Provider.self, forKey: .provider),
            title: try container.decode(Swift.String.self, forKey: .title),
            directory: Self.directory(try container.decodeIfPresent(Swift.String.self, forKey: .directory)),
            state: try container.decode(State.self, forKey: .state),
            updated: try container.decode(Time.Instant.self, forKey: .updated),
            process: process,
            basis: try container.decode(Swift.String.self, forKey: .basis)
        )
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(provider, forKey: .provider)
        try container.encode(title, forKey: .title)
        try container.encodeIfPresent(directory?.path.string, forKey: .directory)
        try container.encode(state, forKey: .state)
        try container.encode(updated, forKey: .updated)
        try container.encodeIfPresent(process?.description, forKey: .process)
        try container.encode(basis, forKey: .basis)
    }
}

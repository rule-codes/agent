public import IETF_RFC_9562

extension Agent.Session {
    public struct ID: Equatable, Hashable, Sendable {
        public let uuid: IETF.RFC.`9562`.UUID

        public init(_ uuid: IETF.RFC.`9562`.UUID) {
            self.uuid = uuid
        }
    }
}

extension Agent.Session.ID {
    public init?(_ text: Swift.String) {
        guard text.utf8.count == 36 else { return nil }
        do throws(IETF.RFC.`9562`.UUID.Error) {
            self.init(try IETF.RFC.`9562`.UUID(text))
        } catch {
            return nil
        }
    }
}

extension Agent.Session.ID: CustomStringConvertible {
    public var description: Swift.String { uuid.description }
}

extension Agent.Session.ID: Codable {
    public init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()
        guard let id = Self(try container.decode(Swift.String.self)) else {
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "A session identifier is a UUID")
        }
        self = id
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(description)
    }
}

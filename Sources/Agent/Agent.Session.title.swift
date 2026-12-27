extension Agent.Session {
    public static func title(cleaning value: Swift.String) -> Swift.String {
        let line = value.split(whereSeparator: \.isNewline).joined(separator: " ")
        let trimmed = line.drop(while: \.isWhitespace).reversed().drop(while: \.isWhitespace).reversed()
        return trimmed.isEmpty ? "Unnamed session" : Swift.String(Swift.String(trimmed).prefix(160))
    }
}

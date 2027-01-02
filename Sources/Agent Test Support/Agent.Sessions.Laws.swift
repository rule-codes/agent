public import Agent

extension Agent.Sessions {
    public enum Laws {}
}

extension Agent.Sessions.Laws {
    public static func distinct(_ sessions: Agent.Sessions) async -> Bool {
        var readings = sessions().makeAsyncIterator()
        guard let first = await readings.next() else { return true }
        return Set(first.map(\.id)).count == first.count
    }
}

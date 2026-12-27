extension Agent.Session {
    public static func precedes(_ first: Self, _ second: Self) -> Bool {
        if first.state != second.state { return first.state.rank < second.state.rank }
        if first.updated != second.updated { return first.updated > second.updated }
        return first.id.description < second.id.description
    }
}

extension Agent.Session.ID {
    public static func inherited(from environment: [Swift.String], naming names: [Swift.String]) -> Self? {
        var identities: Set<Self> = []
        for entry in environment {
            for name in names {
                let prefix = name + "="
                guard entry.hasPrefix(prefix), let id = Self(Swift.String(entry.dropFirst(prefix.count))) else { continue }
                identities.insert(id)
            }
        }
        return identities.count == 1 ? identities.first : nil
    }
}

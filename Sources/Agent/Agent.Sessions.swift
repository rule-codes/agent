public import Interface

extension Agent {
    @Interface(inputConformances: ["Swift.Equatable", "Swift.Sendable"])
    public struct Sessions: Sessions.Interface, Sendable {
        public protocol Interface {
            func callAsFunction() -> AsyncStream<[Agent.Session]>
        }
    }
}

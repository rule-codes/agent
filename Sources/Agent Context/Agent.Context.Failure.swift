#if Context
    public import Agent

    extension Agent.Context {
        public enum Failure: Swift.Error, Equatable, Hashable {
            case empty
            case unavailable(Swift.String)
        }
    }
#endif

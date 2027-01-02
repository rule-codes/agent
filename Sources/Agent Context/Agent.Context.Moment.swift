#if Context
    public import Agent

    extension Agent.Context {
        public enum Moment: Equatable, Hashable, Sendable, CaseIterable {
            case session
            case subagent
            case call
            case result
            case summary
            case asked
        }
    }
#endif

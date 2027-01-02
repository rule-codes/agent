#if Context
    public import Agent

    extension Agent.Context {
        public enum Delivery: Equatable, Hashable, Sendable, CaseIterable {
            case start
            case hold
            case each
            case after
            case summary
        }
    }

    extension Agent.Context.Delivery {
        public var moments: Set<Agent.Context.Moment> {
            switch self {
            case .start: [.session, .subagent, .asked]
            case .hold, .each: [.call, .asked]
            case .after: [.result, .asked]
            case .summary: [.summary, .asked]
            }
        }
    }
#endif

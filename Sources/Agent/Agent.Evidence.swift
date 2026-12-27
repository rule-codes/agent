public import Kernel
public import Time

extension Agent {
    public enum Evidence: Equatable, Hashable, Sendable {
        case inherited(Session.ID)

        case runtime(process: Kernel.Process.ID, started: Time.Instant)
    }
}

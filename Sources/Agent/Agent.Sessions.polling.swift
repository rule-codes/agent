public import Time

extension Agent.Sessions {
    public static func polling<State: Sendable, C: _Concurrency::Clock<Duration>>(
        _ initial: State,
        clock: C,
        read: @escaping @Sendable (inout State, Time.Instant) -> [Agent.Session]
    ) -> Self {
        Self { _ in
            AsyncStream { continuation in
                let task = Task { @concurrent in
                    var state = initial
                    while !Task.isCancelled {
                        continuation.yield(read(&state, Time.Instant.realtime()))
                        // swift-linter:disable:next do throws for typed catch
                        // REASON: Clock.sleep throws untyped; cancellation is the only failure, and it ends the loop.
                        do { try await clock.sleep(for: .seconds(2)) } catch { break }
                    }
                    continuation.finish()
                }
                continuation.onTermination = { _ in task.cancel() }
            }
        }
    }
}

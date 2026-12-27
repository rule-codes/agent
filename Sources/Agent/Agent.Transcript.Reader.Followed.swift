import File_System
import Time

extension Agent.Transcript.Reader {
    struct Followed: Sendable {
        var follow: File.System.Read.Follow
        var transcript: Agent.Transcript
        var size: Int64?
        var modified: Time.Instant?
    }
}

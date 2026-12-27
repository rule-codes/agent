public import File_System

extension Agent.Session {
    public static func directory(_ text: Swift.String?) -> File.Directory? {
        guard let text else { return nil }
        do throws(File.Path.Error) {
            return try File.Directory(validating: text)
        } catch {
            return nil
        }
    }
}

import Foundation
import Testing

/// The project is public: whoever builds it brings a team and an id of their own, in Config/Local.xcconfig.
@Suite struct NoPersonalDetailsTests {
    @Test func theProjectNamesNoTeam() throws {
        let root = URL(filePath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent()
        let project = try String(contentsOf: root.appending(path: "JustAPhone.xcodeproj/project.pbxproj"), encoding: .utf8)
        #expect(!project.contains("DEVELOPMENT_TEAM"))
        #expect(try String(contentsOf: root.appending(path: ".gitignore"), encoding: .utf8)
            .contains("Config/Local.xcconfig"))
    }
}

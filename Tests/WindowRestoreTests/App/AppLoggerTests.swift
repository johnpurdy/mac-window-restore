import Testing
import Foundation
import OSLog
@testable import WindowRestore

@Suite("AppLogger Tests")
struct AppLoggerTests {
    /// What the unified log holds for this process, for the app's subsystem, since `start`.
    private func loggedMessages(since start: Date) throws -> [String] {
        let store = try OSLogStore(scope: .currentProcessIdentifier)
        let position = store.position(date: start)
        let ours = NSPredicate(format: "subsystem == %@", AppLogger.subsystem)
        return try store.getEntries(at: position, matching: ours)
            .compactMap { $0 as? OSLogEntryLog }
            .map(\.composedMessage)
    }

    @Test("A public log line can be read back from the unified log")
    func publicLineIsReadable() throws {
        let marker = "display-event-\(UUID().uuidString)"
        let start = Date()

        AppLogger.logPublic("Display 2 removed: \(marker)")

        let messages = try loggedMessages(since: start)
        #expect(messages.contains("Display 2 removed: \(marker)"))
    }
}

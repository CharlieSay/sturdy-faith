import Foundation
import Observation
import OSLog
import SwiftData

/// Opens the on-device store at launch. A failure is shown to Charlie with a retry;
/// nothing is ever deleted to make the store open.
@MainActor
@Observable
final class AppStore {
    enum State {
        case ready(ModelContainer)
        case failed
    }

    private(set) var state: State

    private static let log = Logger(subsystem: "com.charliesay.faith", category: "store")

    init() {
        state = Self.open()
    }

    func retry() {
        state = Self.open()
    }

    private static func open() -> State {
        do {
            let container = try AppSchema.makeContainer()
            // Expired NIV text must not sit on the phone until Reading next opens.
            NIVCache.purgeExpired(now: .now, context: container.mainContext)
            return .ready(container)
        } catch {
            // Error type only: no content, no paths.
            log.error("Couldn't open the on-device store (\(String(describing: type(of: error)), privacy: .public))")
            return .failed
        }
    }
}

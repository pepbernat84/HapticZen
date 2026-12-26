import Foundation

/// Carries requests that start outside the UI (Siri, Shortcuts, notifications) to the running app.
/// A request that arrives before the UI is ready is kept until a handler is set.
@MainActor
final class ExternalActions {
    enum Request: Equatable {
        /// Opens guided breathing. `minutes` is nil to keep the last length used, and 0 for no limit.
        case startBreathing(minutes: Int?)
    }

    static let shared = ExternalActions()

    private var pending: Request?

    var handler: ((Request) -> Void)? {
        didSet {
            guard let handler, let request = pending else { return }
            pending = nil
            handler(request)
        }
    }

    func send(_ request: Request) {
        if let handler {
            handler(request)
        } else {
            pending = request
        }
    }
}

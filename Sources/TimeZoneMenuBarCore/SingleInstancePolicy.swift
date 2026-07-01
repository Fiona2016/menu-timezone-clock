import Foundation

public struct RunningApplicationSnapshot: Equatable {
    public let bundleIdentifier: String?
    public let processIdentifier: pid_t
    public let isTerminated: Bool

    public init(
        bundleIdentifier: String?,
        processIdentifier: pid_t,
        isTerminated: Bool
    ) {
        self.bundleIdentifier = bundleIdentifier
        self.processIdentifier = processIdentifier
        self.isTerminated = isTerminated
    }
}

public struct SingleInstancePolicy {
    private let bundleIdentifier: String

    public init(bundleIdentifier: String) {
        self.bundleIdentifier = bundleIdentifier
    }

    public func shouldTerminateCurrentInstance(
        currentProcessIdentifier: pid_t,
        runningApplications: [RunningApplicationSnapshot]
    ) -> Bool {
        runningApplications.contains { application in
            application.bundleIdentifier == bundleIdentifier
                && application.processIdentifier != currentProcessIdentifier
                && !application.isTerminated
        }
    }
}

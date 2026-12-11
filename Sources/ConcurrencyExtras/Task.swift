import Foundation

extension Task where Success == Never, Failure == Never {
    public static func megaYield(count: Int = _defaultMegaYieldCount) async {
        for _ in 0..<count {
            await Task<Void, Never>.detached(priority: .background) { await Task.yield() }.value
        }
    }
}

public let _defaultMegaYieldCount = max(
    0,
    min(
        ProcessInfo.processInfo.environment["TASK_MEGA_YIELD_COUNT"].flatMap(Int.init) ?? 20,
        10_000
    )
)

extension Task where Failure == Never {
    public static func never() async throws -> Success {
        #if compiler(>=6.4)
            try await Task<Never, Never>.never()
            throw Swift.CancellationError()
        #else
            for await element in AsyncStream<Success>.never {
                return element
            }
            throw _Concurrency.CancellationError()
        #endif
    }
}

extension Task where Success == Never, Failure == Never {
    public static func never() async throws {
        #if compiler(>=6.4)
            try Task.checkCancellation()
            let continuation = LockIsolated<CheckedContinuation<Never, any Swift.Error>?>(nil)
            try await withTaskCancellationHandler {
                try await withCheckedThrowingContinuation { newContinuation in
                    let isCancelled = continuation.withValue { continuation in
                        guard !Task.isCancelled else { return true }
                        continuation = newContinuation
                        return false
                    }
                    guard !isCancelled
                    else {
                        newContinuation.resume(throwing: Swift.CancellationError())
                        return
                    }
                }
            } onCancel: {
                continuation.withValue { $0.take() }?.resume(throwing: Swift.CancellationError())
            }
        #else
            for await _ in AsyncStream<Never>.never {}
            throw _Concurrency.CancellationError()
        #endif
    }
}

extension Task where Failure == Never {
    public var cancellableValue: Success {
        get async {
            await withTaskCancellationHandler {
                await self.value
            } onCancel: {
                self.cancel()
            }
        }
    }
}

extension Task where Failure == any Swift.Error {
    public var cancellableValue: Success {
        get async throws {
            try await withTaskCancellationHandler {
                try await self.value
            } onCancel: {
                self.cancel()
            }
        }
    }
}

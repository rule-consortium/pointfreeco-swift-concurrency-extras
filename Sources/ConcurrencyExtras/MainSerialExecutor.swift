#if !os(WASI) && !os(Windows) && !os(Android)
    internal import Executor
    internal import Lock

    #if compiler(>=6)
        @MainActor
        public func withMainSerialExecutor(
            @_implicitSelfCapture operation: @isolated(any) () async throws -> Void
        ) async rethrows {
            let didUseMainSerialExecutor = uncheckedUseMainSerialExecutor
            defer { uncheckedUseMainSerialExecutor = didUseMainSerialExecutor }
            uncheckedUseMainSerialExecutor = true
            try await operation()
        }
    #else
        @MainActor
        public func withMainSerialExecutor(
            @_implicitSelfCapture operation: @Sendable () async throws -> Void
        ) async rethrows {
            let didUseMainSerialExecutor = uncheckedUseMainSerialExecutor
            defer { uncheckedUseMainSerialExecutor = didUseMainSerialExecutor }
            uncheckedUseMainSerialExecutor = true
            try await operation()
        }
    #endif

    public func withMainSerialExecutor(
        @_implicitSelfCapture operation: () throws -> Void
    ) rethrows {
        let didUseMainSerialExecutor = uncheckedUseMainSerialExecutor
        defer { uncheckedUseMainSerialExecutor = didUseMainSerialExecutor }
        uncheckedUseMainSerialExecutor = true
        try operation()
    }

    public var uncheckedUseMainSerialExecutor: Bool {
        get {
            mainSerialExecutorRegistration.withLock { registration in
                switch registration {
                case .some: true
                case .none: false
                }
            }
        }
        set {
            mainSerialExecutorRegistration.withLock { registration in
                switch consume registration {
                case .some(let installed):
                    if newValue {
                        registration = .some(installed)
                    } else {
                        installed.remove()
                        registration = .none
                    }

                case .none:
                    registration =
                        newValue ? .some(Executor.Hook.Slot.global.install(mainSerialExecutorInterceptor)) : .none
                }
            }
        }
    }

    private let mainSerialExecutorRegistration = Lock<Executor.Hook.Registration?>(.none)

    private let mainSerialExecutorInterceptor = Executor.Hook.Interceptor { job in
        MainActor.shared.enqueue(job)
        return .taken
    }
#endif

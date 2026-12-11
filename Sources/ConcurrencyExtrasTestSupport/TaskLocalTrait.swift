#if compiler(>=6.1)
    public import Testing

    extension Trait {
        public static func taskLocal<Value: Sendable>(
            _ taskLocal: TaskLocal<Value>,
            _ value: @Sendable @escaping @autoclosure () throws -> Value
        ) -> Self
        where Self == TaskLocalTrait<Value> {
            TaskLocalTrait(taskLocal: taskLocal, value: value)
        }
    }

    extension TaskLocal {
        @available(*, deprecated, message: "Use 'taskLocal(_:_) instead")
        public func `set`(
            _ value: @Sendable @escaping @autoclosure () throws -> Value
        )
            -> TaskLocalTrait<Value>
        {
            .taskLocal(self, try value())
        }
    }

    @frozen public struct TaskLocalTrait<Value: Sendable>: SuiteTrait, TestScoping, TestTrait {
        public let isRecursive = true

        fileprivate let taskLocal: TaskLocal<Value>
        fileprivate let value: @Sendable () throws -> Value

        public func provideScope(
            for test: Test,
            testCase: Test.Case?,
            performing function: @concurrent () async throws -> Void
        ) async throws {
            try await taskLocal.withValue(value()) {
                try await function()
            }
        }
    }
#endif

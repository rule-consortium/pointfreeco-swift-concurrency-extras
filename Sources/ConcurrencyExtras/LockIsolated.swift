public import Foundation

@dynamicMemberLookup
public final class LockIsolated<Value>: @unchecked Sendable {
    private var _value: Value
    private let lock = NSRecursiveLock()

    public init(_ value: @autoclosure @Sendable () throws -> Value) rethrows {
        self._value = try value()
    }
}

extension LockIsolated where Value: Sendable {
    public var value: Value {
        self.lock.sync {
            self._value
        }
    }
}

#if swift(<6)
    @available(*, deprecated, message: "Lock isolated values should not be equatable")
    extension LockIsolated: Equatable where Value: Equatable {
        public static func == (lhs: LockIsolated, rhs: LockIsolated) -> Bool {
            lhs.value == rhs.value
        }
    }

    @available(*, deprecated, message: "Lock isolated values should not be hashable")
    extension LockIsolated: Hashable where Value: Hashable {
        public func hash(into hasher: inout Hasher) {
            hasher.combine(self.value)
        }
    }
#endif

extension NSRecursiveLock {
    @inlinable @discardableResult
    @_spi(Internals) public func sync<R>(work: () throws -> R) rethrows -> R {
        self.lock()
        defer { self.unlock() }
        return try work()
    }
}

extension LockIsolated {

    public subscript<Subject: Sendable>(dynamicMember keyPath: KeyPath<Value, Subject>) -> Subject {
        self.lock.sync {
            self._value[keyPath: keyPath]
        }
    }

    public func withValue<T: Sendable>(
        _ operation: @Sendable (inout Value) throws -> T
    ) rethrows -> T {
        try self.lock.sync {
            var value = self._value
            defer { self._value = value }
            return try operation(&value)
        }
    }

    public func setValue(_ newValue: @autoclosure @Sendable () throws -> Value) rethrows {
        try self.lock.sync {
            self._value = try newValue()
        }
    }
}

#if swift(>=5.10)
    @available(iOS, deprecated: 9999, message: "Use 'nonisolated(unsafe) let', instead.")
    @available(
        macOS,
        deprecated: 9999,
        message: "Use 'nonisolated(unsafe) let', instead."
    ) @available(tvOS, deprecated: 9999, message: "Use 'nonisolated(unsafe) let', instead.")
    @available(
        watchOS,
        deprecated: 9999,
        message: "Use 'nonisolated(unsafe) let', instead."
    )
#endif
@dynamicMemberLookup
@propertyWrapper
@frozen public struct UncheckedSendable<Value>: @unchecked Sendable {
    public var value: Value

    public init(_ value: Value) {
        self.value = value
    }

    public init(wrappedValue: Value) {
        self.value = wrappedValue
    }

    public var wrappedValue: Value {
        _read { yield self.value }
        _modify { yield &self.value }
    }

    public var projectedValue: Self {
        get { self }
        set { self = newValue }
    }

    public subscript<Subject>(dynamicMember keyPath: KeyPath<Value, Subject>) -> Subject {
        self.value[keyPath: keyPath]
    }

    public subscript<Subject>(dynamicMember keyPath: WritableKeyPath<Value, Subject>) -> Subject {
        _read { yield self.value[keyPath: keyPath] }
        _modify { yield &self.value[keyPath: keyPath] }
    }
}

extension UncheckedSendable: AsyncSequence where Value: AsyncSequence {
    public typealias AsyncIterator = Value.AsyncIterator
    public typealias Element = Value.Element

    public func makeAsyncIterator() -> AsyncIterator {
        value.makeAsyncIterator()
    }
}

#if swift(>=5.10)
    @available(iOS, deprecated: 9999, message: "Use 'nonisolated(unsafe) let', instead.")
    @available(
        macOS,
        deprecated: 9999,
        message: "Use 'nonisolated(unsafe) let', instead."
    ) @available(tvOS, deprecated: 9999, message: "Use 'nonisolated(unsafe) let', instead.")
    @available(
        watchOS,
        deprecated: 9999,
        message: "Use 'nonisolated(unsafe) let', instead."
    )
#endif
extension UncheckedSendable: Equatable where Value: Equatable {}

#if swift(>=5.10)
    @available(iOS, deprecated: 9999, message: "Use 'nonisolated(unsafe) let', instead.")
    @available(
        macOS,
        deprecated: 9999,
        message: "Use 'nonisolated(unsafe) let', instead."
    ) @available(tvOS, deprecated: 9999, message: "Use 'nonisolated(unsafe) let', instead.")
    @available(
        watchOS,
        deprecated: 9999,
        message: "Use 'nonisolated(unsafe) let', instead."
    )
#endif
extension UncheckedSendable: Hashable where Value: Hashable {}

#if swift(>=5.10)
    @available(iOS, deprecated: 9999, message: "Use 'nonisolated(unsafe) let', instead.")
    @available(
        macOS,
        deprecated: 9999,
        message: "Use 'nonisolated(unsafe) let', instead."
    ) @available(tvOS, deprecated: 9999, message: "Use 'nonisolated(unsafe) let', instead.")
    @available(
        watchOS,
        deprecated: 9999,
        message: "Use 'nonisolated(unsafe) let', instead."
    )
#endif
extension UncheckedSendable: Decodable where Value: Decodable {
    public init(from decoder: any Decoder) throws {
        do {
            let container = try decoder.singleValueContainer()
            self.init(wrappedValue: try container.decode(Value.self))
        } catch {
            self.init(wrappedValue: try Value(from: decoder))
        }
    }
}

#if swift(>=5.10)
    @available(iOS, deprecated: 9999, message: "Use 'nonisolated(unsafe) let', instead.")
    @available(
        macOS,
        deprecated: 9999,
        message: "Use 'nonisolated(unsafe) let', instead."
    ) @available(tvOS, deprecated: 9999, message: "Use 'nonisolated(unsafe) let', instead.")
    @available(
        watchOS,
        deprecated: 9999,
        message: "Use 'nonisolated(unsafe) let', instead."
    )
#endif
extension UncheckedSendable: Encodable where Value: Encodable {
    public func encode(to encoder: any Encoder) throws {
        do {
            var container = encoder.singleValueContainer()
            try container.encode(self.wrappedValue)
        } catch {
            try self.wrappedValue.encode(to: encoder)
        }
    }
}

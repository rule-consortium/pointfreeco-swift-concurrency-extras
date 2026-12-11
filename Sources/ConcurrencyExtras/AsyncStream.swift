import Foundation

extension AsyncStream {
    public init<S: AsyncSequence>(_ sequence: S) where S.Element == Element, S: Sendable {
        let lock = NSLock()
        let iterator = UncheckedBox<S.AsyncIterator?>(wrappedValue: nil)
        self.init {
            lock.withLock {
                if iterator.wrappedValue == nil {
                    iterator.wrappedValue = sequence.makeAsyncIterator()
                }
            }
            return try? await iterator.wrappedValue?.next()
        }
    }

    @available(
        *,
        deprecated,
        message: "Explicitly wrap the given async sequence with 'UncheckedSendable' first."
    )
    @_disfavoredOverload
    public init<S: AsyncSequence>(_ sequence: S) where S.Element == Element {
        self.init(UncheckedSendable(sequence))
    }

    public static var never: Self {
        Self { _ in }
    }

    public static var finished: Self {
        Self { $0.finish() }
    }
}

extension AsyncSequence {
    public func eraseToStream() -> AsyncStream<Element> where Self: Sendable {
        AsyncStream(self)
    }

    @available(
        *,
        deprecated,
        message: "Explicitly wrap this async sequence with 'UncheckedSendable' before erasing to stream."
    )
    public func eraseToStream() -> AsyncStream<Element> {
        AsyncStream(UncheckedSendable(self))
    }
}

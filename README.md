# pointfreeco-swift-concurrency-extras

The API of Point-Free's [swift-concurrency-extras](https://github.com/pointfreeco/swift-concurrency-extras) 1.4.3, over rule.codes. This package and the rule.codes packages it links are under AGPL 3.0 only (`LICENSE.md`); a commercial licence is sold at https://rule.codes.

Code that is written against Point-Free's library builds against this one by changing the package it names. The modules are still `ConcurrencyExtras` and `ConcurrencyExtrasTestSupport`, and Point-Free's own tests pass against it.

| Point-Free's name | What gives it here |
|---|---|
| `withMainSerialExecutor`, `uncheckedUseMainSerialExecutor` | an interceptor in the runtime's global enqueue hook, installed through `Executor.Hook.Slot.global` of rule.codes' [executor](https://github.com/rule-codes/executor), so it shares the hook with every other interceptor |
| `LockIsolated` | Point-Free's code: a recursive lock, which rule.codes' `Lock` deliberately is not |
| `ActorIsolated`, `UncheckedSendable`, `AnyHashableSendable` | Point-Free's code: rule.codes has no such types |
| `AsyncStream` and `AsyncThrowingStream` helpers, `Result(catching:)`, `Task.never()`, `Task.megaYield()`, `cancellableValue` | Point-Free's code: extensions of the standard library's types |
| `ConcurrencyExtrasTestSupport`: `.taskLocal` | Point-Free's code |

```swift
.package(url: "https://github.com/rule-consortium/pointfreeco-swift-concurrency-extras", branch: "main")

.product(name: "ConcurrencyExtras", package: "pointfreeco-swift-concurrency-extras")
```

Name the branch `main`: there are no version tags until rule.codes' packages have theirs. It builds with Swift 6.4 for macOS, iOS, tvOS, watchOS and visionOS 27.

No rule.codes package depends on this one.

## License

The names, documentation and the code marked above as Point-Free's are Point-Free's, under the MIT licence in `LICENSE`. This package's own code is under AGPL 3.0 only, in `LICENSE.md`.

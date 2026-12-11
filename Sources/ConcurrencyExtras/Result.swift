#if compiler(>=6)
    extension Result {
        @_transparent
        public init(
            catching body: () async throws(Failure) -> Success
        ) async {
            do {
                self = .success(try await body())
            } catch {
                self = .failure(error)
            }
        }
    }
#else
    extension Result where Failure == Swift.Error {
        @_transparent
        public init(catching body: () async throws -> Success) async {
            do {
                self = .success(try await body())
            } catch {
                self = .failure(error)
            }
        }
    }
#endif

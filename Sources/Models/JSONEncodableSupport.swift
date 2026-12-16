import Foundation

/// Minimal shim for the `JSONEncodable` protocol that `openapi-generator`'s
/// Swift5 templates declare conformance to on every generated model
/// (`Account`, `Customer`, `HomeResponse`, `LoginRequest`, `LoginResponse`,
/// `ModelErrorResponse`, `Transaction` — see
/// `Generated/acme-mock-backend-login-v1/OpenAPIClient/Classes/OpenAPIs/Models/`).
///
/// The codegen run attached to this contract only emitted the `Models/`
/// directory, not the client-runtime helper file that normally defines this
/// protocol — so without this shim, every generated model fails to compile
/// with "cannot find type 'JSONEncodable' in scope". `Generated/` is
/// agent-immutable; this file lives outside it and supplies only the
/// missing runtime piece, never a parallel/hand-rolled DTO.
public protocol JSONEncodable {
    func encodeToJSON() -> Any
}

extension JSONEncodable where Self: Encodable {
    /// This app never calls `encodeToJSON()` directly — it encodes request
    /// bodies via `JSONEncoder` and decodes responses via `JSONDecoder` — so
    /// this default implementation exists purely to satisfy the protocol
    /// requirement the generated models declare.
    public func encodeToJSON() -> Any {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .formatted(BankJSONCoding.dateOnlyFormatter)
        guard
            let data = try? encoder.encode(self),
            let json = try? JSONSerialization.jsonObject(with: data, options: [.fragmentsAllowed])
        else {
            return NSNull()
        }
        return json
    }
}

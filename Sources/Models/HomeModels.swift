import Foundation

/// The Landing-screen payload types — `Account`, `Customer`, `Transaction`,
/// `HomeResponse` — are the AUTHORITATIVE generated types from the
/// `acme-mock-backend-login-v1` contract run, under
/// `Generated/acme-mock-backend-login-v1/OpenAPIClient/Classes/OpenAPIs/Models/`
/// (contract: `GET /api/home`, a.k.a. `acme-mock-backend-home-v1` — see
/// `contracts/acme-mock-backend-login-v1.openapi.yaml`). They are compiled
/// directly into this target via `project.yml`'s `sources:` list, and this
/// file intentionally defines no parallel/hand-rolled Codable type for
/// them — only the shared decoding support those generated types need.
///
/// `Transaction.postedDate` is typed `Date`, but the wire format is a
/// date-only string (`yyyy-MM-dd`, e.g. `"2024-05-20"`) — not
/// ISO-8601-with-time. The default `JSONDecoder` ISO-8601 strategy would
/// either reject that string outright or silently accept a time component,
/// so `BankJSONCoding` supplies a dedicated date-only formatter instead.
/// Money (`Account.balance`/`availableBalance`, `Transaction.amount`) is a
/// plain JSON number and decodes as `Double` via the generated types —
/// numeric, never a string.
enum BankJSONCoding {
    /// ISO-8601 calendar + POSIX locale + fixed UTC offset: avoids
    /// locale-dependent month/day parsing and any timezone shifting
    /// "2024-05-20" to the 19th or 21st when later read back out.
    static let dateOnlyFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .iso8601)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()

    /// Decoder used for every `BankService` response: date-only
    /// `postedDate` via `dateOnlyFormatter`, everything else left at
    /// `JSONDecoder`'s defaults.
    static func makeDecoder() -> JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .formatted(dateOnlyFormatter)
        return decoder
    }

    /// Encoder used for every `BankService` request body (today just
    /// `LoginRequest`), matching `makeDecoder()`'s date strategy so a
    /// date-only field encodes exactly as it decodes — one place where the
    /// strategy lives, rather than a bare `JSONEncoder` per call site.
    static func makeEncoder() -> JSONEncoder {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .formatted(dateOnlyFormatter)
        return encoder
    }
}

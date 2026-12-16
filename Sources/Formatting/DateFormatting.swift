import Foundation

/// Landing-screen date-only display formatting (brief §4.2 /
/// docs/bootstrap.md "Decoding notes"). `Transaction.postedDate` already
/// decodes to a `Date` pinned at UTC midnight via
/// `BankJSONCoding.dateOnlyFormatter` (date-only `yyyy-MM-dd`, no time
/// component). This formatter must read that same `Date` back out through
/// an equally UTC-pinned formatter — reading it through the host's
/// local/default time zone could shift `2024-05-20` backward or forward to
/// the 19th or 21st depending on the host's UTC offset.
enum DateFormatting {
    /// ISO-8601 calendar + POSIX locale + fixed UTC offset — the same
    /// pinning `BankJSONCoding.dateOnlyFormatter` uses, so a date decoded
    /// from `"2024-05-20"` is read back and re-formatted without ever
    /// passing through a timezone-dependent calendar calculation.
    static let displayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .iso8601)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.dateFormat = "MMMM d, yyyy"
        return formatter
    }()

    /// `"May 20, 2024"`.
    static func string(for date: Date) -> String {
        displayFormatter.string(from: date)
    }
}

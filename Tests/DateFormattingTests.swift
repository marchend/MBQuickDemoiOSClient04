import XCTest
@testable import MBQuickDemoiOSClient

/// Covers the ticket's exact 5 sample dates and a boundary case proving
/// `DateFormatting` never shifts a day under a non-UTC host time zone.
final class DateFormattingTests: XCTestCase {
    private func date(_ dateOnlyString: String) -> Date {
        BankJSONCoding.dateOnlyFormatter.date(from: dateOnlyString)!
    }

    // MARK: - Exact ticket sample dates

    func test_may20_2024() {
        XCTAssertEqual(DateFormatting.string(for: date("2024-05-20")), "May 20, 2024")
    }

    func test_may17_2024() {
        XCTAssertEqual(DateFormatting.string(for: date("2024-05-17")), "May 17, 2024")
    }

    func test_may15_2024() {
        XCTAssertEqual(DateFormatting.string(for: date("2024-05-15")), "May 15, 2024")
    }

    func test_may14_2024() {
        XCTAssertEqual(DateFormatting.string(for: date("2024-05-14")), "May 14, 2024")
    }

    func test_may10_2024() {
        XCTAssertEqual(DateFormatting.string(for: date("2024-05-10")), "May 10, 2024")
    }

    // MARK: - Timezone-safety boundary case

    /// `displayFormatter` pins its own `timeZone` to UTC explicitly, so it
    /// must render the same string regardless of `TimeZone.default` — the
    /// value Foundation falls back to for any formatter that does *not*
    /// pin its own time zone. Flipping `TimeZone.default` to a far-ahead
    /// and a far-behind zone and confirming the output never moves proves
    /// this formatter is genuinely immune, not merely untested under the
    /// host's own (usually UTC-ish, in CI) time zone.
    func test_dateFormatting_isImmuneToHostDefaultTimezone_evenNearUTCMidnight() throws {
        let originalDefault = NSTimeZone.default
        defer { NSTimeZone.default = originalDefault }

        let midnightUTCDate = date("2024-05-20")

        let farAhead = try XCTUnwrap(TimeZone(identifier: "Pacific/Kiritimati")) // UTC+14
        NSTimeZone.default = farAhead
        XCTAssertEqual(DateFormatting.string(for: midnightUTCDate), "May 20, 2024")

        let farBehind = try XCTUnwrap(TimeZone(identifier: "Pacific/Pago_Pago")) // UTC-11
        NSTimeZone.default = farBehind
        XCTAssertEqual(DateFormatting.string(for: midnightUTCDate), "May 20, 2024")
    }
}

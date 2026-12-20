import XCTest
@testable import JidkaJannada

final class AboutTests: XCTestCase {
    func testEveryLicenceTextIsBundled() throws {
        let expected: [BundledLicense: String] = [
            .ofl: "SIL OPEN FONT LICENSE Version 1.1",
            .apache: "Apache License",
            .mit: "Copyright (c) 2024 Seen Arabic",
        ]
        for license in BundledLicense.allCases {
            let text = try XCTUnwrap(license.text(), "\(license.rawValue).txt is missing from the app bundle")
            XCTAssertTrue(text.contains(try XCTUnwrap(expected[license])), "Unexpected text in \(license.rawValue)")
        }
    }

    func testVersionLabelReadsTheBundle() {
        XCTAssertFalse(AboutContent.versionLabel().hasPrefix("?"), "The app bundle should carry a marketing version")
    }

    func testSourcesCreditEveryLicensedDataset() {
        let all = AboutContent.sources.map(\.detail).joined(separator: " ")
        for credit in ["Tanzil", "Amiri", "Seen Arabic", "muslim-data-flutter"] {
            XCTAssertTrue(all.contains(credit), "Missing credit: \(credit)")
        }
    }
}

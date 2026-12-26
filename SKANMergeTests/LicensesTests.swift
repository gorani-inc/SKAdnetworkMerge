import XCTest
@testable import SKANMerge

final class LicensesTests: XCTestCase {
    @MainActor
    func testBundledLicenses() throws {
        let licenses = try LicensesView.load()
        XCTAssertEqual(Set(licenses.map(\.id)).count, licenses.count)
        let package = try XCTUnwrap(licenses.first { $0.id == "opensourcelicensesview" })
        XCTAssertEqual(package.name, "OpenSourceLicenses")
        XCTAssertEqual(package.version, "0.3.0")
        XCTAssertEqual(package.licenseName, "MIT")
        XCTAssertTrue(package.licenseText.contains("Copyright (c) 2026 SwiftMan"))
        XCTAssertTrue(package.licenseText.contains("THE SOFTWARE IS PROVIDED"))
    }
}

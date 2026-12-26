import XCTest
@testable import SKANMerge

final class LicensesTests: XCTestCase {
    private func makeBundle(json: String? = nil) throws -> Bundle {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString + ".bundle")
        let resources = url.appendingPathComponent("Contents/Resources")
        try FileManager.default.createDirectory(at: resources, withIntermediateDirectories: true)
        addTeardownBlock { try FileManager.default.removeItem(at: url) }
        try json?.write(to: resources.appendingPathComponent("licenses.json"), atomically: true, encoding: .utf8)
        return try XCTUnwrap(Bundle(url: url))
    }

    @MainActor
    func testMissingLicenseFileReportsFileError() throws {
        let bundle = try makeBundle()
        XCTAssertThrowsError(try LicensesView.load(from: bundle)) { error in
            XCTAssertEqual((error as? CocoaError)?.code, .fileNoSuchFile)
        }
    }

    @MainActor
    func testMalformedLicenseFileReportsDecodingError() throws {
        let bundle = try makeBundle(json: "[{")
        XCTAssertThrowsError(try LicensesView.load(from: bundle)) { error in
            XCTAssertTrue(error is DecodingError)
        }
    }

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

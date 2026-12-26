import OpenSourceLicenses
import SwiftUI

struct LicensesView: View {
    static func load(from bundle: Bundle = .main) throws -> [OpenSourceLicense] {
        guard let url = bundle.url(forResource: "licenses", withExtension: "json") else {
            throw CocoaError(.fileNoSuchFile)
        }
        return try JSONDecoder().decode([OpenSourceLicense].self, from: Data(contentsOf: url))
    }

    private let licenses = try? Self.load()

    var body: some View {
        Group {
            if let licenses {
                OpenSourceLicensesView(
                    licenses: licenses,
                    configuration: .init(
                        title: "오픈소스 라이선스",
                        noLicensesTitle: "라이선스 없음",
                        noLicensesMessage: "포함된 라이선스가 없습니다.",
                        selectLicenseTitle: "라이선스 선택",
                        selectLicenseMessage: "목록에서 패키지를 선택하세요."
                    )
                )
            } else {
                ContentUnavailableView("라이선스 목록을 불러올 수 없습니다", systemImage: "doc.badge.ellipsis")
            }
        }
        .frame(minWidth: 640, minHeight: 400)
    }
}

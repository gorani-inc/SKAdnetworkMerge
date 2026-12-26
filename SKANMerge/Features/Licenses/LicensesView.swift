import OpenSourceLicenses
import SwiftUI

struct LicensesView: View {
    static func load(from bundle: Bundle = .main) throws -> [OpenSourceLicense] {
        guard let url = bundle.url(forResource: "licenses", withExtension: "json") else {
            throw CocoaError(.fileNoSuchFile)
        }
        return try JSONDecoder().decode([OpenSourceLicense].self, from: Data(contentsOf: url))
    }

    private let result = Result { try LicensesView.load() }

    var body: some View {
        Group {
            switch result {
            case .success(let licenses):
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
            case .failure(let error):
                ContentUnavailableView(
                    "라이선스 목록을 불러올 수 없습니다",
                    systemImage: "doc.badge.ellipsis",
                    description: Text(error is DecodingError
                        ? "licenses.json의 데이터 형식이 올바르지 않습니다."
                        : "앱에 포함된 licenses.json 파일을 읽을 수 없습니다.")
                )
            }
        }
        .frame(minWidth: 640, minHeight: 400)
    }
}

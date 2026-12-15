import XCTest
@testable import CalmCampus

/// CalmTeams: the company code and the work wording. The tests run in the CalmCampus build, so
/// texts are checked with `product: .teams`.
final class CalmTeamsTests: XCTestCase {
    func testCodesMatchWithoutCaseSpacesOrDashes() {
        XCTAssertEqual(Companies.normalized(" ex-am ple. "), "EXAMPLE")
        XCTAssertEqual(Companies.company(code: "example")?.code, "EXAMPLE")
        XCTAssertEqual(Companies.company(code: "Ex-Ample")?.code, "EXAMPLE")
        XCTAssertNil(Companies.company(code: "EXAMPLES"))
        XCTAssertNil(Companies.company(code: " - "))
        XCTAssertNil(Companies.company(code: nil))
    }

    func testCodesAreUnique() {
        let codes = Companies.all.map { Companies.normalized($0.code) }
        XCTAssertEqual(codes.count, Set(codes).count)
        XCTAssertFalse(codes.contains(""))
    }

    func testTheExampleCompanyHasNoContacts() {
        // Debug only, and nothing anyone could call or write to.
        for service in Companies.example.support.services {
            XCTAssertNil(service.phone); XCTAssertNil(service.email); XCTAssertNil(service.link)
        }
        XCTAssertTrue(Companies.listed.allSatisfy { $0.code != Companies.example.code })
    }

    func testTheCodeIsStoredAndDeletedWithTheOtherSettings() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "CalmTeamsTests"))
        defaults.removePersistentDomain(forName: "CalmTeamsTests")
        let settings = AppSettings(defaults: defaults, deviceLanguage: { .en }, deviceRegion: { "BE" })
        settings.companyCode = "EXAMPLE"
        XCTAssertEqual(AppSettings(defaults: defaults, deviceLanguage: { .en }, deviceRegion: { "BE" }).company?.code, "EXAMPLE")
        settings.reset()
        XCTAssertNil(AppSettings(defaults: defaults, deviceLanguage: { .en }, deviceRegion: { "BE" }).companyCode)
    }

    func testTeamsUsesItsOwnName() {
        for language in AppLanguage.allCases {
            XCTAssertTrue(S.welcomeLead.text(language, product: .teams).hasPrefix("CalmTeams"))
            XCTAssertTrue(S.feedbackSubject.text(language, product: .teams).contains("CalmTeams"))
            XCTAssertTrue(S.companyByline.text(language, product: .teams).hasSuffix("CalmCampus"))
            XCTAssertTrue(S.welcomeLead.text(language, product: .campus).hasPrefix("CalmCampus"))
        }
    }

    func testCampusWordingIsUnchanged() {
        XCTAssertEqual(S.qPlanning.text(.en, product: .campus), "Have you struggled to plan or organise your studies?")
        XCTAssertEqual(S.qPlanning.text(.en, product: .teams), "Have you struggled to plan or organise your work?")
    }

    /// Texts CalmTeams shows never talk about studies. The institution picker texts are left out:
    /// CalmTeams does not show the picker. The disclaimer says the makers are students.
    func testTeamsTextsDoNotTalkAboutStudies() throws {
        let hidden: Set<S> = [.disclaimer, .institutionHeading, .institutionHelp, .institutionNone, .institutionOther,
                              .institutionOtherAdvice, .institutionServices]
        let student = try NSRegularExpression(pattern: "\\b(student|students|studies|studie|studenten|étudiant|étudiant·es|études|classes|lessen|cours|exams?|examens)\\b",
                                              options: [.caseInsensitive])
        for key in S.allCases where !hidden.contains(key) {
            for language in AppLanguage.allCases {
                let text = key.text(language, product: .teams)
                let range = NSRange(text.startIndex..., in: text)
                XCTAssertNil(student.firstMatch(in: text, range: range), "\(key).\(language): \(text)")
            }
        }
    }

    func testTeamsDisclaimerSaysEverythingRequired() {
        let en = S.disclaimer.text(.en, product: .teams).lowercased()
        XCTAssertTrue(en.contains("not medical professionals"))
        XCTAssertTrue(en.contains("does not diagnose or treat"))
        XCTAssertTrue(en.contains("doctor"))
    }
}

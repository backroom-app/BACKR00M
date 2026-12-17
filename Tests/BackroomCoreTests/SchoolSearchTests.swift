import Foundation
import Testing
@testable import BackroomCore

struct SchoolSearchTests {
    @Test func asksOnlyWithEnoughLetters() {
        #expect(SchoolSearch.query("") == nil)
        #expect(SchoolSearch.query(" w ") == nil, "one letter asks nothing")
        #expect(SchoolSearch.query("  west   view ") == "west view", "spaces are tidied")
    }

    @Test func placeLine() {
        #expect(SchoolSearch.place(city: "Tampa", region: "FL") == "Tampa, FL")
        #expect(SchoolSearch.place(city: nil, region: "FL") == "FL")
        #expect(SchoolSearch.place(city: " ", region: nil) == "")
        #expect(SchoolPlace(name: "Riverview High School", place: "").shown == "Riverview High School")
    }

    @Test func rowsRankAndDropDoubles() {
        let found = [
            SchoolPlace(name: "Lincoln Westview Academy", place: "Omaha, NE"),
            SchoolPlace(name: "Northwest High", place: "Ohio"),
            SchoolPlace(name: "Westview High School", place: "Portland, OR"),
            SchoolPlace(name: "westview high school", place: "Portland, OR"),
            SchoolPlace(name: "  ", place: "Nowhere"),
            SchoolPlace(name: "Westview High School", place: "San Diego, CA"),
        ]
        let rows = SchoolSearch.rows(found, for: "Westview")
        #expect(rows.map(\.shown) == ["Westview High School, Portland, OR", "Westview High School, San Diego, CA",
                                      "Lincoln Westview Academy, Omaha, NE", "Northwest High, Ohio"],
                "names starting with the words first, then a word starting with them, then the rest; the same school once; blank names dropped")
        let many = (0..<40).map { SchoolPlace(name: "School \($0)", place: "") }
        #expect(SchoolSearch.rows(many, for: "school").count == SchoolSearch.most)
    }
}

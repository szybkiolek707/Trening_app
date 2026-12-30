import XCTest
@testable import Trening

final class FormattingTests: XCTestCase {
    func testDurationFormatting() {
        XCTAssertEqual(Formatting.duration(from: -10), "00:00")
        XCTAssertEqual(Formatting.duration(from: 0), "00:00")
        XCTAssertEqual(Formatting.duration(from: 59), "00:59")
        XCTAssertEqual(Formatting.duration(from: 90), "01:30")
        XCTAssertEqual(Formatting.duration(from: 3661), "1:01:01")
    }

    func testWeightTextFormatting() {
        XCTAssertEqual(Formatting.weightText(0), "0")
        XCTAssertEqual(Formatting.weightText(-0.0), "0")
        XCTAssertEqual(Formatting.weightText(60), "60")
        XCTAssertEqual(Formatting.weightText(62.5), "62,5")
        XCTAssertEqual(Formatting.weightText(62.25), "62,25")
        XCTAssertEqual(Formatting.weightText(1.004), "1")
        XCTAssertEqual(Formatting.weightText(100.001), "100")
        XCTAssertEqual(Formatting.weightText(10.501), "10,5")
        XCTAssertEqual(Formatting.weightText(.nan), "0")
        XCTAssertEqual(Formatting.weightText(.infinity), "0")
    }

    func testParseWeight() {
        XCTAssertEqual(Formatting.parseWeight(""), 0)
        XCTAssertEqual(Formatting.parseWeight("   "), 0)
        XCTAssertEqual(Formatting.parseWeight("62,5"), 62.5)
        XCTAssertEqual(Formatting.parseWeight("62.5"), 62.5)
        XCTAssertEqual(Formatting.parseWeight(" 100 "), 100)
        XCTAssertNil(Formatting.parseWeight("-10"))
        XCTAssertNil(Formatting.parseWeight("abc"))
        XCTAssertNil(Formatting.parseWeight("inf"))
        XCTAssertNil(Formatting.parseWeight("infinity"))
        XCTAssertNil(Formatting.parseWeight("nan"))
        XCTAssertNil(Formatting.parseWeight("1e20"))
        XCTAssertNil(Formatting.parseWeight("10001"))
    }

    func testPolishPlurals() {
        XCTAssertEqual(Formatting.polishExerciseCount(0), "0 ćwiczeń")
        XCTAssertEqual(Formatting.polishExerciseCount(1), "1 ćwiczenie")
        XCTAssertEqual(Formatting.polishExerciseCount(2), "2 ćwiczenia")
        XCTAssertEqual(Formatting.polishExerciseCount(4), "4 ćwiczenia")
        XCTAssertEqual(Formatting.polishExerciseCount(5), "5 ćwiczeń")
        XCTAssertEqual(Formatting.polishExerciseCount(12), "12 ćwiczeń")
        XCTAssertEqual(Formatting.polishExerciseCount(14), "14 ćwiczeń")
        XCTAssertEqual(Formatting.polishExerciseCount(22), "22 ćwiczenia")
        XCTAssertEqual(Formatting.polishExerciseCount(101), "101 ćwiczeń")

        XCTAssertEqual(Formatting.polishSetCount(0), "0 serii")
        XCTAssertEqual(Formatting.polishSetCount(1), "1 seria")
        XCTAssertEqual(Formatting.polishSetCount(2), "2 serie")
        XCTAssertEqual(Formatting.polishSetCount(4), "4 serie")
        XCTAssertEqual(Formatting.polishSetCount(5), "5 serii")
        XCTAssertEqual(Formatting.polishSetCount(12), "12 serii")
        XCTAssertEqual(Formatting.polishSetCount(23), "23 serie")
        XCTAssertEqual(Formatting.polishSetCount(101), "101 serii")
    }
}

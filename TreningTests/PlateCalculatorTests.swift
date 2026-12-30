import XCTest
@testable import Trening

final class PlateCalculatorTests: XCTestCase {
    func testExactCalculation() {
        let result = PlateCalculator.calculate(
            targetWeightKg: 100,
            barbellWeightKg: 20,
            enabledPlatesKg: PlateCalculator.defaultAvailablePlatesKg
        )
        XCTAssertFalse(result.isBelowBarbellWeight)
        XCTAssertTrue(result.isExact)
        XCTAssertEqual(result.achievedWeightKg, 100, accuracy: 0.001)
        XCTAssertEqual(result.remainderPerSideKg, 0, accuracy: 0.001)
        XCTAssertEqual(
            result.platesPerSide,
            [
                PlateCount(weightKg: 25, countPerSide: 1),
                PlateCount(weightKg: 15, countPerSide: 1)
            ]
        )
    }

    func testDecimalPlatesNoFloatingPointError() {
        let result = PlateCalculator.calculate(
            targetWeightKg: 62.5,
            barbellWeightKg: 20,
            enabledPlatesKg: PlateCalculator.defaultAvailablePlatesKg
        )
        XCTAssertTrue(result.isExact)
        XCTAssertEqual(result.achievedWeightKg, 62.5, accuracy: 0.001)
        XCTAssertEqual(
            result.platesPerSide,
            [
                PlateCount(weightKg: 20, countPerSide: 1),
                PlateCount(weightKg: 1.25, countPerSide: 1)
            ]
        )
    }

    func testBelowBarbellWeight() {
        let result = PlateCalculator.calculate(
            targetWeightKg: 15,
            barbellWeightKg: 20,
            enabledPlatesKg: PlateCalculator.defaultAvailablePlatesKg
        )
        XCTAssertTrue(result.isBelowBarbellWeight)
        XCTAssertFalse(result.isExact)
        XCTAssertTrue(result.platesPerSide.isEmpty)
        XCTAssertEqual(result.achievedWeightKg, 20, accuracy: 0.001)
    }

    func testEqualToBarbellWeight() {
        let result = PlateCalculator.calculate(
            targetWeightKg: 20,
            barbellWeightKg: 20,
            enabledPlatesKg: PlateCalculator.defaultAvailablePlatesKg
        )
        XCTAssertFalse(result.isBelowBarbellWeight)
        XCTAssertTrue(result.isExact)
        XCTAssertTrue(result.platesPerSide.isEmpty)
    }

    func testNoMatchingPlates() {
        let result = PlateCalculator.calculate(
            targetWeightKg: 60,
            barbellWeightKg: 20,
            enabledPlatesKg: []
        )
        XCTAssertFalse(result.isBelowBarbellWeight)
        XCTAssertFalse(result.isExact)
        XCTAssertTrue(result.platesPerSide.isEmpty)
        XCTAssertEqual(result.achievedWeightKg, 20, accuracy: 0.001)
        XCTAssertEqual(result.remainderPerSideKg, 20, accuracy: 0.001)
    }

    func testUnachievableRemainder() {
        let result = PlateCalculator.calculate(
            targetWeightKg: 61,
            barbellWeightKg: 20,
            enabledPlatesKg: [20, 10, 5]
        )
        XCTAssertFalse(result.isExact)
        XCTAssertEqual(result.achievedWeightKg, 60, accuracy: 0.001)
        XCTAssertEqual(result.remainderPerSideKg, 0.5, accuracy: 0.001)
    }

    func testInvalidAndHugeValuesDoNotCrash() {
        let nanResult = PlateCalculator.calculate(
            targetWeightKg: .nan,
            barbellWeightKg: 20,
            enabledPlatesKg: [20]
        )
        XCTAssertTrue(nanResult.isBelowBarbellWeight)

        let infResult = PlateCalculator.calculate(
            targetWeightKg: .infinity,
            barbellWeightKg: 20,
            enabledPlatesKg: [20]
        )
        XCTAssertTrue(infResult.achievedWeightKg.isFinite)
    }

    func testDuplicatePlatesAreDeduplicated() {
        let result = PlateCalculator.calculate(
            targetWeightKg: 60,
            barbellWeightKg: 20,
            enabledPlatesKg: [20, 20, 10]
        )
        XCTAssertTrue(result.isExact)
        XCTAssertEqual(result.platesPerSide, [PlateCount(weightKg: 20, countPerSide: 1)])
    }
}

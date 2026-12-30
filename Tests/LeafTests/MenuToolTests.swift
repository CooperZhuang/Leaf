import XCTest
@testable import Leaf

final class MenuToolTests: XCTestCase {
    func testDefaultSlotsKeepFourUniqueColumns() {
        let slots = MenuTool.slots(from: MenuTool.defaultRaw)
        XCTAssertEqual(slots, [.awake, .screenCleaning, .pixelRefresh, .eject])
        XCTAssertEqual(slots.count, MenuTool.columnCount)
    }

    func testSlotsDecodeDeduplicatesAndFillsMissingColumns() {
        XCTAssertEqual(MenuTool.slots(from: "awake,awake,volume,unknown"), [.awake, .volume, .screenCleaning, .pixelRefresh])
        XCTAssertEqual(MenuTool.slots(from: "volume,appearance"), [.volume, .appearance, .awake, .screenCleaning])
        XCTAssertEqual(MenuTool.slots(from: "awake,volume,appearance,colorInspection"), [.awake, .volume, .appearance, .colorInspection])
    }

    func testAssigningSwapsExistingColumnOrReplacesEmptySlot() {
        let slots: [MenuTool] = [.awake, .screenCleaning, .pixelRefresh, .eject]
        XCTAssertEqual(MenuTool.assigning(.volume, to: 1, in: slots), [.awake, .volume, .pixelRefresh, .eject])
        XCTAssertEqual(MenuTool.assigning(.eject, to: 0, in: slots), [.eject, .screenCleaning, .pixelRefresh, .awake])
        XCTAssertEqual(MenuTool.assigning(.awake, to: 0, in: slots), slots)
    }

    func testEncodingRoundTripsFourColumns() {
        let slots: [MenuTool] = [.volume, .appearance, .awake, .colorInspection]
        XCTAssertEqual(MenuTool.slots(from: MenuTool.encode(slots)), slots)
    }
}

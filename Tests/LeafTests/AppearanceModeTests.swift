import AppKit
import XCTest
@testable import Leaf

final class AppearanceModeTests: XCTestCase {
    func testAppearanceModesMapToExpectedNSAppearance() {
        XCTAssertNil(AppAppearanceMode.system.nsAppearance)
        XCTAssertEqual(AppAppearanceMode.light.nsAppearance?.name, .aqua)
        XCTAssertEqual(AppAppearanceMode.dark.nsAppearance?.name, .darkAqua)
        XCTAssertEqual(AppAppearanceMode.graphite.nsAppearance?.name, .darkAqua)
    }

    func testPaletteVariantResolutionFollowsStoredAppearance() {
        let key = AppAppearanceMode.storageKey
        let previous = UserDefaults.standard.string(forKey: key)
        defer {
            if let previous {
                UserDefaults.standard.set(previous, forKey: key)
            } else {
                UserDefaults.standard.removeObject(forKey: key)
            }
        }
        let dark = NSAppearance(named: .darkAqua)!
        let light = NSAppearance(named: .aqua)!

        UserDefaults.standard.set(AppAppearanceMode.graphite.rawValue, forKey: key)
        XCTAssertEqual(LeafThemeRuntime.variant(for: dark), .graphite)
        XCTAssertEqual(LeafThemeRuntime.variant(for: light), .graphite)

        UserDefaults.standard.set(AppAppearanceMode.dark.rawValue, forKey: key)
        XCTAssertEqual(LeafThemeRuntime.variant(for: dark), .forest)

        UserDefaults.standard.set(AppAppearanceMode.light.rawValue, forKey: key)
        XCTAssertEqual(LeafThemeRuntime.variant(for: light), .light)

        UserDefaults.standard.set(AppAppearanceMode.system.rawValue, forKey: key)
        XCTAssertEqual(LeafThemeRuntime.variant(for: dark), .graphite)
        XCTAssertEqual(LeafThemeRuntime.variant(for: light), .light)

        UserDefaults.standard.removeObject(forKey: key)
        XCTAssertEqual(LeafThemeRuntime.mode, .defaultMode)
    }

    @MainActor
    func testApplyToApplicationUpdatesNSAppAppearance() {
        let app = NSApplication.shared
        let previous = app.appearance
        defer { app.appearance = previous }

        AppAppearanceMode.dark.applyToApplication()
        XCTAssertEqual(app.appearance?.name, .darkAqua)

        AppAppearanceMode.light.applyToApplication()
        XCTAssertEqual(app.appearance?.name, .aqua)

        AppAppearanceMode.system.applyToApplication()
        XCTAssertNil(app.appearance)
    }
}

import XCTest
@testable import Backroom

@MainActor
final class ModuleRegistryTests: XCTestCase {
    func testRemovingAModuleForgetsItsSwitch() {
        let id = "test-forget-\(UUID().uuidString)"
        ModuleRoles.setOn(false, moduleID: id, role: .streaming)
        ModuleRegistry.shared.uninstall(moduleID: id)
        XCTAssertTrue(ModuleRoles.isOn(id, .streaming))
    }
}

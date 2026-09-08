import XCTest
@testable import HealthMd

@MainActor
final class PurchaseManagerTests: XCTestCase {
    func testPersonalBuildAllowsExportsAfterQuotaAndRefresh() async {
        let manager = PurchaseManager()
        manager.setUnlocked(false)
        manager.setFreeExportsUsed(PurchaseManager.freeExportLimit)
        for _ in 0...PurchaseManager.freeExportLimit { manager.recordExportUse() }
        await manager.refreshStatus()

        XCTAssertTrue(manager.isUnlocked)
        XCTAssertTrue(manager.canExport)
        XCTAssertTrue(manager.canExport(jobID: UUID()))
        XCTAssertEqual(manager.freeExportsUsed, 0)
        XCTAssertEqual(manager.freeExportsRemaining, 0)
    }
}

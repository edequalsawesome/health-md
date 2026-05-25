//
//  PurchaseManagerTests.swift
//  HealthMdTests
//
//  Tests for the legacy purchase facade.
//

import XCTest
@testable import HealthMd

@MainActor
final class PurchaseManagerTests: XCTestCase {
    private static var retainedManagers: [PurchaseManager] = []

    private func makeManager() -> PurchaseManager {
        let manager = PurchaseManager(
            keychain: FakeKeychainStore(),
            defaults: FakeUserDefaults()
        )
        Self.retainedManagers.append(manager)
        return manager
    }

    private func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = day
        components.timeZone = TimeZone(identifier: "UTC")
        return Calendar(identifier: .gregorian).date(from: components)!
    }

    func testIsLegacyUnlock_grandfathersAnyInstallBeforeCutoff() {
        XCTAssertTrue(PurchaseManager.isLegacyUnlock(originalPurchaseDate: date(2026, 1, 1)))
        XCTAssertTrue(PurchaseManager.isLegacyUnlock(originalPurchaseDate: date(2026, 3, 15)))
        XCTAssertTrue(PurchaseManager.isLegacyUnlock(originalPurchaseDate: date(2026, 4, 14)))
    }

    func testIsLegacyUnlock_doesNotGrandfatherInstallsAtOrAfterCutoff() {
        XCTAssertFalse(PurchaseManager.isLegacyUnlock(originalPurchaseDate: PurchaseManager.grandfatherCutoffDate))
        XCTAssertFalse(PurchaseManager.isLegacyUnlock(originalPurchaseDate: date(2026, 9, 1)))
    }

    func testPurchaseFacadeAlwaysAllowsExport() async {
        let manager = makeManager()

        XCTAssertTrue(manager.isUnlocked)
        XCTAssertTrue(manager.canExport)
        XCTAssertTrue(manager.canExportFree)
        XCTAssertEqual(manager.freeExportsUsed, 0)
        XCTAssertEqual(manager.freeExportsRemaining, PurchaseManager.freeExportLimit)

        manager.recordExportUse()
        XCTAssertTrue(manager.canExport)
        XCTAssertEqual(manager.freeExportsUsed, 0)

        manager.setUnlocked(false)
        XCTAssertTrue(manager.isUnlocked)

        await manager.refreshStatus()
        XCTAssertTrue(manager.isUnlocked)
        XCTAssertNil(manager.purchaseError)
    }

    func testPurchaseAndRestoreAreNoOpsThatKeepExportsAvailable() async {
        let manager = makeManager()

        await manager.purchase()
        XCTAssertTrue(manager.isUnlocked)
        XCTAssertFalse(manager.isPurchasing)
        XCTAssertNil(manager.purchaseError)

        await manager.restore()
        XCTAssertTrue(manager.isUnlocked)
        XCTAssertFalse(manager.isRestoring)
        XCTAssertNil(manager.purchaseError)
    }
}

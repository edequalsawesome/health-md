import Foundation
import Combine

/// Legacy purchase facade kept so older call sites and tests can compile.
/// Exports are intentionally ungated.
@MainActor
final class PurchaseManager: ObservableObject {
    static let shared = PurchaseManager()

    static let productID = "com.codybontecou.obsidianhealth.unlock"
    static let freeExportLimit = 3
    static let grandfatherCutoffDate: Date = makeUTCDate(year: 2026, month: 4, day: 26)

    @Published private(set) var isUnlocked: Bool = true
    @Published private(set) var isLegacyUser: Bool = false
    @Published private(set) var isPurchasing: Bool = false
    @Published private(set) var isRestoring: Bool = false
    @Published private(set) var purchaseError: String? = nil

    var freeExportsUsed: Int { 0 }
    var freeExportsRemaining: Int { Self.freeExportLimit }
    var canExportFree: Bool { true }
    var canExport: Bool { true }

    var analyticsQuotaState: PricingAnalyticsQuotaState {
        PricingAnalyticsQuotaState(
            freeExportsUsed: 0,
            freeExportsRemaining: Self.freeExportLimit
        )
    }

    private init() {}

    init(keychain _: KeychainStoring, defaults _: UserDefaultsStoring) {}

    func setUnlocked(_ value: Bool) {
        isUnlocked = true
    }

    func setFreeExportsUsed(_ count: Int) {}

    func refreshStatus() async {
        isLegacyUser = false
        isUnlocked = true
        purchaseError = nil
    }

    func loadProduct() async {}

    func purchase() async {
        purchaseError = nil
        isPurchasing = false
        isUnlocked = true
    }

    func restore() async {
        purchaseError = nil
        isRestoring = false
        isUnlocked = true
    }

    func resetFreeExports() {
        objectWillChange.send()
    }

    func recordExportUse() {}

    func debugVerifyReceipt() async -> String {
        "Exports are unlocked. Receipt verification is disabled in this build."
    }

    static func isLegacyUnlock(originalPurchaseDate: Date) -> Bool {
        originalPurchaseDate < grandfatherCutoffDate
    }

    private static func makeUTCDate(year: Int, month: Int, day: Int) -> Date {
        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = day
        components.timeZone = TimeZone(identifier: "UTC")
        return Calendar(identifier: .gregorian).date(from: components)!
    }
}

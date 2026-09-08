import Combine
import Foundation

nonisolated enum HealthMdPurchaseOption: String, CaseIterable, Identifiable, Sendable {
    case individual
    case family
    case familyUpgrade

    var id: String { rawValue }

    // Kept for historical analytics fixtures; this personal build never loads StoreKit products.
    var productID: String {
        switch self {
        case .individual: "com.codybontecou.obsidianhealth.unlock"
        case .family: "com.codybontecou.obsidianhealth.unlock.family"
        case .familyUpgrade: "com.codybontecou.obsidianhealth.unlock.family.upgrade"
        }
    }
}

/// Personal distribution: export access is local and unrestricted.
@MainActor
final class PurchaseManager: ObservableObject {
    static let shared = PurchaseManager()
    static let productID = HealthMdPurchaseOption.individual.productID
    static let familyProductID = HealthMdPurchaseOption.family.productID
    static let familyUpgradeProductID = HealthMdPurchaseOption.familyUpgrade.productID
    static let productIDs = HealthMdPurchaseOption.allCases.map(\.productID)
    static let freeExportLimit = 10
    static let grandfatherCutoffDate = Date.distantPast

    @Published private(set) var isUnlocked = true
    @Published private(set) var isLegacyUser = false

    var freeExportsUsed: Int { 0 }
    var freeExportsRemaining: Int { 0 }
    var canExportFree: Bool { true }
    var canExport: Bool { true }
    var isIndividualUnlocked: Bool { true }
    var isFamilyUnlocked: Bool { false }
    var canBuyFamilyUpgrade: Bool { false }
    func canExport(jobID: UUID) -> Bool { true }
    var analyticsQuotaState: PricingAnalyticsQuotaState {
        PricingAnalyticsQuotaState(freeExportsUsed: 0, freeExportsRemaining: 0)
    }

    init() {}

    func setUnlocked(_ value: Bool) { isUnlocked = true }
    func setLegacyUser(_ value: Bool) { isLegacyUser = value }
    func setFreeExportsUsed(_ count: Int) {}
    func recordExportUse() {}
    func recordExportUse(jobID: UUID) throws {}
    func refreshStatus() async { isUnlocked = true }
}

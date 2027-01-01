// The Godot export starts this adapter only in the local StoreKit scheme.
// Orders expire with the process. Earned rewards survive until Godot has
// committed the coin balance and its matching token to the same save.
import Foundation

struct Order: Codable {
    let id: Int
    let action: String
    let pack: String
}

struct DisplayState: Codable {
    var sequence = 0
    var prices: [String:String] = [:]
    var owned: [String] = []
    var done = 0
    var presenting = 0
    var result = ""
    var reward = ""
    var privacy = false
    var ads = true
}

// A test operator can inspect this run in Files. Never accept a string
// from a request, transaction or ad network as a cell in the report.
final class SessionReport {
    enum Event: String, CaseIterable {
        case deliveries, adOffers, adFirstTaps, rallyPreviews, coastPreviews
        case buyRequested, buyVerified, buyPending, buyCancelled, buyFailed
        case restoreRequested, restoreCompleted, restoreFailed
        case adRequested, adImpression, adEarned, adSkipped, adUnavailable, adCancelled
    }
    private let file: URL
    private var counts: [Event:Int] = [:]

    init(file: URL) {
        self.file = file
        write()
    }

    func record(_ event: Event) {
        counts[event, default: 0] += 1
        write()
    }

    func readViews(_ bytes: Data) {
        guard let values = try? JSONDecoder().decode([String:Int].self, from: bytes) else { return }
        for event: Event in [.deliveries, .adOffers, .adFirstTaps, .rallyPreviews, .coastPreviews] {
            if let total = values[event.rawValue], total > counts[event, default: 0] {
                counts[event] = total
            }
        }
        write()
    }

    private func write() {
        let lines = Event.allCases.map { "\($0.rawValue),\(counts[$0, default: 0])" }
        let csv = "Test event,This launch\n" + lines.joined(separator: "\n") + "\n"
        // A failed report must never hold up a purchase or an earned tip.
        try? csv.write(to: file, atomically: true, encoding: .utf8)
    }
}

final class CounterFiles {
    let root: URL
    let report: SessionReport?
    var state = DisplayState()
    private var last = 0
    private var dirty = true
    private let fm = FileManager.default

    init(root: URL, report: SessionReport? = nil) throws {
        self.root = root
        self.report = report
        try fm.createDirectory(at: root, withIntermediateDirectories: true)
        for name in ["order", "state", "cancel", "views", "reading"] where fm.fileExists(atPath: file(name).path) {
            try fm.removeItem(at: file(name))
        }
        state.reward = (try? String(contentsOf: file("earned"), encoding: .utf8)) ?? ""
        state.ads = state.reward.isEmpty
        flush()
    }

    private func file(_ name: String) -> URL { root.appendingPathComponent(name) }

    func publish() {
        state.sequence += 1
        dirty = true
        flush()
    }

    private func flush() {
        guard dirty else { return }
        do {
            try JSONEncoder().encode(state).write(to: file("state"), options: .atomic)
            dirty = false
        } catch { /* Retry on the next poll. */ }
    }

    func cancelled(_ order: Order) -> Bool {
        guard let raw = try? String(contentsOf: file("cancel"), encoding: .utf8),
              let id = Int(raw) else { return false }
        return order.id <= id
    }

    func presenting(_ order: Order?) {
        state.presenting = order?.id ?? 0
        publish()
    }

    func grant() {
        guard state.reward.isEmpty else { return }
        state.reward = UUID().uuidString
        report?.record(.adEarned)
        state.ads = false
        persist()
        publish()
    }

    private func persist() {
        try? state.reward.write(to: file("earned"), atomically: true, encoding: .utf8)
    }

    func poll() -> Order? {
        flush()
        // Claim one complete snapshot. A newer one may arrive as we read.
        if let report, fm.fileExists(atPath: file("views").path) {
            let reading = file("reading")
            do {
                try fm.moveItem(at: file("views"), to: reading)
                defer { try? fm.removeItem(at: reading) }
                report.readViews(try Data(contentsOf: reading))
            } catch { /* Reporting is optional. */ }
        }
        if !state.reward.isEmpty {
            if !fm.fileExists(atPath: file("earned").path) { persist() }
            if (try? String(contentsOf: file("ack"), encoding: .utf8)) == state.reward {
                if fm.fileExists(atPath: file("earned").path) {
                    do { try fm.removeItem(at: file("earned")) } catch { return nil }
                }
                try? fm.removeItem(at: file("ack"))
                state.reward = ""
                state.ads = true
                publish()
            }
        }
        guard last == state.done, fm.fileExists(atPath: file("order").path),
              let bytes = try? Data(contentsOf: file("order")),
              let order = try? JSONDecoder().decode(Order.self, from: bytes),
              order.id > last else { return nil }
        try? fm.removeItem(at: file("order"))
        last = order.id
        switch order.action {
        case "buy": report?.record(.buyRequested)
        case "restore": report?.record(.restoreRequested)
        case "ad": report?.record(.adRequested)
        default: break
        }
        return order
    }

    func finish(_ order: Order, _ result: String) {
        guard last == order.id, state.done < last else { return }
        state.presenting = 0
        state.done = last
        state.result = result
        publish()
        switch (order.action, result) {
        case ("buy", "owned"): report?.record(.buyVerified)
        case ("buy", "cancelled"): report?.record(.buyCancelled)
        case ("buy", "pending"): report?.record(.buyPending)
        case ("buy", _): report?.record(.buyFailed)
        case ("restore", "restored"): report?.record(.restoreCompleted)
        case ("restore", _): report?.record(.restoreFailed)
        case ("ad", "skipped"): report?.record(.adSkipped)
        case ("ad", "cancelled"): report?.record(.adCancelled)
        case ("ad", "unavailable"), ("ad", "failed"): report?.record(.adUnavailable)
        default: break
        }
    }
}

#if os(iOS)
import UIKit
import StoreKit
import GoogleMobileAds
import UserMessagingPlatform

@_cdecl("ddi_start_test_counter")
public func ddiStartTestCounter() {
    guard ProcessInfo.processInfo.environment["DDI_LOCAL_STORE"] == "1",
          let support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else { return }
    let report = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first.map {
        SessionReport(file: $0.appendingPathComponent("Test Shop.csv"))
    }
    guard let files = try? CounterFiles(root: support.appendingPathComponent("TestCounter"), report: report) else { return }
    setenv("DDI_TEST_COUNTER", files.root.path, 1)
    Task { @MainActor in
        Shop.current = Shop(files: files)
        Shop.current?.start()
    }
}

@MainActor
private final class Shop: NSObject, FullScreenContentDelegate {
    static var current: Shop?
    let files: CounterFiles
    let ids = ["rally":"local.dontdropit.rally", "coast":"local.dontdropit.coast"]
    private var products: [String:Product] = [:]
    private var showing: RewardedAd?
    private var video: Order?
    private var earned = false
    private var countedImpression = false
    private var initialised = false

    init(files: CounterFiles) { self.files = files }

    func start() {
        Task {
            for await update in Transaction.updates {
                if case .verified(let transaction) = update, ids.values.contains(transaction.productID) {
                    await refresh()
                    await transaction.finish()
                }
            }
        }
        Task {
            await refresh()
            await catalog()
        }
        Task {
            while !Task.isCancelled {
                if let order = files.poll() { await handle(order) }
                try? await Task.sleep(nanoseconds: 250_000_000)
            }
        }
    }

    private func catalog() async {
        guard let list = try? await Product.products(for: Array(ids.values)) else { return }
        for product in list where product.type == .nonConsumable {
            if let key = ids.first(where: { $0.value == product.id })?.key {
                products[key] = product
                files.state.prices[key] = product.displayPrice
            }
        }
        files.publish()
    }

    private func refresh() async {
        var keys = Set<String>()
        for await value in Transaction.currentEntitlements {
            guard case .verified(let item) = value, item.revocationDate == nil,
                  let key = ids.first(where: { $0.value == item.productID })?.key else { continue }
            keys.insert(key)
        }
        files.state.owned = keys.sorted()
        files.publish()
    }

    private func handle(_ order: Order) async {
        do {
            switch order.action {
            case "restore":
                try await AppStore.sync()
                await refresh()
                await catalog()
                files.finish(order, "restored")
            case "buy":
                guard let product = products[order.pack], !files.state.owned.contains(order.pack) else {
                    files.finish(order, "failed")
                    return
                }
                switch try await product.purchase() {
                case .success(.verified(let item)) where item.productID == product.id && item.revocationDate == nil:
                    await refresh()
                    await item.finish()
                    files.finish(order, files.state.owned.contains(order.pack) ? "owned" : "pending")
                case .pending: files.finish(order, "pending")
                case .userCancelled: files.finish(order, "cancelled")
                default: files.finish(order, "failed")
                }
            case "ad":
                try await advertise(order)
            case "privacy":
                try await ConsentForm.presentPrivacyOptionsForm(from: nil)
                updatePrivacy()
                files.finish(order, "closed")
            default: files.finish(order, "failed")
            }
        } catch {
            files.finish(order, order.action == "ad" ? "unavailable" : "failed")
        }
    }

    private func updatePrivacy() {
        files.state.privacy = ConsentInformation.shared.privacyOptionsRequirementStatus == .required
        files.publish()
    }

    private func withdrawn(_ order: Order) -> Bool {
        if !files.cancelled(order) { return false }
        files.finish(order, "cancelled")
        return true
    }

    private func advertise(_ order: Order) async throws {
        if withdrawn(order) { return }
        guard video == nil, files.state.ads, UIApplication.shared.applicationState == .active else {
            files.finish(order, "unavailable")
            return
        }
        // Defer all ad network work until someone asks for the bonus.
        let info = ConsentInformation.shared
        let updated = await withCheckedContinuation { (continuation: CheckedContinuation<Bool,Never>) in
            info.requestConsentInfoUpdate(with: RequestParameters()) { error in
                continuation.resume(returning: error == nil)
            }
        }
        updatePrivacy()
        if withdrawn(order) { return }
        guard updated else { files.finish(order, "unavailable"); return }
        files.presenting(order)
        try await ConsentForm.loadAndPresentIfRequired(from: nil)
        files.presenting(nil)
        updatePrivacy()
        if withdrawn(order) { return }
        guard info.canRequestAds else { files.finish(order, "unavailable"); return }
        if !initialised {
            MobileAds.shared.requestConfiguration.maxAdContentRating = .general
            _ = await MobileAds.shared.start()
            initialised = true
        }
        if withdrawn(order) { return }
        let request = Request()
        let extras = Extras()
        extras.additionalParameters = ["npa":"1"]
        request.register(extras)
        let ad = try await RewardedAd.load(with: "ca-app-pub-3940256099942544/1712485313", request: request)
        if withdrawn(order) { return }
        guard UIApplication.shared.applicationState == .active else {
            files.finish(order, "unavailable")
            return
        }
        showing = ad
        video = order
        earned = false
        countedImpression = false
        ad.fullScreenContentDelegate = self
        files.presenting(order)
        ad.present(from: nil) { [weak self] in
            guard let self, self.video?.id == order.id, !self.earned else { return }
            self.earned = true
            self.files.grant()
        }
    }

    func adDidRecordImpression(_ ad: FullScreenPresentingAd) {
        if video != nil && !countedImpression {
            countedImpression = true
            files.report?.record(.adImpression)
        }
    }

    func adDidDismissFullScreenContent(_ ad: FullScreenPresentingAd) {
        endVideo(earned ? "earned" : "skipped")
    }

    func ad(_ ad: FullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error) {
        endVideo("unavailable")
    }

    private func endVideo(_ result: String) {
        if let order = video { files.finish(order, result) }
        showing = nil
        video = nil
    }
}
#endif

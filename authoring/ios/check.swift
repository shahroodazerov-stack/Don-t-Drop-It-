// Run the Foundation-only half of the bridge on Linux without Apple frameworks.
// cat authoring/ios/{Counter,check}.swift | swift -
let fm = FileManager.default
let folder = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString)
defer { try? fm.removeItem(at: folder) }
try fm.createDirectory(at: folder, withIntermediateDirectories: true)
let reportURL = folder.appendingPathComponent("Test Shop.csv")
func reportText() -> String { (try? String(contentsOf: reportURL, encoding: .utf8)) ?? "" }
let files = try CounterFiles(root: folder, report: SessionReport(file: reportURL))
func request(_ id: Int) throws {
    let order = Order(id: id, action: "ad", pack: "")
    try JSONEncoder().encode(order).write(to: folder.appendingPathComponent("order"), options: .atomic)
}
try request(1)
let first = files.poll()!
precondition(first.id == 1 && first.action == "ad")
try request(2)
precondition(files.poll() == nil)
files.presenting(first)
precondition(files.state.presenting == first.id)
files.grant()
let token = files.state.reward
files.grant()
precondition(!token.isEmpty && files.state.reward == token && !files.state.ads)
files.finish(first, "earned")
files.finish(first, "failed")
precondition(files.state.result == "earned" && files.state.presenting == 0)
precondition(reportText().contains("adEarned,1\n") && reportText().contains("adRequested,1\n"))
precondition(!reportText().contains(token) && reportText().contains("adUnavailable,0\n"))
let restarted = try CounterFiles(root: folder, report: SessionReport(file: reportURL))
precondition(reportText().contains("adEarned,0\n"))
precondition(restarted.poll() == nil && restarted.state.reward == token)
let ack = folder.appendingPathComponent("ack")
try "old".write(to: ack, atomically: true, encoding: .utf8)
precondition(restarted.poll() == nil && !restarted.state.ads)
try token.write(to: ack, atomically: true, encoding: .utf8)
precondition(restarted.poll() == nil && restarted.state.ads)
let end = try CounterFiles(root: folder, report: SessionReport(file: reportURL))
precondition(end.state.reward.isEmpty)
print("Reward recovered once. Stale orders and acknowledgements ignored.")

// Optional end-to-end check from the repository root. Substitute only the
// external store decisions. Use the shipping file protocol in both processes.
if let godot = ProcessInfo.processInfo.environment["GODOT"] {
    end.state.prices["rally"] = "€2,99"
    end.publish()
    let client = Process()
    client.executableURL = URL(fileURLWithPath: godot)
    client.arguments = ["--headless", "--path", "game", "-s", "res://tests/phone.gd", "--", "--qa", folder.path]
    try client.run()
    let until = Date().addingTimeInterval(60)
    var actions: [String] = []
    while client.isRunning && Date() < until {
        if let order = end.poll() {
            actions.append(order.action)
            switch order.action {
            case "buy":
                precondition(order.pack == "rally")
                end.state.owned = [order.pack]
                end.finish(order, "owned")
            case "restore":
                end.state.owned = []
                end.finish(order, "restored")
            case "ad":
                end.grant()
                end.finish(order, "earned")
            default: fatalError("Unexpected order")
            }
        }
        Thread.sleep(forTimeInterval: 0.02)
    }
    if client.isRunning { client.terminate() }
    client.waitUntilExit()
    precondition(client.terminationStatus == 0 && end.state.reward.isEmpty)
    precondition(actions == ["buy","restore","ad"])
    for counter in ["deliveries,1", "adOffers,1", "adFirstTaps,1", "rallyPreviews,1", "coastPreviews,0",
                    "buyVerified,1", "restoreCompleted,1", "adRequested,1", "adImpression,0", "adEarned,1"] {
        precondition(reportText().contains(counter + "\n"))
    }
    print("Swift received all orders and the matching acknowledgement. Session counts match.")
}

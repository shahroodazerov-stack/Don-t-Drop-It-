// Run the Foundation-only half of the bridge on Linux without Apple frameworks.
// cat authoring/ios/{Counter,check}.swift | swift -
let fm = FileManager.default
let folder = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString)
defer { try? fm.removeItem(at: folder) }
let files = try CounterFiles(root: folder)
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
let restarted = try CounterFiles(root: folder)
precondition(restarted.poll() == nil && restarted.state.reward == token)
let ack = folder.appendingPathComponent("ack")
try "old".write(to: ack, atomically: true, encoding: .utf8)
precondition(restarted.poll() == nil && !restarted.state.ads)
try token.write(to: ack, atomically: true, encoding: .utf8)
precondition(restarted.poll() == nil && restarted.state.ads)
let end = try CounterFiles(root: folder)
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
    print("Swift received all orders and the matching acknowledgement.")
}

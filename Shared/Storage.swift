import Foundation

/// What Just a Phone keeps, where the app, the widget and the scheduler can all read it. Nothing leaves the phone.
struct Storage {
    /// The app group's name, which whoever builds the project sets in Config.
    static let group = Bundle.main.object(forInfoDictionaryKey: "JustAPhoneGroup") as? String ?? ""

    let defaults = UserDefaults(suiteName: Storage.group) ?? .standard

    var plan: Plan {
        get { read("plan") ?? Plan() }
        nonmutating set { write(newValue, "plan") }
    }

    var shortcuts: [Shortcut] {
        get { read("shortcuts") ?? Shortcut.first }
        nonmutating set { write(newValue, "shortcuts") }
    }

    func read<Value: Decodable>(_ key: String) -> Value? {
        defaults.data(forKey: key).flatMap { try? JSONDecoder().decode(Value.self, from: $0) }
    }

    func write(_ value: some Encodable, _ key: String) {
        if let data = try? JSONEncoder().encode(value) { defaults.set(data, forKey: key) }
    }
}

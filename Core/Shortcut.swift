import Foundation

/// An app on the plain home screen: a name, and the address that opens the app.
public struct Shortcut: Codable, Hashable, Identifiable, Sendable {
    /// How many the largest widget has room for.
    public static let most = 8

    public var id: String
    public var name: String
    public var address: String

    public init(id: String = UUID().uuidString, name: String, address: String) {
        (self.id, self.name, self.address) = (id, name, address)
    }

    /// The address, where it is one: a scheme and a colon at the least.
    public var url: URL? {
        guard let url = URL(string: address.trimmingCharacters(in: .whitespaces)), url.scheme?.isEmpty == false
        else { return nil }
        return url
    }

    /// The link a widget opens Just a Phone with, which then opens the app: it names the shortcut, never an address, so that
    /// a link from elsewhere opens nothing that is not on the list.
    public var link: URL? {
        var parts = URLComponents()
        (parts.scheme, parts.host, parts.path) = ("justaphone", "open", "/" + id)
        return parts.url
    }

    /// The shortcut of `list` that `link` names.
    public static func named(by link: URL, in list: [Shortcut]) -> Shortcut? {
        guard link.scheme == "justaphone", link.host() == "open" else { return nil }
        return list.first { $0.id == link.lastPathComponent }
    }

    /// Apple's apps, by the addresses they answer to. Apple documents those of Phone, Messages, Mail and FaceTime;
    /// the rest work today without a promise.
    public static let known: [Shortcut] = [
        .init(id: "phone", name: "Phone", address: "mobilephone://"),
        .init(id: "messages", name: "Messages", address: "sms:"),
        .init(id: "facetime", name: "FaceTime", address: "facetime:"),
        .init(id: "mail", name: "Mail", address: "message://"),
        .init(id: "maps", name: "Maps", address: "maps://"),
        .init(id: "camera", name: "Camera", address: "camera://"),
        .init(id: "photos", name: "Photos", address: "photos-redirect://"),
        .init(id: "music", name: "Music", address: "music://"),
        .init(id: "podcasts", name: "Podcasts", address: "podcasts://"),
        .init(id: "calendar", name: "Calendar", address: "calshow://"),
        .init(id: "reminders", name: "Reminders", address: "x-apple-reminderkit://"),
        .init(id: "notes", name: "Notes", address: "mobilenotes://"),
        .init(id: "weather", name: "Weather", address: "weather://"),
        .init(id: "clock", name: "Clock", address: "clock-alarm://"),
        .init(id: "wallet", name: "Wallet", address: "wallet://"),
        .init(id: "books", name: "Books", address: "ibooks://"),
    ]

    public static let first: [Shortcut] = known.filter { ["phone", "messages", "maps", "camera"].contains($0.id) }
}

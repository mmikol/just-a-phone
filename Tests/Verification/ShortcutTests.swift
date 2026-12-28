import Foundation
import Testing
@testable import JustAPhoneCore

@Suite struct ShortcutTests {
    @Test func aLinkFindsItsShortcutAndNothingElse() throws {
        let list = Shortcut.first
        for shortcut in list {
            #expect(Shortcut.named(by: try #require(shortcut.link), in: list) == shortcut)
        }
        for link in ["justaphone://open/none", "justaphone://close/phone", "https://open/phone", "justaphone://open"] {
            #expect(Shortcut.named(by: try #require(URL(string: link)), in: list) == nil, "\(link)")
        }
    }

    @Test func anAddressNeedsAScheme() {
        #expect(Shortcut(name: "A", address: "spotify:").url != nil)
        #expect(Shortcut(name: "A", address: " spotify:// ").url != nil)
        #expect(Shortcut(name: "A", address: "spotify").url == nil)
        #expect(Shortcut(name: "A", address: "").url == nil)
    }

    @Test func everyKnownAppHasAnAddressAndAnIdOfItsOwn() {
        #expect(Shortcut.known.allSatisfy { $0.url != nil })
        #expect(Set(Shortcut.known.map(\.id)).count == Shortcut.known.count)
        #expect(Shortcut.first.count == 4)
    }
}

import SwiftUI

@main
struct JustAPhoneApp: App {
    @State private var model = Model()
    @Environment(\.scenePhase) private var phase
    @Environment(\.openURL) private var openURL

    var body: some Scene {
        WindowGroup {
            Group {
                if model.isAllowed { HomeScreen() } else { WelcomeScreen() }
            }
            .environment(model)
            .preferredColorScheme(.dark)
            .tint(.white)
            .onOpenURL { link in
                guard let shortcut = Shortcut.named(by: link, in: model.shortcuts), let url = shortcut.url else { return }
                openURL(url) { opened in
                    if !opened { model.problem = "\(shortcut.name) did not open." }
                }
            }
            .onChange(of: phase) { if phase == .active { model.refresh() } }
        }
    }
}

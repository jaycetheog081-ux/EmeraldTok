import SwiftUI
import UIKit

@main
struct EmeraldTokApp: App {
    @StateObject private var prefs = ETKPrefsModel()

    init() {
        let accent = UIColor(red: 82.0 / 255.0, green: 242.0 / 255.0, blue: 166.0 / 255.0, alpha: 1.0)
        let textColor = UIColor(red: 233.0 / 255.0, green: 255.0 / 255.0, blue: 246.0 / 255.0, alpha: 1.0)

        UISegmentedControl.appearance().selectedSegmentTintColor = accent
        UISegmentedControl.appearance().setTitleTextAttributes([.foregroundColor: UIColor.black.withAlphaComponent(0.85)], for: .selected)
        UISegmentedControl.appearance().setTitleTextAttributes([.foregroundColor: textColor], for: .normal)
        UINavigationBar.appearance().tintColor = accent
        UINavigationBar.appearance().titleTextAttributes = [.foregroundColor: textColor]
        UINavigationBar.appearance().largeTitleTextAttributes = [.foregroundColor: textColor]
        UISwitch.appearance().onTintColor = accent
    }

    var body: some Scene {
        WindowGroup {
            ETKContentView()
                .environmentObject(prefs)
                .preferredColorScheme(.dark)
        }
    }
}

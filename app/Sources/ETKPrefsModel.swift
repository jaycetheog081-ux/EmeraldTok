//
//  ETKPrefsModel.swift
//  EmeraldTok — persistent tweak preferences for the IPA and the dylib.
//

import Combine
import Foundation
import SwiftUI

final class ETKPrefsModel: ObservableObject {
    static let domain = "com.emerald.emeraldtok"

    private let defaults: UserDefaults

    // General
    @Published var enabled: Bool { didSet { save("enabled", enabled) } }
    @Published var showButton: Bool { didSet { save("showButton", showButton) } }
    @Published var lockSettings: Bool { didSet { save("lockSettings", lockSettings) } }
    @Published var keepAwake: Bool { didSet { save("keepAwake", keepAwake) } }
    @Published var hapticsOff: Bool { didSet { save("hapticsOff", hapticsOff) } }

    // Fonts
    @Published var fontEnabled: Bool { didSet { save("fontEnabled", fontEnabled) } }
    @Published var fontFamily: String { didSet { save("fontFamily", fontFamily) } }
    @Published var fontBold: Bool { didSet { save("fontBold", fontBold) } }
    @Published var fontScale: Double { didSet { save("fontScale", fontScale) } }

    // Colours and theme
    @Published var accentEnabled: Bool { didSet { save("accentEnabled", accentEnabled) } }
    @Published var accentHex: String { didSet { save("accentHex", accentHex) } }
    @Published var brandRemap: Bool { didSet { save("brandRemap", brandRemap) } }
    @Published var style: Int { didSet { save("style", style) } }
    @Published var tabBarEnabled: Bool { didSet { save("tabBarEnabled", tabBarEnabled) } }
    @Published var tabBarHex: String { didSet { save("tabBarHex", tabBarHex) } }
    @Published var tabBarTintHex: String { didSet { save("tabBarTintHex", tabBarTintHex) } }
    @Published var tabBarTranslucent: Bool { didSet { save("tabBarTranslucent", tabBarTranslucent) } }
    @Published var navBarEnabled: Bool { didSet { save("navBarEnabled", navBarEnabled) } }
    @Published var navBarHex: String { didSet { save("navBarHex", navBarHex) } }
    @Published var navBarTintHex: String { didSet { save("navBarTintHex", navBarTintHex) } }

    // Tabs
    @Published var hideTab1: Bool { didSet { save("hideTab1", hideTab1) } }
    @Published var hideTab2: Bool { didSet { save("hideTab2", hideTab2) } }
    @Published var hideTab3: Bool { didSet { save("hideTab3", hideTab3) } }
    @Published var hideTab4: Bool { didSet { save("hideTab4", hideTab4) } }
    @Published var hideTab5: Bool { didSet { save("hideTab5", hideTab5) } }
    @Published var hideTabBar: Bool { didSet { save("hideTabBar", hideTabBar) } }

    // Filters
    @Published var hideLabelsEnabled: Bool { didSet { save("hideLabelsEnabled", hideLabelsEnabled) } }
    @Published var hideTokens: String { didSet { save("hideTokens", hideTokens) } }

    // Playback
    @Published var playbackEnabled: Bool { didSet { save("playbackEnabled", playbackEnabled) } }
    @Published var playbackSpeed: Double { didSet { save("playbackSpeed", playbackSpeed) } }
    @Published var loopVideo: Bool { didSet { save("loopVideo", loopVideo) } }
    @Published var muted: Bool { didSet { save("muted", muted) } }

    // Region
    @Published var regionEnabled: Bool { didSet { save("regionEnabled", regionEnabled) } }
    @Published var region: String { didSet { save("region", region) } }

    // Floating button
    @Published var buttonScale: Double { didSet { save("buttonScale", buttonScale) } }

    init() {
        let store = UserDefaults(suiteName: Self.domain) ?? .standard
        defaults = store

        enabled = Self.boolValue(store, "enabled", true)
        showButton = Self.boolValue(store, "showButton", true)
        lockSettings = Self.boolValue(store, "lockSettings", false)
        keepAwake = Self.boolValue(store, "keepAwake", false)
        hapticsOff = Self.boolValue(store, "hapticsOff", false)

        fontEnabled = Self.boolValue(store, "fontEnabled", false)
        fontFamily = Self.stringValue(store, "fontFamily", "System (SF)")
        fontBold = Self.boolValue(store, "fontBold", false)
        fontScale = Self.doubleValue(store, "fontScale", 1.0)

        accentEnabled = Self.boolValue(store, "accentEnabled", false)
        accentHex = Self.stringValue(store, "accentHex", "#52F2A6")
        brandRemap = Self.boolValue(store, "brandRemap", false)
        style = Self.intValue(store, "style", 0)
        tabBarEnabled = Self.boolValue(store, "tabBarEnabled", false)
        tabBarHex = Self.stringValue(store, "tabBarHex", "#081F1B")
        tabBarTintHex = Self.stringValue(store, "tabBarTintHex", "#52F2A6")
        tabBarTranslucent = Self.boolValue(store, "tabBarTranslucent", false)
        navBarEnabled = Self.boolValue(store, "navBarEnabled", false)
        navBarHex = Self.stringValue(store, "navBarHex", "#071B18")
        navBarTintHex = Self.stringValue(store, "navBarTintHex", "#52F2A6")

        hideTab1 = Self.boolValue(store, "hideTab1", false)
        hideTab2 = Self.boolValue(store, "hideTab2", false)
        hideTab3 = Self.boolValue(store, "hideTab3", false)
        hideTab4 = Self.boolValue(store, "hideTab4", false)
        hideTab5 = Self.boolValue(store, "hideTab5", false)
        hideTabBar = Self.boolValue(store, "hideTabBar", false)

        hideLabelsEnabled = Self.boolValue(store, "hideLabelsEnabled", false)
        hideTokens = Self.stringValue(store, "hideTokens", "Sponsored, Promoted")

        playbackEnabled = Self.boolValue(store, "playbackEnabled", false)
        playbackSpeed = Self.doubleValue(store, "playbackSpeed", 1.0)
        loopVideo = Self.boolValue(store, "loopVideo", false)
        muted = Self.boolValue(store, "muted", false)

        regionEnabled = Self.boolValue(store, "regionEnabled", false)
        region = Self.stringValue(store, "region", "US")

        buttonScale = Self.doubleValue(store, "buttonScale", 1.0)
    }

    // MARK: - Helpers

    private static func boolValue(_ store: UserDefaults, _ key: String, _ fallback: Bool) -> Bool {
        guard let raw = store.object(forKey: key) else { return fallback }
        if let b = raw as? Bool { return b }
        if let n = raw as? NSNumber { return n.boolValue }
        return fallback
    }

    private static func doubleValue(_ store: UserDefaults, _ key: String, _ fallback: Double) -> Double {
        guard let raw = store.object(forKey: key) else { return fallback }
        if let d = raw as? Double { return d }
        if let n = raw as? NSNumber { return n.doubleValue }
        if let s = raw as? String, let d = Double(s) { return d }
        return fallback
    }

    private static func intValue(_ store: UserDefaults, _ key: String, _ fallback: Int) -> Int {
        guard let raw = store.object(forKey: key) else { return fallback }
        if let i = raw as? Int { return i }
        if let n = raw as? NSNumber { return n.intValue }
        return fallback
    }

    private static func stringValue(_ store: UserDefaults, _ key: String, _ fallback: String) -> String {
        guard let raw = store.string(forKey: key) else { return fallback }
        return raw
    }

    private func save(_ key: String, _ value: Any) {
        defaults.set(value, forKey: key)
        defaults.synchronize()
    }

    // MARK: - Derived state

    var activeFeatureCount: Int {
        var count = 0
        let switches: [Bool] = [
            fontEnabled, accentEnabled, brandRemap, tabBarEnabled, navBarEnabled,
            hideTab1, hideTab2, hideTab3, hideTab4, hideTab5, hideTabBar,
            hideLabelsEnabled, playbackEnabled, loopVideo, muted, regionEnabled,
            lockSettings, keepAwake, hapticsOff
        ]
        for value in switches where value { count += 1 }
        return count
    }

    var exportedDictionary: [String: Any] {
        [
            "enabled": enabled,
            "showButton": showButton,
            "lockSettings": lockSettings,
            "keepAwake": keepAwake,
            "hapticsOff": hapticsOff,
            "fontEnabled": fontEnabled,
            "fontFamily": fontFamily,
            "fontBold": fontBold,
            "fontScale": fontScale,
            "accentEnabled": accentEnabled,
            "accentHex": accentHex,
            "brandRemap": brandRemap,
            "style": style,
            "tabBarEnabled": tabBarEnabled,
            "tabBarHex": tabBarHex,
            "tabBarTintHex": tabBarTintHex,
            "tabBarTranslucent": tabBarTranslucent,
            "navBarEnabled": navBarEnabled,
            "navBarHex": navBarHex,
            "navBarTintHex": navBarTintHex,
            "hideTab1": hideTab1,
            "hideTab2": hideTab2,
            "hideTab3": hideTab3,
            "hideTab4": hideTab4,
            "hideTab5": hideTab5,
            "hideTabBar": hideTabBar,
            "hideLabelsEnabled": hideLabelsEnabled,
            "hideTokens": hideTokens,
            "playbackEnabled": playbackEnabled,
            "playbackSpeed": playbackSpeed,
            "loopVideo": loopVideo,
            "muted": muted,
            "regionEnabled": regionEnabled,
            "region": region,
            "buttonScale": buttonScale,
        ]
    }

    func exportProfileURL() -> URL? {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("com.emerald.emeraldtok.plist")
        do {
            let data = try PropertyListSerialization.data(fromPropertyList: exportedDictionary, format: .xml, options: 0)
            try data.write(to: url, options: .atomic)
            return url
        } catch {
            return nil
        }
    }

    func resetAll() {
        defaults.removePersistentDomain(forName: Self.domain)
        defaults.synchronize()

        enabled = true
        showButton = true
        lockSettings = false
        keepAwake = false
        hapticsOff = false

        fontEnabled = false
        fontFamily = "System (SF)"
        fontBold = false
        fontScale = 1.0

        accentEnabled = false
        accentHex = "#52F2A6"
        brandRemap = false
        style = 0
        tabBarEnabled = false
        tabBarHex = "#081F1B"
        tabBarTintHex = "#52F2A6"
        tabBarTranslucent = false
        navBarEnabled = false
        navBarHex = "#071B18"
        navBarTintHex = "#52F2A6"

        hideTab1 = false
        hideTab2 = false
        hideTab3 = false
        hideTab4 = false
        hideTab5 = false
        hideTabBar = false

        hideLabelsEnabled = false
        hideTokens = "Sponsored, Promoted"

        playbackEnabled = false
        playbackSpeed = 1.0
        loopVideo = false
        muted = false

        regionEnabled = false
        region = "US"

        buttonScale = 1.0
    }
}

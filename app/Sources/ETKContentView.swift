//
//  ETKContentView.swift
//  EmeraldTok — IPA control centre for the EmeraldTok TikTok tweak.
//

import SwiftUI
import UIKit

enum ETKColorTarget: String, Identifiable {
    case accent
    case tabBarBackground
    case tabBarTint
    case navBarBackground
    case navBarTint

    var id: String { rawValue }

    var title: String {
        switch self {
        case .accent: return "Accent colour"
        case .tabBarBackground: return "Tab bar background"
        case .tabBarTint: return "Tab bar tint"
        case .navBarBackground: return "Navigation bar background"
        case .navBarTint: return "Navigation bar tint"
        }
    }

    func read(_ prefs: ETKPrefsModel) -> String {
        switch self {
        case .accent: return prefs.accentHex
        case .tabBarBackground: return prefs.tabBarHex
        case .tabBarTint: return prefs.tabBarTintHex
        case .navBarBackground: return prefs.navBarHex
        case .navBarTint: return prefs.navBarTintHex
        }
    }

    func write(_ hex: String, into prefs: ETKPrefsModel) {
        switch self {
        case .accent: prefs.accentHex = hex
        case .tabBarBackground: prefs.tabBarHex = hex
        case .tabBarTint: prefs.tabBarTintHex = hex
        case .navBarBackground: prefs.navBarHex = hex
        case .navBarTint: prefs.navBarTintHex = hex
        }
    }
}

enum ETKModal: Identifiable {
    case fontPicker
    case regionPicker
    case color(ETKColorTarget)
    case shareDylib
    case exportProfile

    var id: String {
        switch self {
        case .fontPicker: return "font"
        case .regionPicker: return "region"
        case .color(let target): return "color-\(target.rawValue)"
        case .shareDylib: return "dylib"
        case .exportProfile: return "profile"
        }
    }
}

private struct ETKStatPill: View {
    let text: String
    let color: Color

    var body: some View {
        Text(text)
            .font(.system(size: 9, weight: .heavy, design: .monospaced))
            .tracking(0.6)
            .foregroundStyle(color)
            .padding(.horizontal, 9)
            .padding(.vertical, 5)
            .background(Capsule().fill(color.opacity(0.14)))
            .overlay(Capsule().strokeBorder(color.opacity(0.45), lineWidth: 1))
            .lineLimit(1)
    }
}

struct ETKModalView: View {
    @EnvironmentObject private var prefs: ETKPrefsModel
    @Environment(\.dismiss) private var dismiss
    let modal: ETKModal

    var body: some View {
        switch modal {
        case .fontPicker:
            ETKFontPickerSheet(selected: prefs.fontFamily,
                               bold: prefs.fontBold,
                               scale: prefs.fontScale,
                               fontEnabled: prefs.fontEnabled) { name in
                prefs.fontFamily = name
                dismiss()
            }
        case .regionPicker:
            ETKRegionPickerSheet(selected: prefs.region) { code in
                prefs.region = code
                dismiss()
            }
        case .color(let target):
            ETKColorPickerSheet(title: target.title, initialHex: target.read(prefs)) { hex in
                target.write(hex, into: prefs)
                dismiss()
            }
        case .shareDylib:
            if let url = Bundle.main.url(forResource: "EmeraldTokTweak", withExtension: "dylib") {
                ETKShareSheet(items: [url])
            } else {
                ETKNoticeSheet(title: "Payload missing",
                               message: "This build does not contain EmeraldTokTweak.dylib. Build the IPA through GitHub Actions so the compiled tweak is bundled with the editor.")
            }
        case .exportProfile:
            if let url = prefs.exportProfileURL() {
                ETKShareSheet(items: [url])
            } else {
                ETKNoticeSheet(title: "Export failed",
                               message: "Could not write com.emerald.emeraldtok.plist to the temporary directory.")
            }
        }
    }
}

struct ETKContentView: View {
    @EnvironmentObject private var prefs: ETKPrefsModel
    @State private var modal: ETKModal?
    @State private var showResetAlert = false

    private var accent: Color {
        prefs.accentEnabled ? ETKColor(hex: prefs.accentHex) : ETKPalette.accent
    }

    var body: some View {
        ZStack {
            ETKBackdrop()

            ScrollView(.vertical) {
                VStack(alignment: .leading, spacing: 16) {
                    header
                    previewCard
                    generalCard
                    fontsCard
                    coloursCard
                    tabBarCard
                    navBarCard
                    tabsCard
                    Group {
                        filtersCard
                        playbackCard
                        regionCard
                        floatingButtonCard
                        payloadCard
                        footer
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 32)
                .frame(maxWidth: 720, alignment: .leading)
                .frame(maxWidth: .infinity, alignment: .center)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .preferredColorScheme(.dark)
        .sheet(item: $modal) { item in
            ETKModalView(modal: item).environmentObject(prefs)
        }
        .alert("Reset all EmeraldTok settings?", isPresented: $showResetAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Reset", role: .destructive) { prefs.resetAll() }
        } message: {
            Text("Every preference in com.emerald.emeraldtok returns to its default value.")
        }
    }

    // MARK: - Header

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .center, spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(ETKPalette.accentGradient)
                    Image(systemName: "diamond.fill")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(ETKPalette.background)
                }
                .frame(width: 54, height: 54)
                .shadow(color: accent.opacity(0.45), radius: 12)

                VStack(alignment: .leading, spacing: 2) {
                    Text("EmeraldTok")
                        .font(.system(size: 32, weight: .heavy, design: .rounded))
                        .foregroundStyle(ETKPalette.accentGradient)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    Text("TIKTOK TWEAK CONTROL CENTER · IPA")
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .tracking(1.1)
                        .foregroundStyle(ETKPalette.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                Spacer(minLength: 0)
            }

            HStack(spacing: 8) {
                ETKStatPill(text: "\(prefs.activeFeatureCount) FEATURES ARMED", color: accent)
                ETKStatPill(text: prefs.enabled ? "TWEAK ON" : "TWEAK OFF",
                            color: prefs.enabled ? ETKPalette.accent : ETKPalette.warning)
                Spacer(minLength: 0)
            }

            Rectangle()
                .fill(LinearGradient(colors: [.clear, accent.opacity(0.75), ETKPalette.accentSoft.opacity(0.45), .clear],
                                     startPoint: .leading, endPoint: .trailing))
                .frame(height: 1)
        }
        .padding(.top, 4)
    }

    // MARK: - Live preview

    private var previewCard: some View {
        let choice = ETKData.font(named: prefs.fontFamily)
        let scale = prefs.fontEnabled ? prefs.fontScale : 1.0
        let brand = prefs.accentEnabled ? accent : ETKColor(hex: "#FE2C55")
        return ETKCard("Live preview", systemImage: "eye.fill") {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 10) {
                    Circle()
                        .fill(LinearGradient(colors: [brand, accent], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 38, height: 38)
                        .overlay(
                            Text("E")
                                .font(.system(size: 17, weight: .heavy, design: .rounded))
                                .foregroundStyle(Color.black.opacity(0.75))
                        )
                    VStack(alignment: .leading, spacing: 2) {
                        Text("@emeraldtok")
                            .font(choice.font(size: 15, bold: true, scale: scale))
                            .foregroundStyle(ETKPalette.text)
                        Text("Sample caption — fonts, accent and bars preview here")
                            .font(choice.font(size: 12, bold: prefs.fontBold, scale: scale))
                            .foregroundStyle(ETKPalette.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 0)
                }
                HStack(spacing: 18) {
                    Image(systemName: "heart.fill").foregroundStyle(brand)
                    Image(systemName: "bubble.right.fill").foregroundStyle(accent)
                    Image(systemName: "arrowshape.turn.up.right.fill").foregroundStyle(ETKPalette.secondary)
                    Spacer(minLength: 0)
                    Text(prefs.fontFamily.uppercased())
                        .font(.system(size: 9, weight: .semibold, design: .monospaced))
                        .foregroundStyle(ETKPalette.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                .font(.system(size: 13))
            }
        }
    }

    // MARK: - Cards

    private var generalCard: some View {
        ETKCard("General", systemImage: "switch.2") {
            ETKToggleRow("Enable EmeraldTok", detail: "Master switch for every hook in the tweak dylib.", isOn: $prefs.enabled, tint: accent)
            ETKDivider()
            ETKToggleRow("Floating button", detail: "Gear button inside TikTok — drag it anywhere.", isOn: $prefs.showButton, tint: accent)
            ETKDivider()
            ETKToggleRow("Lock settings", detail: "Face ID / passcode prompt before the editor opens.", isOn: $prefs.lockSettings, tint: accent)
            ETKDivider()
            ETKToggleRow("Keep screen awake", detail: "Forces idleTimerDisabled while EmeraldTok is on.", isOn: $prefs.keepAwake, tint: accent)
            ETKDivider()
            ETKToggleRow("Disable haptics", detail: "Silences impact, notification and selection feedback.", isOn: $prefs.hapticsOff, tint: accent)
        }
    }

    private var fontsCard: some View {
        let choice = ETKData.font(named: prefs.fontFamily)
        let scale = prefs.fontEnabled ? prefs.fontScale : 1.0
        return ETKCard("Fonts", systemImage: "textformat") {
            ETKToggleRow("Override fonts", detail: "Applies to UIFont system, bold, italic, monospaced and fontWithSize:.", isOn: $prefs.fontEnabled, tint: accent)
            ETKDivider()
            ETKDisclosureRow("Font family", value: prefs.fontFamily) { modal = .fontPicker }
            ETKDivider()
            ETKToggleRow("Bold text", detail: "Swaps to the family's bold face where one exists.", isOn: $prefs.fontBold, tint: accent)
            ETKDivider()
            ETKSliderRow("Text size scale", value: $prefs.fontScale, range: 0.80...1.30) { String(format: "%.2f×", $0) }
            Text("The quick brown fox jumps over 13 lazy dogs.")
                .font(choice.font(size: 17, bold: prefs.fontBold, scale: scale))
                .foregroundStyle(ETKPalette.secondary)
                .lineLimit(2)
                .minimumScaleFactor(0.6)
                .padding(.top, 2)
        }
    }

    private var coloursCard: some View {
        ETKCard("Colours & theme", systemImage: "paintpalette.fill") {
            ETKToggleRow("Accent / tint colour", detail: "Window tint, switches, sliders and the in-app editor.", isOn: $prefs.accentEnabled, tint: accent)
            ETKDivider()
            ETKDisclosureRow("Accent colour", value: prefs.accentHex.uppercased(), swatchHex: prefs.accentHex) {
                modal = .color(.accent)
            }
            ETKDivider()
            ETKToggleRow("Replace TikTok pink & cyan", detail: "#FE2C55 and #25F4EE UIColor initialisers become the accent.", isOn: $prefs.brandRemap, tint: accent)
            ETKDivider()
            ETKSegmentedRow("Interface style", selection: $prefs.style, options: ["System", "Dark", "Light"])
        }
    }

    private var tabBarMock: some View {
        let bg = prefs.tabBarEnabled ? ETKColor(hex: prefs.tabBarHex) : ETKPalette.surface
        let tintColor = prefs.tabBarEnabled ? ETKColor(hex: prefs.tabBarTintHex) : ETKPalette.accent
        let items: [(String, String)] = [
            ("house.fill", "Home"),
            ("magnifyingglass", "Explore"),
            ("plus.circle.fill", "Create"),
            ("person.fill", "Profile"),
        ]
        return HStack(spacing: 0) {
            ForEach(items.indices, id: \.self) { index in
                let item = items[index]
                VStack(spacing: 3) {
                    Image(systemName: item.0).font(.system(size: 13, weight: .semibold))
                    Text(item.1).font(.system(size: 8, weight: .semibold))
                }
                .foregroundStyle(index == 0 ? tintColor : ETKPalette.secondary)
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.vertical, 9)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(bg.opacity(prefs.tabBarTranslucent ? 0.72 : 1.0))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(ETKPalette.border, lineWidth: 1)
        )
    }

    private var tabBarCard: some View {
        ETKCard("Tab bar", systemImage: "rectangle.bottomthird.inset.filled") {
            ETKToggleRow("Custom tab bar", detail: "Background, tint and translucency for UITabBar.", isOn: $prefs.tabBarEnabled, tint: accent)
            ETKDivider()
            ETKDisclosureRow("Background", value: prefs.tabBarHex.uppercased(), swatchHex: prefs.tabBarHex) {
                modal = .color(.tabBarBackground)
            }
            ETKDisclosureRow("Tint", value: prefs.tabBarTintHex.uppercased(), swatchHex: prefs.tabBarTintHex) {
                modal = .color(.tabBarTint)
            }
            ETKToggleRow("Translucent", isOn: $prefs.tabBarTranslucent, tint: accent)
            ETKDivider()
            tabBarMock
        }
    }

    private var navBarCard: some View {
        let bg = prefs.navBarEnabled ? ETKColor(hex: prefs.navBarHex) : ETKPalette.surface
        let tintColor = prefs.navBarEnabled ? ETKColor(hex: prefs.navBarTintHex) : ETKPalette.accent
        return ETKCard("Navigation bar", systemImage: "rectangle.topthird.inset.filled") {
            ETKToggleRow("Custom navigation bar", detail: "Background and tint for UINavigationBar.", isOn: $prefs.navBarEnabled, tint: accent)
            ETKDivider()
            ETKDisclosureRow("Background", value: prefs.navBarHex.uppercased(), swatchHex: prefs.navBarHex) {
                modal = .color(.navBarBackground)
            }
            ETKDisclosureRow("Tint", value: prefs.navBarTintHex.uppercased(), swatchHex: prefs.navBarTintHex) {
                modal = .color(.navBarTint)
            }
            ETKDivider()
            HStack(spacing: 8) {
                Image(systemName: "chevron.left").font(.system(size: 12, weight: .bold)).foregroundStyle(tintColor)
                Text("For You").font(.system(size: 13, weight: .semibold)).foregroundStyle(tintColor)
                Spacer(minLength: 0)
                Image(systemName: "magnifyingglass").font(.system(size: 12, weight: .semibold)).foregroundStyle(tintColor)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(bg)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .strokeBorder(ETKPalette.border, lineWidth: 1)
            )
        }
    }

    private var tabsCard: some View {
        ETKCard("Tabs", systemImage: "square.grid.2x2.fill") {
            ETKToggleRow("Hide tab 1", detail: "Position 1 in the tab bar controller's view controller list.", isOn: $prefs.hideTab1, tint: accent)
            ETKToggleRow("Hide tab 2", isOn: $prefs.hideTab2, tint: accent)
            ETKToggleRow("Hide tab 3", isOn: $prefs.hideTab3, tint: accent)
            ETKToggleRow("Hide tab 4", isOn: $prefs.hideTab4, tint: accent)
            ETKToggleRow("Hide tab 5", isOn: $prefs.hideTab5, tint: accent)
            ETKDivider()
            ETKToggleRow("Hide the whole tab bar", isOn: $prefs.hideTabBar, tint: accent)
        }
    }

    private var filtersCard: some View {
        ETKCard("Filters", systemImage: "line.3.horizontal.decrease.circle.fill") {
            ETKToggleRow("Hide labels / buttons by text", detail: "Matching UILabel and UIButton titles are hidden as soon as they are set.", isOn: $prefs.hideLabelsEnabled, tint: accent)
            ETKDivider()
            ETKTextFieldRow("Text tokens", text: $prefs.hideTokens, placeholder: "Sponsored, Promoted, Shop, LIVE")
            Text("Comma-separated, case-insensitive. The defaults catch Sponsored and Promoted cards.")
                .font(.system(size: 11))
                .foregroundStyle(ETKPalette.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var playbackCard: some View {
        ETKCard("Playback", systemImage: "play.circle.fill") {
            ETKToggleRow("Playback speed override", detail: "Multiplies AVPlayer setRate: while playing.", isOn: $prefs.playbackEnabled, tint: accent)
            ETKDivider()
            ETKSliderRow("Speed", value: $prefs.playbackSpeed, range: 0.50...2.50) { String(format: "%.2f×", $0) }
            ETKDivider()
            ETKToggleRow("Loop videos", detail: "Seeks to zero on AVPlayerItemDidPlayToEndTime and resumes.", isOn: $prefs.loopVideo, tint: accent)
            ETKDivider()
            ETKToggleRow("Mute audio", detail: "Forces setMuted: YES and setVolume: 0 on AVPlayer.", isOn: $prefs.muted, tint: accent)
        }
    }

    private var regionCard: some View {
        ETKCard("Region", systemImage: "globe.europe.africa.fill") {
            ETKToggleRow("Spoof content region", detail: "Hooks NSLocale currentLocale, autoupdatingCurrentLocale and countryCode.", isOn: $prefs.regionEnabled, tint: accent)
            ETKDivider()
            ETKDisclosureRow("Region", value: ETKData.regionName(for: prefs.region)) {
                modal = .regionPicker
            }
        }
    }

    private var floatingButtonCard: some View {
        ETKCard("Floating button", systemImage: "gearshape.fill") {
            ETKSliderRow("Button size", value: $prefs.buttonScale, range: 0.80...1.40) { String(format: "%.2f×", $0) }
            Text("Scales the draggable Emerald gear that opens the tweak editor inside TikTok; it does not resize TikTok's own UI.")
                .font(.system(size: 11))
                .foregroundStyle(ETKPalette.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var payloadCard: some View {
        ETKCard("Payload & profile", systemImage: "shippingbox.fill") {
            Text("This IPA is the EmeraldTok control centre. The compiled tweak ships inside as EmeraldTokTweak.dylib for sharing into a jailbroken TikTok or a dylib injector; the profile exports every option as com.emerald.emeraldtok.plist.")
                .font(.system(size: 12))
                .foregroundStyle(ETKPalette.secondary)
                .fixedSize(horizontal: false, vertical: true)
            ETKDivider()
            ETKActionRow("Share EmeraldTokTweak.dylib", systemImage: "square.and.arrow.up.fill", tint: accent) {
                modal = .shareDylib
            }
            ETKDivider()
            ETKActionRow("Export settings profile (.plist)", systemImage: "doc.badge.arrow.up.fill", tint: accent) {
                modal = .exportProfile
            }
            ETKDivider()
            ETKActionRow("Reset all EmeraldTok settings", systemImage: "arrow.counterclockwise.circle.fill", tint: ETKPalette.danger) {
                showResetAlert = true
            }
        }
    }

    private var footer: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("EMERALDTOK 1.0.0 · IPA CONTROL CENTRE")
                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                .foregroundStyle(ETKPalette.smoke)
            Text("A sideloaded app cannot hook another app by itself. The hooks live in the bundled dylib and run inside TikTok once injected by a jailbreak loader (.deb) or a supported dylib injector. Until then this IPA writes and exports the same com.emerald.emeraldtok preferences the tweak reads.")
                .font(.system(size: 10))
                .foregroundStyle(ETKPalette.smoke)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, 2)
    }
}

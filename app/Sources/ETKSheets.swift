//
//  ETKSheets.swift
//  EmeraldTok — font, region and colour pickers.
//

import SwiftUI

struct ETKFontPickerSheet: View {
    let selected: String
    let bold: Bool
    let scale: Double
    let fontEnabled: Bool
    let onPick: (String) -> Void

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 10) {
                    ForEach(ETKData.fonts) { choice in
                        Button {
                            onPick(choice.title)
                        } label: {
                            VStack(alignment: .leading, spacing: 6) {
                                HStack(spacing: 8) {
                                    Text(choice.title)
                                        .font(.system(size: 15, weight: .bold))
                                        .foregroundStyle(ETKPalette.text)
                                    Spacer(minLength: 8)
                                    Image(systemName: choice.title == selected ? "checkmark.circle.fill" : "circle")
                                        .foregroundStyle(choice.title == selected ? ETKPalette.accent : ETKPalette.smoke)
                                }
                                Text("The quick brown fox · 0123456789")
                                    .font(choice.font(size: 18, bold: bold, scale: fontEnabled ? scale : 1.0))
                                    .foregroundStyle(ETKPalette.secondary)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.55)
                            }
                            .padding(14)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .fill(ETKPalette.card)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .strokeBorder(choice.title == selected ? ETKPalette.accent.opacity(0.75) : ETKPalette.border, lineWidth: 1)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(16)
            }
            .background(ETKPalette.background.ignoresSafeArea())
            .navigationTitle("Font family")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }.tint(ETKPalette.accent)
                }
            }
        }
    }
}

struct ETKRegionPickerSheet: View {
    let selected: String
    let onPick: (String) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var query = ""

    private var filtered: [ETKRegion] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return ETKData.regions }
        return ETKData.regions.filter {
            $0.name.localizedCaseInsensitiveContains(trimmed) || $0.code.localizedCaseInsensitiveContains(trimmed)
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 8) {
                    ForEach(filtered) { region in
                        Button {
                            onPick(region.code)
                        } label: {
                            HStack(spacing: 10) {
                                Text(region.name)
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundStyle(ETKPalette.text)
                                Spacer(minLength: 8)
                                Text(region.code)
                                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                                    .foregroundStyle(ETKPalette.secondary)
                                Image(systemName: region.code == selected ? "checkmark.circle.fill" : "circle")
                                    .foregroundStyle(region.code == selected ? ETKPalette.accent : ETKPalette.smoke)
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(ETKPalette.card)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .strokeBorder(region.code == selected ? ETKPalette.accent.opacity(0.7) : ETKPalette.border, lineWidth: 1)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(16)
            }
            .background(ETKPalette.background.ignoresSafeArea())
            .navigationTitle("Content region")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search regions")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }.tint(ETKPalette.accent)
                }
            }
        }
    }
}

struct ETKColorPickerSheet: View {
    let title: String
    let initialHex: String
    let onPick: (String) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var hex: String

    init(title: String, initialHex: String, onPick: @escaping (String) -> Void) {
        self.title = title
        self.initialHex = initialHex
        self.onPick = onPick
        _hex = State(initialValue: initialHex)
    }

    private var normalized: String? { ETKNormalizeHex(hex) }
    private var previewColor: Color { ETKColor(hex: normalized ?? initialHex) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(previewColor)
                        .frame(height: 110)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .strokeBorder(Color.white.opacity(0.18), lineWidth: 1)
                        )
                        .overlay(alignment: .bottomLeading) {
                            Text(normalized ?? "Invalid hex")
                                .font(.system(size: 13, weight: .bold, design: .monospaced))
                                .foregroundStyle(normalized == nil ? Color.white : Color.black.opacity(0.72))
                                .padding(12)
                        }

                    HStack(spacing: 10) {
                        TextField("#52F2A6", text: $hex)
                            .textInputAutocapitalization(.characters)
                            .autocorrectionDisabled()
                            .font(.system(size: 15, weight: .semibold, design: .monospaced))
                            .foregroundStyle(normalized == nil ? ETKPalette.danger : ETKPalette.text)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 11)
                            .background(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .fill(ETKPalette.surface)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .strokeBorder((normalized == nil ? ETKPalette.danger : ETKPalette.border).opacity(0.8), lineWidth: 1)
                            )
                            .tint(ETKPalette.accent)
                            .onSubmit { applyHex() }

                        Button("Apply") { applyHex() }
                            .font(.system(size: 13, weight: .bold))
                            .padding(.horizontal, 14)
                            .padding(.vertical, 11)
                            .background(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .fill(normalized == nil ? ETKPalette.smoke : ETKPalette.accent)
                            )
                            .foregroundStyle(Color.black.opacity(0.85))
                            .disabled(normalized == nil)
                    }

                    Text("PRESETS")
                        .font(.system(size: 11, weight: .heavy, design: .monospaced))
                        .tracking(1.2)
                        .foregroundStyle(ETKPalette.accent)

                    LazyVGrid(columns: [
                        GridItem(.flexible(), spacing: 10),
                        GridItem(.flexible(), spacing: 10),
                        GridItem(.flexible(), spacing: 10),
                    ], spacing: 10) {
                        ForEach(ETKData.colors) { preset in
                            Button {
                                hex = preset.hex
                                onPick(preset.hex)
                            } label: {
                                VStack(spacing: 6) {
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .fill(ETKColor(hex: preset.hex))
                                        .frame(height: 44)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                                .strokeBorder(Color.white.opacity(0.2), lineWidth: 1)
                                        )
                                    Text(preset.name)
                                        .font(.system(size: 11, weight: .semibold))
                                        .foregroundStyle(ETKPalette.text)
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.7)
                                    Text(preset.hex)
                                        .font(.system(size: 9, weight: .medium, design: .monospaced))
                                        .foregroundStyle(ETKPalette.secondary)
                                }
                                .padding(8)
                                .frame(maxWidth: .infinity)
                                .background(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .fill(ETKPalette.card)
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .strokeBorder(normalized == preset.hex ? ETKPalette.accent : ETKPalette.border, lineWidth: normalized == preset.hex ? 1.6 : 1)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(16)
            }
            .background(ETKPalette.background.ignoresSafeArea())
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }.tint(ETKPalette.accent)
                }
            }
        }
    }

    private func applyHex() {
        guard let normalized else { return }
        hex = normalized
        onPick(normalized)
    }
}

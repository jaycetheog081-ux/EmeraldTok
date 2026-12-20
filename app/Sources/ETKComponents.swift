//
//  ETKComponents.swift
//  EmeraldTok — reusable cards, rows, backdrop and share sheet.
//

import SwiftUI
import UIKit

struct ETKCard<Content: View>: View {
    let title: String
    let systemImage: String
    let content: Content

    init(_ title: String, systemImage: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.systemImage = systemImage
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: systemImage)
                    .font(.system(size: 12, weight: .heavy))
                    .foregroundStyle(ETKPalette.accent)
                Text(title.uppercased())
                    .font(.system(size: 11, weight: .heavy, design: .monospaced))
                    .tracking(1.3)
                    .foregroundStyle(ETKPalette.accent)
                Spacer(minLength: 0)
            }
            content
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(ETKPalette.card)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(ETKPalette.border, lineWidth: 1)
        )
    }
}

struct ETKDivider: View {
    var body: some View {
        Rectangle()
            .fill(ETKPalette.border.opacity(0.45))
            .frame(height: 1)
    }
}

struct ETKToggleRow: View {
    let title: String
    let detail: String?
    @Binding var isOn: Bool
    let tint: Color

    init(_ title: String, detail: String? = nil, isOn: Binding<Bool>, tint: Color = ETKPalette.accent) {
        self.title = title
        self.detail = detail
        self._isOn = isOn
        self.tint = tint
    }

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(ETKPalette.text)
                if let detail, !detail.isEmpty {
                    Text(detail)
                        .font(.system(size: 11))
                        .foregroundStyle(ETKPalette.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer(minLength: 8)
            Toggle("", isOn: $isOn)
                .labelsHidden()
                .tint(tint)
        }
    }
}

struct ETKSliderRow: View {
    let title: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let step: Double
    let format: (Double) -> String

    init(_ title: String, value: Binding<Double>, range: ClosedRange<Double>, step: Double = 0.05, format: @escaping (Double) -> String) {
        self.title = title
        self._value = value
        self.range = range
        self.step = step
        self.format = format
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(ETKPalette.text)
                Spacer(minLength: 8)
                Text(format(value))
                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                    .foregroundStyle(ETKPalette.accent)
            }
            Slider(value: $value, in: range, step: step)
                .tint(ETKPalette.accent)
        }
    }
}

struct ETKDisclosureRow: View {
    let title: String
    let value: String
    let swatchHex: String?
    let action: () -> Void

    init(_ title: String, value: String, swatchHex: String? = nil, action: @escaping () -> Void) {
        self.title = title
        self.value = value
        self.swatchHex = swatchHex
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                if let swatchHex {
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .fill(ETKColor(hex: swatchHex))
                        .frame(width: 22, height: 22)
                        .overlay(
                            RoundedRectangle(cornerRadius: 6, style: .continuous)
                                .strokeBorder(Color.white.opacity(0.22), lineWidth: 1)
                        )
                }
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(ETKPalette.text)
                Spacer(minLength: 8)
                Text(value)
                    .font(.system(size: 12, weight: .medium, design: .monospaced))
                    .foregroundStyle(ETKPalette.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Image(systemName: "chevron.right")
                    .font(.system(size: 10, weight: .heavy))
                    .foregroundStyle(ETKPalette.smoke)
            }
            .padding(.vertical, 4)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

struct ETKSegmentedRow: View {
    let title: String
    @Binding var selection: Int
    let options: [String]

    init(_ title: String, selection: Binding<Int>, options: [String]) {
        self.title = title
        self._selection = selection
        self.options = options
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(ETKPalette.text)
            Picker(title, selection: $selection) {
                ForEach(options.indices, id: \.self) { index in
                    Text(options[index]).tag(index)
                }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
        }
    }
}

struct ETKTextFieldRow: View {
    let title: String
    let placeholder: String
    @Binding var text: String

    init(_ title: String, text: Binding<String>, placeholder: String) {
        self.title = title
        self._text = text
        self.placeholder = placeholder
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(ETKPalette.text)
            TextField(placeholder, text: $text)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .font(.system(size: 13, design: .monospaced))
                .foregroundStyle(ETKPalette.text)
                .padding(.horizontal, 11)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(ETKPalette.surface)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .strokeBorder(ETKPalette.border, lineWidth: 1)
                )
                .tint(ETKPalette.accent)
        }
    }
}

struct ETKActionRow: View {
    let title: String
    let systemImage: String
    let tint: Color
    let action: () -> Void

    init(_ title: String, systemImage: String, tint: Color = ETKPalette.accent, action: @escaping () -> Void) {
        self.title = title
        self.systemImage = systemImage
        self.tint = tint
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: systemImage)
                    .font(.system(size: 13, weight: .bold))
                    .frame(width: 20)
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                Spacer(minLength: 0)
            }
            .foregroundStyle(tint)
            .padding(.vertical, 6)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

struct ETKBackdrop: View {
    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            ZStack {
                LinearGradient(colors: [ETKPalette.background, ETKPalette.backgroundDeep],
                               startPoint: .top,
                               endPoint: .bottom)
                    .frame(width: size.width, height: size.height)
                Circle()
                    .fill(RadialGradient(colors: [ETKPalette.accent.opacity(0.16), .clear],
                                         center: .center, startRadius: 4, endRadius: 200))
                    .frame(width: 420, height: 420)
                    .blur(radius: 30)
                    .position(x: size.width * 0.86, y: size.height * 0.06)
                Circle()
                    .fill(RadialGradient(colors: [ETKPalette.accent.opacity(0.08), .clear],
                                         center: .center, startRadius: 4, endRadius: 180))
                    .frame(width: 380, height: 380)
                    .blur(radius: 36)
                    .position(x: size.width * 0.10, y: size.height * 0.72)
            }
            .frame(width: size.width, height: size.height)
            .clipped()
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}

struct ETKShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

struct ETKNoticeSheet: View {
    let title: String
    let message: String
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 14) {
                Image(systemName: "shippingbox.fill")
                    .font(.system(size: 34, weight: .bold))
                    .foregroundStyle(ETKPalette.accentGradient)
                Text(message)
                    .font(.system(size: 14))
                    .foregroundStyle(ETKPalette.text)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer()
            }
            .padding(22)
            .frame(maxWidth: .infinity, alignment: .leading)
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
}

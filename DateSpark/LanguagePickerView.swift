import SwiftUI

/// Full-screen sheet for choosing the app language, in the app's dark-and-gold style.
@MainActor
struct LanguagePickerView: View {
    @Binding var selection: String
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale
    @State private var query = ""
    @FocusState private var searchFocused: Bool

    private struct Option: Identifiable {
        let id: String          // "" = System Default
        let native: String      // the language in itself
        let localized: String   // the language in the current app language
    }

    private var options: [Option] {
        AppLanguage.identifiers
            .map { Option(id: $0, native: AppLanguage.nativeName(for: $0),
                          localized: AppLanguage.name(for: $0, in: locale)) }
            .sorted { $0.localized.compare($1.localized, locale: locale) == .orderedAscending }
    }

    private var filtered: [Option] {
        let q = query.trimmingCharacters(in: .whitespaces)
        guard !q.isEmpty else { return options }
        return options.filter {
            $0.native.localizedStandardContains(q) || $0.localized.localizedStandardContains(q)
                || $0.id.localizedStandardContains(q)
        }
    }

    private var systemLanguageName: String {
        let id = Bundle.main.preferredLocalizations.first ?? "en"
        return AppLanguage.nativeName(for: id)
    }

    var body: some View {
        ZStack(alignment: .top) {
            Color.dsBackground.ignoresSafeArea()
            GlowOrb(color: Color.dsGold.opacity(0.10), size: 320, blur: 110)
                .frame(maxWidth: .infinity, alignment: .topTrailing)
                .offset(y: -140)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                header
                searchField
                    .padding(.horizontal, 20)
                    .padding(.bottom, 14)
                HairlineDivider()

                ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 10) {
                        if query.isEmpty {
                            row(id: "", native: Text("System Default"), detail: Text(verbatim: systemLanguageName),
                                symbol: "iphone")
                                .padding(.bottom, 8)
                        }
                        ForEach(filtered) { option in
                            row(id: option.id, native: Text(verbatim: option.native),
                                detail: option.native == option.localized ? nil : Text(verbatim: option.localized),
                                symbol: nil, monogram: monogram(for: option.id))
                                .id(option.id)
                        }
                        if filtered.isEmpty {
                            Text("No languages found")
                                .font(.dsLabel(14))
                                .foregroundColor(Color.dsSecondary)
                                .padding(.top, 40)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 18)
                }
                .scrollDismissesKeyboard(.immediately)
                // Open with the chosen language in view.
                .onAppear {
                    if !selection.isEmpty { proxy.scrollTo(selection, anchor: .center) }
                }
                }
            }
        }
        .presentationDragIndicator(.visible)
        .presentationBackground(Color.dsBackground)
    }

    // MARK: Header and search

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Language")
                    .textCase(.uppercase)
                    .font(.dsLabel(9))
                    .tracking(dsTrack(4))
                    .foregroundStyle(LinearGradient.dsGoldGradient)
                Text("App Language")
                    .font(.dsDisplay(30, weight: .light))
                    .foregroundColor(Color.dsPrimary)
            }
            Spacer()
            Button {
                HapticManager.shared.buttonTap()
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(Color.dsSecondary)
                    .frame(width: 36, height: 36)
                    .background(Color.dsSurfaceHigh, in: Circle())
                    .overlay(Circle().stroke(Color.dsBorder, lineWidth: 0.5))
            }
            .accessibilityLabel(Text("Close"))
        }
        .padding(.horizontal, 24)
        .padding(.top, 32)
        .padding(.bottom, 20)
    }

    private var searchField: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 14, weight: .light))
                .foregroundColor(Color.dsSecondary)
            TextField(text: $query) {
                Text("Search languages").foregroundColor(Color.dsTertiary)
            }
            .font(.dsLabel(15, weight: .regular))
            .foregroundColor(Color.dsPrimary)
            .tint(Color.dsGold)
            .autocorrectionDisabled()
            .textInputAutocapitalization(.never)
            .focused($searchFocused)
            if !query.isEmpty {
                Button { query = "" } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(Color.dsTertiary)
                }
                .accessibilityLabel(Text("Clear"))
            }
        }
        .padding(.horizontal, 14)
        .frame(height: 44)
        .background(Color.dsSurface, in: RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12)
            .stroke(searchFocused ? Color.dsGold.opacity(0.6) : Color.dsBorder, lineWidth: searchFocused ? 1 : 0.5))
    }

    // MARK: Rows

    /// Two letters that identify the language on the badge ("DE", "PT-BR" → "PT").
    private func monogram(for id: String) -> String {
        String(id.prefix(2)).uppercased()
    }

    private func row(id: String, native: Text, detail: Text?, symbol: String?, monogram: String? = nil) -> some View {
        let isSelected = selection == id
        return Button {
            HapticManager.shared.selection()
            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) { selection = id }
            Task {
                try? await Task.sleep(for: .milliseconds(250))
                dismiss()
            }
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(isSelected ? AnyShapeStyle(LinearGradient.dsGoldGradient) : AnyShapeStyle(Color.dsSurfaceHigh))
                    if let symbol {
                        Image(systemName: symbol)
                            .font(.system(size: 14, weight: .regular))
                    } else if let monogram {
                        Text(verbatim: monogram)
                            .font(.dsLabel(11, weight: .semibold))
                            .tracking(dsTrack(0.5))
                    }
                }
                .foregroundColor(isSelected ? Color.dsBackground : Color.dsSecondary)
                .frame(width: 38, height: 38)
                .overlay(Circle().stroke(Color.dsBorder, lineWidth: isSelected ? 0 : 0.5))

                VStack(alignment: .leading, spacing: 3) {
                    native
                        .font(.dsDisplay(18, weight: .regular))
                        .foregroundColor(Color.dsPrimary)
                    if let detail {
                        detail
                            .font(.dsLabel(12))
                            .foregroundColor(Color.dsSecondary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                ZStack {
                    Circle()
                        .stroke(isSelected ? Color.clear : Color.dsBorder, lineWidth: 1)
                    if isSelected {
                        Circle().fill(LinearGradient.dsGoldGradient)
                        Image(systemName: "checkmark")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(Color.dsBackground)
                    }
                }
                .frame(width: 22, height: 22)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(isSelected ? Color.dsGold.opacity(0.08) : Color.dsSurface)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(isSelected ? AnyShapeStyle(LinearGradient.dsGoldGradient) : AnyShapeStyle(Color.dsBorder),
                            lineWidth: isSelected ? 1 : 0.5)
            )
            .contentShape(RoundedRectangle(cornerRadius: 14))
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

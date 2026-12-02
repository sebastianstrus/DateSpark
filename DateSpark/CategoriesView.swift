import SwiftUI

#if canImport(UIKit)
fileprivate func dismissKeyboard() {
    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
}
#endif

@MainActor
struct CategoriesView: View {
    @Environment(AppState.self) private var appState
    @State private var selectedCategory: QuestionCategory? = nil
    @State private var showPaywall = false

    var body: some View {
        ZStack {
            Color.dsBackground.ignoresSafeArea()
            GlowOrb(color: Color.dsGold.opacity(0.06), size: 360, blur: 100)
                .offset(x: 100, y: -100).ignoresSafeArea()

            if let category = selectedCategory {
                CategoryDetailView(category: category) { selectedCategory = nil }
                    .transition(.asymmetric(
                        insertion: .move(edge: .trailing).combined(with: .opacity),
                        removal:   .move(edge: .trailing).combined(with: .opacity)
                    ))
            } else {
                VStack(spacing: 0) {
                    // Header
                    VStack(alignment: .leading, spacing: 6) {
                        Text("CATEGORIES")
                            .font(.dsLabel(9))
                            .tracking(dsTrack(4))
                            .foregroundStyle(LinearGradient.dsGoldGradient)
                        Text("Ten themes")
                            .font(.dsDisplay(30, weight: .light))
                            .foregroundColor(Color.dsPrimary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 24)
                    .padding(.top, 60)
                    .padding(.bottom, 20)

                    HairlineDivider()

                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 0) {
                            let categories = CategoryHelper.availableCategories()
                            
                            
                            ForEach(Array(categories.enumerated()), id: \.element.id) { index, cat in
                                CategoryRowView(category: cat, index: index + 1) {
                                    HapticManager.shared.buttonTap()
                                    
                                    // Check if category requires premium and user doesn't have it
                                    if cat.requiresPremium && !appState.isPremium {
                                        showPaywall = true
                                    } else {
                                        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                            selectedCategory = cat
                                        }
                                    }
                                }
                                if index < categories.count - 1 {
                                    HairlineDivider(opacity: 0.5)
                                }
                            }
                        }
                        .padding(.bottom, 110)
                    }
                }
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.82), value: selectedCategory)
        .sheet(isPresented: $showPaywall) {
            PaywallView()
                .appLayoutDirection()
        }
    }
}

// MARK: - Category Row

@MainActor
struct CategoryRowView: View {
    let category: QuestionCategory
    let index:    Int
    let onTap:    () -> Void
    @Environment(AppState.self) private var appState

    private var countText: Int {
        if category == .custom { return appState.customQuestions.count }
        return DataProvider.shared.questions(for: category).count
    }
    
    private var isLocked: Bool {
        category.requiresPremium && !appState.isPremium
    }

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 0) {
                // Index
                Text(String(format: "%02d", index))
                    .font(.dsMono(11))
                    .foregroundColor(Color.dsTertiary)
                    .frame(width: 52)

                // Accent strip
                RoundedRectangle(cornerRadius: 1.5)
                    .fill(
                        LinearGradient(
                            colors: [category.accentColor, category.accentColor.opacity(0.4)],
                            startPoint: .top, endPoint: .bottom
                        )
                    )
                    .frame(width: 3, height: 44)

                Spacer().frame(width: 18)

                // Text
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 8) {
                        Text(category.localizedName)
                            .font(.dsDisplay(19, weight: .light))
                            .foregroundColor(Color.dsPrimary)
                        
                        if isLocked {
                            Image(systemName: "lock.fill")
                                .font(.system(size: 10, weight: .light))
                                .foregroundStyle(LinearGradient.dsGoldGradient)
                        }
                    }
                    Text(isLocked ? LocalizedStringKey("5 preview questions") : "\(countText) questions")
                        .font(.dsLabel(11, weight: .regular))
                        .foregroundColor(Color.dsTertiary)
                }

                Spacer()

                // Arrow or Crown
                if isLocked {
                    Image(systemName: "crown.fill")
                        .font(.system(size: 12, weight: .light))
                        .foregroundStyle(LinearGradient.dsGoldGradient)
                        .padding(.trailing, 24)
                } else {
                    Image(systemName: "arrow.forward")
                        .font(.system(size: 12, weight: .light))
                        .foregroundColor(Color.dsTertiary)
                        .padding(.trailing, 24)
                }
            }
            .padding(.vertical, 20)
        }
        .buttonStyle(RowPressButtonStyle())
    }
}

struct RowPressButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(configuration.isPressed ? Color.dsSurfaceHigh : Color.clear)
            .contentShape(Rectangle())
    }
}

// MARK: - Category Detail

@MainActor
struct CategoryDetailView: View {
    let category: QuestionCategory
    let onBack:   () -> Void
    @Environment(AppState.self) private var appState

    private var questions: [Question] {
        if category == .custom { return appState.customQuestions }
        return DataProvider.shared.questionsForDisplay(
            for: category,
            isPremium: appState.isPremium
        )
    }
    
    private var isLocked: Bool {
        category.requiresPremium && !appState.isPremium
    }

    var body: some View {
        VStack(spacing: 0) {
            // Header with accent glow
            ZStack(alignment: .bottom) {
                // Subtle glow
                GlowOrb(color: category.accentColor.opacity(0.15), size: 100, blur: 80)
                    .offset(x: 60, y: -40)
                    .ignoresSafeArea()

                VStack(alignment: .leading, spacing: 0) {
                    HStack {
                        Button(action: { 
                            HapticManager.shared.buttonTap()
                            onBack() 
                        }) {
                            HStack(spacing: 7) {
                                Image(systemName: "chevron.backward")
                                    .font(.system(size: 13, weight: .light))
                                Text("Back")
                                    .font(.dsLabel(14, weight: .regular))
                            }
                            .foregroundColor(Color.dsSecondary)
                        }
                        Spacer()
                        Circle()
                            .fill(category.accentColor)
                            .frame(width: 8, height: 8)
                            .padding(.trailing, 24)
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 60)
                    .padding(.bottom, 16)

                    VStack(alignment: .leading, spacing: 5) {
                        HStack(spacing: 8) {
                            Text(category.localizedName)
                                .font(.dsLabel(9))
                                .tracking(dsTrack(3.5))
                                .textCase(.uppercase)
                                .foregroundColor(category.accentColor)
                            
                            if isLocked {
                                HStack(spacing: 4) {
                                    Image(systemName: "lock.fill")
                                        .font(.system(size: 7))
                                    Text("PREVIEW")
                                        .font(.dsLabel(7))
                                        .tracking(dsTrack(2))
                                }
                                .foregroundStyle(LinearGradient.dsGoldGradient)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 3)
                                .background(Color.dsGold.opacity(0.1))
                                .clipShape(Capsule())
                            }
                        }
                        
                        Text(category.localizedDescription)
                            .font(.dsDisplay(26, weight: .light))
                            .foregroundColor(Color.dsPrimary)
                            .lineSpacing(5)
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 20)
                }
            }

            HairlineDivider()

            if category == .custom {
                CustomQuestionComposer()
                HairlineDivider()
            }

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    ForEach(Array(questions.enumerated()), id: \.element.id) { index, question in
                        QuestionListRow(question: question, index: index + 1)
                        HairlineDivider(opacity: 0.4)
                    }
                }
                .padding(.bottom, 110)
            }
        }
        .background(Color.dsBackground)
        .contentShape(Rectangle())
        .onTapGesture { dismissKeyboard() }
    }
}

// MARK: - Question List Row

@MainActor
struct QuestionListRow: View {
    let question: Question
    let index:    Int
    @Environment(AppState.self) private var appState

    var body: some View {
        let isFav = appState.isFavorite(question)
        HStack(alignment: .top, spacing: 0) {
            Text(String(format: "%02d", index))
                .font(.dsMono(10))
                .foregroundColor(Color.dsTertiary)
                .padding(.top, 3)
                .frame(width: 52)

            VStack(alignment: .leading, spacing: 8) {
                Text(question.localizedText)
                    .font(.dsLabel(16, weight: .regular))
                    .foregroundColor(Color.dsPrimary)
                    .lineSpacing(5)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: 8) {
                    RoundedRectangle(cornerRadius: 1)
                        .fill(question.depth.color)
                        .frame(width: 16, height: 1.5)
                    Text(question.depth.localizedName)
                        .textCase(.uppercase)
                        .font(.dsLabel(8))
                        .tracking(dsTrack(2))
                        .foregroundColor(question.depth.color.opacity(0.8))
                }
            }

            Spacer()

            Button {
                let willBeFavorite = !appState.isFavorite(question)
                HapticManager.shared.favoriteToggled(isFavorite: willBeFavorite)
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    appState.toggleFavorite(question)
                }
            } label: {
                Image(systemName: isFav ? "bookmark.fill" : "bookmark")
                    .font(.system(size: 16, weight: .light))
                    .foregroundStyle(
                        isFav
                        ? LinearGradient.dsGoldGradient
                        : LinearGradient(colors: [Color.dsTertiary], startPoint: .top, endPoint: .bottom)
                    )
                    .frame(width: 44, height: 44)
            }
            .padding(.trailing, 8)
        }
        .padding(.vertical, 18)
        .contentShape(Rectangle())
    }
}

@MainActor
struct CustomQuestionComposer: View {
    @Environment(AppState.self) private var appState
    @State private var text: String = ""
    @State private var depth: QuestionDepth = .light
    @FocusState private var isTextFieldFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("ADD A QUESTION")
                .font(.dsLabel(9))
                .tracking(dsTrack(3))
                .foregroundStyle(LinearGradient.dsGoldGradient)
                .padding(.top, 14)
                .padding(.horizontal, 24)

            VStack(alignment: .leading, spacing: 10) {
                TextField("Type your question...", text: $text, axis: .vertical)
                    .focused($isTextFieldFocused)
                    .textFieldStyle(.plain)
                    .foregroundColor(Color.dsPrimary)
                    .font(.dsLabel(16))
                    .lineLimit(3, reservesSpace: true)
                    .padding(12)
                    .background(Color.dsSurfaceHigh)
                    .clipShape(RoundedRectangle(cornerRadius: 6))

                HStack(spacing: 12) {
                    Text("Depth:")
                        .font(.dsLabel(12))
                        .foregroundColor(Color.dsSecondary)

                    Picker("Depth", selection: $depth) {
                        Text("Light").tag(QuestionDepth.light)
                        Text("Medium").tag(QuestionDepth.medium)
                        Text("Deep").tag(QuestionDepth.deep)
                    }
                    .pickerStyle(.segmented)
                }

                HStack {
                    Spacer()

                    Button {
                        HapticManager.shared.success()
                        appState.addCustomQuestion(text: text, depth: depth)
                        text = ""
                        depth = .light
                        isTextFieldFocused = false
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "plus")
                                .font(.system(size: 12, weight: .light))

                            Text("Save Question")
                                .font(.dsLabel(13))
                        }
                        .foregroundColor(Color.dsBackground)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(
                            ZStack {
                                LinearGradient.dsGoldGradient
                                LinearGradient(
                                    colors: [Color.white.opacity(0.1), Color.clear],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            }
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 5))
                    }
                    .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 14)
        }
        .background(Color.dsBackground)
        .contentShape(Rectangle())
        .onTapGesture {
            isTextFieldFocused = false
        }
    }
}

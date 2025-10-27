//
//  HomeView.swift
//  Learning_journey
//
//  Created by najd aljarba on 29/04/1447 AH.


import SwiftUI

// MARK: - Palette
private enum Brand {
    static let back   = Color("black_back")
    static let blue   = Color("BLUE")
    static let orange = Color("orange0")
    static let white  = Color.white
}

// MARK: - Home (Page 1)
struct HomeView: View {
    @State private var topicText = ""
    @State private var timeframe: Timeframe = .week

    var body: some View {
        NavigationStack {
            ZStack {
                Brand.back.ignoresSafeArea()

                VStack(alignment: .leading, spacing: 24) {

                    // 🔥 دائرة الفليم
                    HStack {
                        Spacer()
                        ZStack {
                            Circle()
                                .fill(.ultraThinMaterial.opacity(0.15))
                                .background(Circle().fill(Color.black.opacity(0.8)))
                                .overlay(Circle().stroke(Brand.orange.opacity(0.3), lineWidth: 0.5))
                                .shadow(color: Brand.orange.opacity(0.1), radius: 4, y: 2)
                                .frame(width: 110, height: 110)
                                .blur(radius: 0.5)

                            Image("fire")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 34, height: 34)
                                .foregroundColor(Brand.orange)
                                .shadow(color: Brand.orange.opacity(0.2), radius: 5, y: 2)
                        }
                        .padding(.top, 18)
                        Spacer()
                    }

                    // Title + Subtitle
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Hello Learner")
                            .font(.system(size: 36, weight: .bold))
                            .foregroundColor(Brand.white)

                        Text("This app will help you learn everyday!")
                            .font(.body)
                            .foregroundColor(Brand.white.opacity(0.7))
                    }

                    // Input field
                    VStack(alignment: .leading, spacing: 10) {
                        Text("I want to learn")
                            .font(.headline)
                            .foregroundColor(Brand.white)

                        UnderlinedTextField(
                            placeholder: "Enter a topic (e.g. Swift, Design, Math...)",
                            text: $topicText
                        )
                    }

                    // Timeframe buttons
                    VStack(alignment: .leading, spacing: 12) {
                        Text("I want to learn it in a")
                            .font(.headline)
                            .foregroundColor(Brand.white)

                        HStack(spacing: 12) {
                            ForEach(Timeframe.allCases, id: \.self) { item in
                                Button {
                                    timeframe = item
                                } label: {
                                    Text(item.title)
                                        .font(.body.weight(.semibold))
                                        .padding(.horizontal, 22)
                                        .padding(.vertical, 14)
                                        .frame(minWidth: 84)
                                        .foregroundColor(Brand.white)
                                        .glassEffect()
                                        .background(
                                            Capsule()
                                                .fill(timeframe == item ? Brand.orange.opacity(0.8) : .clear)
                                        )
                                }
                                .buttonStyle(.plain)
                                .clipShape(Capsule())
                            }
                        }
                    }

                    Spacer(minLength: 16)

                    // ❗️NavigationLink بدل الزر — يفتح الصفحة الثانية
                    NavigationLink {
                        ActivityView(selectedTopic: topicText, timeframe: timeframe)
                    } label: {
                        Text("Start learning")
                            .font(.body.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 18)
                            .foregroundColor(Brand.white)
                            .background(Brand.orange)
                            .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
                            .glassEffect()
                    }
                    .buttonStyle(.plain)
                    .padding(.bottom, 24)

                }
                .padding(.horizontal, 24)
            }
            .toolbar(.hidden, for: .navigationBar) // نفس شكل شاشة كاملة
        }
    }
}


// MARK: - Components
private struct DarkGlassCircle<Content: View>: View {
    var diameter: CGFloat
    @ViewBuilder var content: Content

    init(diameter: CGFloat, @ViewBuilder content: @escaping () -> Content) {
        self.diameter = diameter
        self.content = content()
    }

    var body: some View {
        ZStack {
            Circle()
                .fill(Brand.blue.opacity(0.18))
                .overlay(Circle().stroke(Brand.orange, lineWidth: 1))
            content
        }
        .frame(width: diameter, height: diameter)
    }
}

private struct UnderlinedTextField: View {
    var placeholder: String
    @Binding var text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack(alignment: .leading) {
                if text.isEmpty {
                    Text(placeholder)
                        .foregroundColor(Brand.white.opacity(0.35))
                        .font(.body.weight(.semibold))
                }
                TextField("", text: $text)
                    .font(.body.weight(.semibold))
                    .foregroundColor(Brand.white)
                    .tint(Brand.orange)
            }

            Rectangle()
                .fill(Brand.blue.opacity(0.35))
                .frame(height: 1)
        }
        .padding(.top, 4)
    }
}

// MARK: - Enum
enum Timeframe: CaseIterable, Hashable {
    case week, month, year
    var title: String {
        switch self {
        case .week:  return "Week"
        case .month: return "Month"
        case .year:  return "Year"
        }
    }
}


#Preview {
    HomeView()
}


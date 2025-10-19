//
//  HomeView.swift
//  Learning_journey
//
//  Created by najd aljarba on 27/04/1447 AH.
//import SwiftUI

import SwiftUI

struct HomeView: View {
    @State private var topicText: String = ""
    @State private var timeframe: Timeframe = .week

    var body: some View {
        ZStack {
            // Use your color asset
            Color("black_back").ignoresSafeArea()

            VStack(alignment: .leading, spacing: 24) {

                // Circle + fire images from Assets
                HStack {
                    Spacer()
                    ZStack {
                        Image("circle")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 180, height: 180)
                            .shadow(color: Color.orange.opacity(0.4), radius: 10, y: 4)

                        Image("fire")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 60, height: 60)
                    }
                    .padding(.top, 24)
                    Spacer()
                }

                // Texts
                VStack(alignment: .leading, spacing: 8) {
                    Text("Hello Learner")
                        .font(.system(size: 36, weight: .bold))
                        .foregroundStyle(.white)

                    Text("This app will help you learn everyday!")
                        .foregroundStyle(.white.opacity(0.7))
                        .font(.system(size: 17))
                }
                .padding(.top, 8)

                // Input field
                Group {
                    Text("I want to learn")
                        .foregroundStyle(.white)
                        .font(.headline)

                    UnderlinedTextField(
                        placeholder: "Enter a topic (e.g. Swift, Design, Math...)",
                        text: $topicText
                    )
                }

                // Timeframe selector
                Group {
                    Text("I want to learn it in a")
                        .foregroundStyle(.white)
                        .font(.headline)

                    PillSelector(selection: $timeframe, items: Timeframe.allCases) { item, isSelected in
                        Text(item.title)
                            .font(.system(size: 18, weight: .semibold))
                            .padding(.horizontal, 20)
                            .padding(.vertical, 14)
                            .background(
                                Capsule()
                                    .fill(isSelected ? Color.orange : Color.white.opacity(0.08))
                            )
                            .foregroundStyle(isSelected ? .white : .white.opacity(0.9))
                    }
                }

                Spacer()

                // Start button
                Button {
                    print("User wants to learn \(topicText.isEmpty ? "something" : topicText) in a \(timeframe.title.lowercased())")
                } label: {
                    Text("Start learning")
                        .font(.system(size: 20, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(
                            RoundedRectangle(cornerRadius: 26)
                                .fill(LinearGradient(
                                    colors: [Color.orange, Color.orange.opacity(0.8)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ))
                        )
                        .foregroundStyle(.white)
                }
                .padding(.bottom, 24)
            }
            .padding(.horizontal, 24)
        }
    }
}

// MARK: - Components

private struct UnderlinedTextField: View {
    var placeholder: String
    @Binding var text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            TextField(placeholder, text: $text)
                .textInputAutocapitalization(.words)
                .disableAutocorrection(true)
                .foregroundStyle(.white)
                .font(.system(size: 20, weight: .semibold))

            Rectangle()
                .fill(Color.white.opacity(0.12))
                .frame(height: 1)
        }
        .padding(.top, 4)
    }
}

private struct PillSelector<Item: Hashable & CaseIterable, Content: View>: View where Item.AllCases: RandomAccessCollection {
    @Binding var selection: Item
    let items: Item.AllCases
    @ViewBuilder let content: (Item, Bool) -> Content   // <- ViewBuilder for iOS 16 friendliness

    var body: some View {
        HStack(spacing: 14) {
            ForEach(Array(items), id: \.self) { item in
                let selected = (item == selection)
                Button { selection = item } label: {
                    content(item, selected)
                }
                .buttonStyle(.plain)
            }
        }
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

// MARK: - iOS 16 preview
struct HomeView_Previews: PreviewProvider {
    static var previews: some View {
        HomeView()
            .previewDisplayName("Onboarding")
    }
}

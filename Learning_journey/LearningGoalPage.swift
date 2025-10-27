//
//  LearningGoalPage.swift
//  Learning_journey
//
//  Created by najd aljarba on 04/05/1447 AH.
//
import SwiftUI

struct LearningGoalPage: View {
    @ObservedObject var vm: ActivityView.VM
    @Environment(\.dismiss) private var dismiss

    @State private var titleText: String
    @State private var period: Period
    @State private var showConfirm = false

    enum Period: String, CaseIterable, Identifiable {
        case week, month, year
        var id: Self { self }
        var label: String {
            switch self {
            case .week:  return "Week"
            case .month: return "Month"
            case .year:  return "Year"
            }
        }
        var days: Int {
            switch self {
            case .week:  return 7
            case .month: return 30
            case .year:  return 365
            }
        }
    }

    init(vm: ActivityView.VM) {
        self.vm = vm
        _titleText = State(initialValue: vm.goalTitle.replacingOccurrences(of: "Learning ", with: ""))
        let d = vm.goalTargetDays
        if d >= 300 { _period = State(initialValue: .year) }
        else if d >= 25 { _period = State(initialValue: .month) }
        else { _period = State(initialValue: .week) }
    }

    var body: some View {
        ZStack {
            // ===== المحتوى الرئيسي =====
            VStack(spacing: 22) {
                Text("Learning Goal")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.white)
                    .padding(.top, 6)

                // I want to learn
                VStack(alignment: .leading, spacing: 10) {
                    Text("I want to learn")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.7))
                    TextField("Swift", text: $titleText)
                        .textInputAutocapitalization(.words)
                        .submitLabel(.done)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(.white)
                    Divider().background(.white.opacity(0.15))
                }
                .padding(.horizontal, 16)

                // I want to learn it in a
                VStack(alignment: .leading, spacing: 12) {
                    Text("I want to learn it in a")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.7))

                    HStack(spacing: 10) {
                        ForEach(Period.allCases) { p in
                            Button {
                                period = p
                            } label: {
                                Text(p.label)
                                    .font(.system(size: 14, weight: .semibold))
                                    .padding(.horizontal, 16).padding(.vertical, 10)
                                    .background(
                                        Capsule().fill(p == period ? Color("orange0") : Color.white.opacity(0.08))
                                    )
                                    .foregroundStyle(p == period ? .white : .white.opacity(0.9))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.horizontal, 16)

                Spacer()
            }
            .background(Color("black_back").ignoresSafeArea())
            .toolbar {
                // زر تأكيد ✅
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { showConfirm = true } label: {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundStyle(Color("orange0"))
                    }
                }
            }

            // ===== الحوار المخصص (Overlay) =====
            if showConfirm {
                Color.black.opacity(0.45)
                    .ignoresSafeArea()
                    .transition(.opacity)

                VStack(spacing: 14) {
                    // البطاقة
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Update Learning goal")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(.white)

                        Text("If you update now, your streak will start over.")
                            .font(.system(size: 14, weight: .regular))
                            .foregroundStyle(.white.opacity(0.8))

                        HStack(spacing: 12) {
                            // ← هذا زر Dismiss بالشكل اللي في الصورة
                            Button {
                                withAnimation(.spring(response: 0.25, dampingFraction: 0.95)) {
                                    showConfirm = false
                                }
                            } label: {
                                Text("Dismiss")
                                    .font(.system(size: 15, weight: .semibold))
                                    .frame(maxWidth: .infinity, minHeight: 44)
                            }
                            .background(
                                Capsule().fill(Color.white.opacity(0.12))
                            )
                            .overlay(
                                Capsule().stroke(Color.white.opacity(0.10), lineWidth: 1)
                            )
                            .foregroundStyle(.white)

                            // زر Update البرتقالي
                            Button {
                                applyUpdateAndReset()
                            } label: {
                                Text("Update")
                                    .font(.system(size: 15, weight: .semibold))
                                    .frame(maxWidth: .infinity, minHeight: 44)
                            }
                            .background(
                                Capsule().fill(Color("orange0"))
                            )
                            .foregroundStyle(.white)
                        }
                        .padding(.top, 6)
                    }
                    .padding(16)
                    .background(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(Color.black.opacity(0.9))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(Color.white.opacity(0.08), lineWidth: 1)
                    )
                    .padding(.horizontal, 20)
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.easeInOut(duration: 0.2), value: showConfirm)
    }

    private func applyUpdateAndReset() {
        vm.goalTitle = "Learning \(titleText.trimmingCharacters(in: .whitespacesAndNewlines))"
        vm.goalTargetDays = period.days

        // تصفير الستريك
        vm.learnedToday = false
        vm.freezedToday = false
        vm.learnedCount = 0
        vm.freezedCount = 0

        // إغلاق الحوار والرجوع
        showConfirm = false
        dismiss()
    }
}

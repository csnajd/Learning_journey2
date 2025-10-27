//
//  ActivitiesCalendarPage.swift
//  Learning_journey
//
//  Created by najd aljarba on 04/05/1447 AH.
//

import SwiftUI

struct ActivitiesCalendarPage: View {
    @Environment(\.dismiss) private var dismiss   // ← للرجوع

    @State private var selectedDate: Date = Date()
    @State private var startMode: StartMode = .current

    enum StartMode: String, CaseIterable, Identifiable {
        case current, beginning
        var id: Self { self }
        var title: String {
            switch self {
            case .current:   return "All activities — Current"
            case .beginning: return "All activities — Beginning"
            }
        }
    }

    var body: some View {
        VStack(spacing: 12) {
            Text(startMode.title)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(.white)
                .padding(.top, 8)

            Picker("", selection: $startMode) {
                Text("Current").tag(StartMode.current)
                Text("Beginning").tag(StartMode.beginning)
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 16)
            .onChange(of: startMode) { _ in
                selectedDate = (startMode == .current) ? Date() : earliestActivityDate
            }

            CalendarView(
                selectedDate: $selectedDate,
                learnedDays: allLearnedDays,
                frozenDays: allFrozenDays,
                scrollDirection: .vertical
            )
            .padding(.horizontal, 12)

            Spacer(minLength: 8)
        }
        .background(Color("black_back").ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            // ← زر أعلى يسار يرجّع للـ ActivityView
            ToolbarItem(placement: .navigationBarLeading) {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "calendar")
                        .font(.system(size: 13, weight: .bold))
                        .frame(width: 32, height: 32)                 // نفس ستايل الهيدر
                        .foregroundStyle(.white)
                        .background(Color.white.opacity(0.08), in: Circle())
                        .overlay(Circle().stroke(Color.white.opacity(0.10), lineWidth: 1))
                }
            }
            ToolbarItem(placement: .principal) {
                Text("All activities")
                    .font(.system(size: 16, weight: .semibold))
            }
        }
        .tint(.white)
        .onAppear {
            selectedDate = (startMode == .current) ? Date() : earliestActivityDate
        }
    }

    // MARK: - Demo coloring (عدّليها لداتاك الحقيقية)
    private var earliestActivityDate: Date {
        Calendar.current.date(byAdding: .month, value: -12, to: Date()) ?? Date()
    }
    private var allDatesRange: [Date] {
        let cal = Calendar.current
        let start = cal.date(from: cal.dateComponents([.year, .month], from: earliestActivityDate)) ?? earliestActivityDate
        let endMonthStart = cal.date(from: cal.dateComponents([.year, .month], from: Date())) ?? Date()
        let end = cal.date(byAdding: .month, value: 1, to: endMonthStart) ?? Date()

        var dates: [Date] = []
        var d = start
        while d < end {
            dates.append(d)
            d = cal.date(byAdding: .day, value: 1, to: d) ?? d
        }
        return dates
    }
    private func learnedMark(for date: Date) -> Bool {
        date < Date() && Calendar.current.component(.day, from: date) % 2 == 0
    }
    private func freezeMark(for date: Date) -> Bool {
        date < Date() && Calendar.current.component(.day, from: date) % 7 == 0
    }
    private var allLearnedDays: [Date] { allDatesRange.filter { learnedMark(for: $0) } }
    private var allFrozenDays:  [Date] { allDatesRange.filter { freezeMark(for: $0) } }
}

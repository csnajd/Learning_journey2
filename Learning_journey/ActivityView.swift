//
//  Activity.swift
//  Learning_journey
//
//  Created by najd aljarba on 30/04/1447 AH.
//
//
//  Activity.swift
//  Learning_journey
//
//  Created by najd aljarba on 30/04/1447 AH.
import SwiftUI

struct ActivityView: View {

    // ===== NEW: للتحويل إلى HomeView عند اكتمال الهدف =====
    @State private var goToNewGoal = false

    // MARK: - ViewModel (nested / single top-level type)
    final class VM: ObservableObject {
        // Published UI State
        @Published var selectedDate: Date = Date()
        @Published var currentWeekAnchor: Date = Date()

        @Published var learnedToday: Bool = false
        @Published var freezedToday: Bool = false

        @Published var learnedCount: Int = 0
        @Published var freezedCount: Int = 0

        // Config
        let freezeLimit: Int = 2

        // من الصفحة الأولى
        @Published var goalTitle: String
        @Published var goalTargetDays: Int

        // تخزين العلامات اليدوية
        @Published private var learnedDates: Set<DateComponents> = []
        @Published private var freezedDates: Set<DateComponents> = []

        init(goalTitle: String = "Learning Swift", goalTargetDays: Int = 6) {
            self.goalTitle = goalTitle
            self.goalTargetDays = goalTargetDays
        }

        // Helpers
        private func key(_ date: Date) -> DateComponents {
            Calendar.current.dateComponents([.year, .month, .day], from: date)
        }
        func markLearned(_ date: Date) {
            let k = key(date)
            freezedDates.remove(k)
            learnedDates.insert(k)
            recomputeCounts()
        }
        func markFreezed(_ date: Date) {
            let k = key(date)
            learnedDates.remove(k)
            freezedDates.insert(k)
            recomputeCounts()
        }
        func clearMark(_ date: Date) {
            let k = key(date)
            learnedDates.remove(k)
            freezedDates.remove(k)
            recomputeCounts()
        }
        private func recomputeCounts() {
            learnedCount = learnedDates.count
            freezedCount = freezedDates.count
        }

        // Selected-day state
        var selectedIsLearned: Bool { learnedMark(for: selectedDate) }
        var selectedIsFreezed: Bool { freezeMark(for: selectedDate) }
        var canFreezeSelected: Bool {
            !selectedIsLearned && !selectedIsFreezed && (freezedCount < freezeLimit)
        }
        var bigButtonText: String {
            if selectedIsFreezed { return "Day\nFreezed" }
            if selectedIsLearned { return "Learned\nThis Day" }
            return "Log as\nLearned"
        }
        var isGoalCompleted: Bool { learnedCount >= goalTargetDays }

        // Intents (على اليوم المختار)
        func logLearned() {
            guard !selectedIsLearned && !selectedIsFreezed else { return }
            markLearned(selectedDate)
            learnedToday = true
        }
        func logFreezed() {
            guard canFreezeSelected else { return }
            markFreezed(selectedDate)
            freezedToday = true
        }
        func shiftWeek(_ delta: Int) {
            if let new = Calendar.current.date(byAdding: .day, value: delta * 7, to: currentWeekAnchor) {
                currentWeekAnchor = new
                selectedDate = weekDates(anchor: new).first ?? new
            }
        }

        // Goal actions
        func startNewGoal() {
            learnedToday = false
            freezedToday = false
            learnedCount = 0
            freezedCount = 0
            learnedDates.removeAll()
            freezedDates.removeAll()
        }
        func repeatSameGoal() {
            learnedToday = false
            freezedToday = false
            learnedCount = 0
            freezedCount = 0
            learnedDates.removeAll()
            freezedDates.removeAll()
        }

        // Calendar helpers
        func monthTitle(_ date: Date) -> String {
            let f = DateFormatter(); f.dateFormat = "LLLL yyyy"
            return f.string(from: date).capitalized
        }
        func weekSymbols() -> [String] {
            let f = DateFormatter(); f.locale = Locale(identifier: "en_US_POSIX")
            return f.shortWeekdaySymbols.map { $0.uppercased() }
        }
        func weekDates(anchor: Date) -> [Date] {
            let cal = Calendar.current
            let start = cal.date(from: cal.dateComponents([.yearForWeekOfYear, .weekOfYear], from: anchor)) ?? anchor
            return (0..<7).compactMap { cal.date(byAdding: .day, value: $0, to: start) }
        }
        func isSameDay(_ a: Date, _ b: Date) -> Bool {
            Calendar.current.isDate(a, inSameDayAs: b)
        }

        // علامات واجهة
        func learnedMark(for date: Date) -> Bool { learnedDates.contains(key(date)) }
        func freezeMark(for date: Date) -> Bool  { freezedDates.contains(key(date)) }
    }

    // MARK: - StateObject
    @StateObject private var vm: VM

    // MARK: - Custom init
    init(selectedTopic: String? = nil, timeframe: Timeframe = .week) {
        let raw = (selectedTopic ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let topic = raw.isEmpty ? "Swift" : raw
        let title = "Learning \(topic)"
        let targetDays: Int = {
            switch timeframe {
            case .week:  return 6
            case .month: return 26
            case .year:  return 300
            }
        }()
        _vm = StateObject(wrappedValue: VM(goalTitle: title, goalTargetDays: targetDays))
    }

    // MARK: - Palette & Layout
    private enum Brand {
        static let back   = Color("black_back")
        static let orange = Color("orange0")
        static let blue   = Color("BLUE")
        static let white  = Color.white
    }
    private enum L {
        static let screenPaddingH: CGFloat = 16
        static let headerTitleSize: CGFloat = 32
        static let headerIcon: CGFloat = 32
        static let cardCorner: CGFloat = 14
        static let cardPad: CGFloat = 14
        static let weekdayFont: CGFloat = 11
        static let dayDot: CGFloat = 30
        static let dayFont: CGFloat = 13
        static let statHeight: CGFloat = 56
        static let statCorner: CGFloat = 12
        static let bigButtonMax: CGFloat = 320
        static let bigButtonScale: CGFloat = 0.78
        static let bigLabel: CGFloat = 22
        static let freezeH: CGFloat = 52
        static let freezeCorner: CGFloat = 22
        static let sectionSpacing: CGFloat = 14
    }

    var body: some View {
        GeometryReader { gp in
            let width = gp.size.width - (L.screenPaddingH * 2)
            let circleD = min(width * L.bigButtonScale, L.bigButtonMax)

            ZStack {
                Brand.back.ignoresSafeArea()

                VStack(alignment: .leading, spacing: L.sectionSpacing) {

                    // Header
                    HStack(spacing: 10) {
                        Text("Activity")
                            .font(.system(size: L.headerTitleSize, weight: .bold))
                            .foregroundStyle(Brand.white)
                        Spacer()

                        NavigationLink(destination: ActivitiesCalendarPage()) {
                            Image(systemName: "calendar")
                                .font(.system(size: 13, weight: .bold))
                                .frame(width: L.headerIcon, height: L.headerIcon)
                                .foregroundStyle(Brand.white)
                                .background(Brand.white.opacity(0.08), in: Circle())
                                .overlay(Circle().stroke(Brand.white.opacity(0.10), lineWidth: 1))
                        }
                        .buttonStyle(.plain)

                        NavigationLink(destination: LearningGoalPage(vm: vm)) {
                            Image(systemName: "pencil.and.outline")
                                .font(.system(size: 13, weight: .bold))
                                .frame(width: L.headerIcon, height: L.headerIcon)
                                .foregroundStyle(Brand.white)
                                .background(Brand.white.opacity(0.08), in: Circle())
                                .overlay(Circle().stroke(Brand.white.opacity(0.10), lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.top, 4)

                    // Calendar Card
                    calendarCard

                    // Switch
                    if vm.isGoalCompleted {
                        goalCompletedBlock
                    } else {
                        learningActionsBlock(circleD: circleD)
                    }

                    // Footer usage
                    Text("\(vm.freezedCount) out of \(vm.freezeLimit) \(vm.freezeLimit == 1 ? "Freeze" : "Freezes") used")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Brand.white.opacity(0.45))
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.bottom, 6)
                }
                .padding(.horizontal, L.screenPaddingH)
                .padding(.bottom, 10)

                // ===== رابط مخفي للتوجّه إلى HomeView =====
                NavigationLink(
                    destination: HomeView()
                        .toolbar(.hidden, for: .navigationBar)
                        .navigationBarBackButtonHidden(true),
                    isActive: $goToNewGoal
                ) { EmptyView() }
            }
        }
    }

    // MARK: - Subviews

    private var calendarCard: some View {
        VStack(spacing: 10) {
            HStack {
                Text(vm.monthTitle(vm.currentWeekAnchor))
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Brand.white)
                Spacer()
                HStack(spacing: 14) {
                    Button { vm.shiftWeek(-1) } label: { Image(systemName: "chevron.left") }
                    Button { vm.shiftWeek(+1) } label: { Image(systemName: "chevron.right") }
                }
                .foregroundStyle(Brand.white.opacity(0.9))
            }

            HStack {
                ForEach(vm.weekSymbols(), id: \.self) { sym in
                    Text(sym)
                        .font(.system(size: L.weekdayFont, weight: .semibold))
                        .foregroundStyle(Brand.white.opacity(0.65))
                        .frame(maxWidth: .infinity)
                }
            }

            let week = vm.weekDates(anchor: vm.currentWeekAnchor)
            HStack(spacing: 8) {
                ForEach(week, id: \.self) { date in
                    let isLearned = vm.learnedMark(for: date)
                    let isFreezed = vm.freezeMark(for: date)

                    dayDot(
                        date: date,
                        isSelected: vm.isSameDay(date, vm.selectedDate),
                        isToday: vm.isSameDay(date, Date()),
                        learned: isLearned,
                        freezed: isFreezed,
                        dotSize: L.dayDot,
                        fontSize: L.dayFont
                    )
                    .onTapGesture { vm.selectedDate = date } // اختيار فقط
                    .frame(maxWidth: .infinity)
                }
            }

            Divider().overlay(Brand.white.opacity(0.12))

            Text(vm.goalTitle)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Brand.white.opacity(0.9))
                .frame(maxWidth: .infinity, alignment: .leading)

            HStack(spacing: 12) {
                statChip(
                    system: "flame.fill",
                    value: vm.learnedCount,
                    label: vm.learnedCount == 1 ? "Day Learned" : "Days Learned",
                    fg: Brand.orange,
                    bg: Brand.orange.opacity(0.20),
                    height: L.statHeight,
                    corner: L.statCorner
                )
                statChip(
                    system: "cube.fill",
                    value: vm.freezedCount,
                    label: vm.freezedCount == 1 ? "Day Freezed" : "Days Freezed",
                    fg: Brand.white,
                    bg: Brand.blue.opacity(0.22),
                    height: L.statHeight,
                    corner: L.statCorner
                )
            }
        }
        .padding(L.cardPad)
        .background(
            RoundedRectangle(cornerRadius: L.cardCorner, style: .continuous)
                .fill(Color.black.opacity(0.5))
                .background(.ultraThinMaterial.opacity(0.15))
        )
        .overlay(
            RoundedRectangle(cornerRadius: L.cardCorner, style: .continuous)
                .stroke(Brand.white.opacity(0.10), lineWidth: 1)
        )
    }

    private func learningActionsBlock(circleD: CGFloat) -> some View {
        VStack(spacing: 16) {
            Spacer(minLength: 8)

            HStack {
                Spacer()
                ZStack {
                    let circleColor = vm.selectedIsFreezed ? Brand.blue
                                      : (vm.selectedIsLearned ? Brand.back : Brand.orange)
                    let innerCircleD = circleD * 0.88

                    Circle().fill(Color.white.opacity(0.15))

                    Circle()
                        .fill(circleColor)
                        .frame(width: innerCircleD, height: innerCircleD)
                        .shadow(color: circleColor.opacity(0.18), radius: 14, y: 8)

                    Text(vm.bigButtonText)
                        .font(.system(size: L.bigLabel, weight: .bold))
                        .foregroundStyle(Brand.white)
                        .multilineTextAlignment(.center)
                }
                .frame(width: circleD, height: circleD)
                .onTapGesture { vm.logLearned() }
                Spacer()
            }
            .padding(.vertical, 12)
            .disabled(vm.selectedIsLearned || vm.selectedIsFreezed)

            Button(action: vm.logFreezed) {
                Text("Log as Freezed")
                    .font(.system(size: 17, weight: .semibold))
                    .frame(maxWidth: .infinity)
                    .frame(height: L.freezeH)
            }
            .background(
                Capsule(style: .continuous)
                    .fill(vm.canFreezeSelected ? Brand.blue.opacity(0.80) : Brand.blue.opacity(0.20))
                    .glassEffect()
            )
            .overlay(
                Capsule(style: .continuous)
                    .stroke(vm.canFreezeSelected ? Brand.blue : Brand.blue.opacity(0.30), lineWidth: 1)
            )
            .foregroundStyle(Brand.white.opacity(vm.canFreezeSelected ? 1.0 : 0.45))
            .clipShape(RoundedRectangle(cornerRadius: L.freezeCorner, style: .continuous))
            .disabled(!vm.canFreezeSelected)
        }
    }

    private var goalCompletedBlock: some View {
        VStack(spacing: 18) {
            Image("hand")
                .resizable()
                .scaledToFit()
                .frame(width: 60, height: 60)
                .shadow(color: Color.orange.opacity(0.4), radius: 6, y: 3)

            Text("Will done!")
                .font(.system(size: 24, weight: .bold))
                .foregroundStyle(Brand.white)
            Text("Goal completed! start learning again or\nset new learning goal")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Brand.white.opacity(0.5))
                .multilineTextAlignment(.center)

            // ⬇️ ينقلك لـ HomeView
            Button {
                vm.startNewGoal()
                goToNewGoal = true
            } label: {
                Text("Set new learning goal")
                    .font(.system(size: 17, weight: .semibold))
                    .frame(maxWidth: .infinity)
                    .frame(height: 54)
            }
            .background(
                Capsule(style: .continuous)
                    .fill(Brand.orange)
                    .shadow(color: Brand.orange.opacity(0.25), radius: 10, y: 6)
            )
            .overlay(
                Capsule(style: .continuous)
                    .stroke(Brand.white.opacity(0.12), lineWidth: 1)
            )
            .foregroundStyle(Brand.white)
            .clipShape(Capsule())

            Button { vm.repeatSameGoal() } label: {
                Text("Set same learning goal and duration")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Brand.orange)
            }
            .buttonStyle(.plain)

            Spacer(minLength: 8)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 8)
    }

    // MARK: - Inline helpers
    private func dayDot(
        date: Date,
        isSelected: Bool,
        isToday: Bool,
        learned: Bool,
        freezed: Bool,
        dotSize: CGFloat,
        fontSize: CGFloat
    ) -> some View {
        let fill: Color = {
            if isToday  { return Brand.orange }
            if learned  { return Brand.orange.opacity(0.35) }
            if freezed  { return Brand.blue.opacity(0.35) }
            return Color.white.opacity(0.06)
        }()
        return VStack(spacing: 6) {
            ZStack {
                Circle()
                    .fill(fill)
                    .frame(width: dotSize, height: dotSize)
                Text("\(Calendar.current.component(.day, from: date))")
                    .font(.system(size: fontSize, weight: .bold))
                    .foregroundStyle(isToday ? .black : Brand.white)
                    .overlay(
                        Circle()
                            .stroke(isSelected ? Brand.white.opacity(0.25) : .clear, lineWidth: 1)
                            .frame(width: dotSize + 6, height: dotSize + 6)
                    )
            }
        }
        .padding(.vertical, 1)
    }

    private func statChip(
        system: String,
        value: Int,
        label: String,
        fg: Color,
        bg: Color,
        height: CGFloat,
        corner: CGFloat
    ) -> some View {
        HStack(spacing: 10) {
            Image(systemName: system)
                .font(.system(size: 14, weight: .bold))
            VStack(alignment: .leading, spacing: 2) {
                Text("\(value)")
                    .font(.system(size: 18, weight: .bold))
                Text(label)
                    .font(.system(size: 12, weight: .semibold))
                    .opacity(0.8)
            }
            Spacer()
        }
        .foregroundStyle(fg)
        .padding(.horizontal, 12)
        .frame(height: height)
        .frame(maxWidth: .infinity)
        .background(bg, in: RoundedRectangle(cornerRadius: corner, style: .continuous))
    }
}

// MARK: - Preview
#Preview {
    NavigationStack { ActivityView(selectedTopic: "swift", timeframe: .week) }
}

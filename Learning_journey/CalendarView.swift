//
//  CalendarView.swift
//  Learning_journey
//
//  Created by najd aljarba on 04/05/1447 AH.
//

import SwiftUI
import FSCalendar

struct CalendarView: UIViewRepresentable {
    @Binding var selectedDate: Date
    var learnedDays: [Date]
    var frozenDays: [Date]
    var scrollDirection: FSCalendarScrollDirection = .vertical

    func makeUIView(context: Context) -> FSCalendar {
        let c = FSCalendar()
        c.delegate = context.coordinator
        c.dataSource = context.coordinator
        c.backgroundColor = .clear
        c.scrollEnabled = true
        c.scrollDirection = scrollDirection
        c.scope = .month

        // General appearance
        c.appearance.headerTitleColor = .white
        c.appearance.weekdayTextColor = .lightGray
        c.appearance.titleDefaultColor = .white
        c.appearance.titleSelectionColor = .white
        c.appearance.selectionColor = UIColor(named: "orange")
        c.appearance.todayColor = UIColor(named: "orange")
        c.appearance.borderRadius = 1.0 // perfect circles

        // Fonts
        c.appearance.titleFont = UIFont.systemFont(ofSize: 15, weight: .semibold)
        c.appearance.headerTitleFont = UIFont.systemFont(ofSize: 17, weight: .semibold)
        c.appearance.weekdayFont = UIFont.systemFont(ofSize: 11, weight: .semibold)

        // Header style
        c.appearance.caseOptions = [.headerUsesUpperCase, .weekdayUsesUpperCase]
        c.appearance.headerMinimumDissolvedAlpha = 0
        c.appearance.headerTitleAlignment = .center
        c.appearance.headerDateFormat = "LLLL yyyy"

        // Clean look
        c.appearance.eventDefaultColor = .clear
        c.appearance.eventSelectionColor = .clear
        c.appearance.titleOffset = CGPoint(x: 0, y: 0)
        c.placeholderType = .none
        c.appearance.borderSelectionColor = .clear

        return c
    }

    func updateUIView(_ uiView: FSCalendar, context: Context) {
        uiView.select(selectedDate)
        uiView.reloadData()
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, FSCalendarDelegate, FSCalendarDataSource, FSCalendarDelegateAppearance {
        var parent: CalendarView
        init(_ parent: CalendarView) { self.parent = parent }

        func calendar(_ calendar: FSCalendar, didSelect date: Date, at monthPosition: FSCalendarMonthPosition) {
            parent.selectedDate = date
        }

        func calendar(_ calendar: FSCalendar, appearance: FSCalendarAppearance, fillDefaultColorFor date: Date) -> UIColor? {
            if parent.learnedDays.contains(where: { Calendar.current.isDate($0, inSameDayAs: date) }) {
                return UIColor(named: "orange")?.withAlphaComponent(0.22)
            } else if parent.frozenDays.contains(where: { Calendar.current.isDate($0, inSameDayAs: date) }) {
                return UIColor(named: "cyan")?.withAlphaComponent(0.22)
            }
            if Calendar.current.isDateInToday(date) {
                return UIColor(named: "orange")
            }
            return nil
        }

        func calendar(_ calendar: FSCalendar, appearance: FSCalendarAppearance, titleDefaultColorFor date: Date) -> UIColor? {
            if parent.learnedDays.contains(where: { Calendar.current.isDate($0, inSameDayAs: date) }) {
                return UIColor(named: "orange")
            } else if parent.frozenDays.contains(where: { Calendar.current.isDate($0, inSameDayAs: date) }) {
                return UIColor(named: "cyan")
            }
            if Calendar.current.isDateInToday(date) {
                return .white
            }
            return .white
        }

        func calendar(_ calendar: FSCalendar, appearance: FSCalendarAppearance, borderRadiusFor date: Date) -> CGFloat {
            return 1.0 // keeps perfect circle
        }
    }
}

//
//  CalendarView.swift
//  The Ratio
//
//  Created by ishaan on 12/25/25.
//

import SwiftUI

struct CalendarView: View {
    @ObservedObject var manager: ConsistencyManager
    
    var body: some View {
        ScrollViewReader { proxy in
            ZStack(alignment: .top) {
                ScrollView {
                    VStack(spacing: 30) {
                        ForEach(monthsToShow, id: \.self) { month in
                            MonthView(manager: manager, month: month)
                                .id(month)
                        }
                    }
                    .padding()
                }
                .onAppear {
                    // Scroll to current month (at bottom) when view appears
                    if let currentMonth = currentMonth {
                        proxy.scrollTo(currentMonth, anchor: .bottom)
                    }
                }
                
                // Fade gradient at top - pinned to screen top
                VStack(spacing: 0) {
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(uiColor: .systemBackground),
                            Color(uiColor: .systemBackground).opacity(0)
                        ]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .frame(height: 120)
                    Spacer()
                }
                .ignoresSafeArea(edges: .top)
                .allowsHitTesting(false)
            }
        }
    }
    
    private var currentMonth: Date? {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month], from: Date())
        return calendar.date(from: components)
    }
    
    private var monthsToShow: [Date] {
        var months: [Date] = []
        let calendar = Calendar.current
        let now = Date()
        
        // Start from 12 months ago and go up to current month (no future)
        for i in 0..<13 {
            if let month = calendar.date(byAdding: .month, value: -i, to: now) {
                let monthComponents = calendar.dateComponents([.year, .month], from: month)
                if let monthStart = calendar.date(from: monthComponents) {
                    months.append(monthStart)
                }
            }
        }
        
        // Reverse so past is at top, current month at bottom
        return months.reversed()
    }
}

struct MonthView: View {
    @ObservedObject var manager: ConsistencyManager
    let month: Date
    
    private let calendar = Calendar.current
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(monthName)
                .font(.system(size: 18, weight: .medium))
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 7), spacing: 4) {
                ForEach(Array(daysInMonth.enumerated()), id: \.offset) { index, date in
                    if let date = date {
                        DaySquare(manager: manager, date: date)
                    } else {
                        Color.clear
                            .aspectRatio(1, contentMode: .fit)
                    }
                }
            }
        }
    }
    
    private var monthName: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: month)
    }
    
    private var daysInMonth: [Date?] {
        guard let range = calendar.range(of: .day, in: .month, for: month),
              let firstDay = calendar.date(from: calendar.dateComponents([.year, .month], from: month)) else {
            return []
        }
        
        // Get the weekday of the first day (1 = Sunday, 2 = Monday, etc.)
        let firstDayWeekday = calendar.component(.weekday, from: firstDay)
        // Adjust to 0-based (0 = Sunday, 1 = Monday, etc.)
        let leadingSpaces = (firstDayWeekday - 1) % 7
        
        var days: [Date?] = []
        
        // Add empty squares for days before the first day of the month
        for _ in 0..<leadingSpaces {
            days.append(nil)
        }
        
        // Add all days in the month
        for day in range {
            if let date = calendar.date(byAdding: .day, value: day - 1, to: firstDay) {
                days.append(date)
            }
        }
        
        return days
    }
}

struct DaySquare: View {
    @ObservedObject var manager: ConsistencyManager
    let date: Date
    @State private var tapCount = 0
    @State private var tapTimer: Timer?
    
    var body: some View {
        let isConsistent = manager.isConsistent(for: date)
        let isToday = Calendar.current.isDateInToday(date)
        
        RoundedRectangle(cornerRadius: 4)
            .fill(colorForDay(isConsistent: isConsistent, isToday: isToday))
            .aspectRatio(1, contentMode: .fit)
            .overlay(
                RoundedRectangle(cornerRadius: 4)
                    .stroke(isToday ? Color.blue : Color.clear, lineWidth: 2)
            )
            .onTapGesture {
                handleTap()
            }
    }
    
    private func handleTap() {
        tapCount += 1
        
        // Cancel previous timer
        tapTimer?.invalidate()
        
        if tapCount == 3 {
            // Triple tap detected - mark as inconsistent (no)
            manager.markInconsistent(for: date)
            tapCount = 0
        } else if tapCount == 2 {
            // Wait a bit to see if it's a triple tap
            tapTimer = Timer.scheduledTimer(withTimeInterval: 0.3, repeats: false) { _ in
                if tapCount == 2 {
                    // Double tap detected - remove mark
                    manager.removeMark(for: date)
                }
                tapCount = 0
            }
        } else {
            // Wait a bit to see if it's a double or triple tap
            tapTimer = Timer.scheduledTimer(withTimeInterval: 0.3, repeats: false) { _ in
                if tapCount == 1 {
                    // Single tap - mark as consistent
                    manager.markConsistent(for: date)
                }
                tapCount = 0
            }
        }
    }
    
    private func colorForDay(isConsistent: Bool?, isToday: Bool) -> Color {
        if let consistent = isConsistent {
            return consistent ? Color.green : Color.red
        }
        return Color.gray.opacity(0.2)
    }
}


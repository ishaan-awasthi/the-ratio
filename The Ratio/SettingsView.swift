//
//  SettingsView.swift
//  The Ratio
//
//  Created by ishaan on 12/25/25.
//

import SwiftUI

struct SettingsView: View {
    @ObservedObject var manager: ConsistencyManager
    @State private var selectedDate: Date
    @State private var notificationTime: Date
    
    init(manager: ConsistencyManager) {
        self.manager = manager
        _selectedDate = State(initialValue: manager.targetDate)
        _notificationTime = State(initialValue: manager.notificationTime)
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Countdown")) {
                    DatePicker(
                        "Target Date",
                        selection: $selectedDate,
                        displayedComponents: [.date]
                    )
                    .onChange(of: selectedDate) { newValue in
                        manager.updateTargetDate(newValue)
                    }
                    
                    Picker("Granularity", selection: Binding(
                        get: { manager.countdownGranularity },
                        set: { manager.updateGranularity($0) }
                    )) {
                        ForEach(CountdownGranularity.allCases, id: \.self) { granularity in
                            Text(granularity.rawValue).tag(granularity)
                        }
                    }
                }
                
                Section(header: Text("Notifications")) {
                    Toggle("Enable Notifications", isOn: Binding(
                        get: { manager.notificationsEnabled },
                        set: { enabled in
                            manager.updateNotificationsEnabled(enabled)
                            NotificationManager.shared.scheduleDailyNotification(
                                time: manager.notificationTime,
                                enabled: enabled
                            )
                        }
                    ))
                    
                    if manager.notificationsEnabled {
                        DatePicker(
                            "Notification Time",
                            selection: Binding(
                                get: { notificationTime },
                                set: { newTime in
                                    notificationTime = newTime
                                    manager.updateNotificationTime(newTime)
                                    NotificationManager.shared.scheduleDailyNotification(
                                        time: newTime,
                                        enabled: manager.notificationsEnabled
                                    )
                                }
                            ),
                            displayedComponents: [.hourAndMinute]
                        )
                    }
                }
                
                Section(header: Text("Data")) {
                    HStack {
                        Text("Consistent Days")
                        Spacer()
                        Text("\(manager.consistentCount)")
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("Inconsistent Days")
                        Spacer()
                        Text("\(manager.inconsistentCount)")
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("Ratio")
                        Spacer()
                        Text(manager.ratioDisplay)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("Settings")
        }
    }
}


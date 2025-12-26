//
//  ContentView.swift
//  The Ratio
//
//  Created by ishaan on 12/25/25.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var manager = ConsistencyManager()
    @State private var selectedTab = 1
    
    var body: some View {
        TabView(selection: $selectedTab) {
            CalendarView(manager: manager)
                .tabItem {
                    Label("Calendar", systemImage: "calendar")
                }
                .tag(0)
            
            HomeView(manager: manager)
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(1)
            
            SettingsView(manager: manager)
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
                .tag(2)
        }
        .onAppear {
            // Schedule notifications based on current settings
            NotificationManager.shared.scheduleDailyNotification(
                time: manager.notificationTime,
                enabled: manager.notificationsEnabled
            )
        }
    }
}

#Preview {
    ContentView()
}

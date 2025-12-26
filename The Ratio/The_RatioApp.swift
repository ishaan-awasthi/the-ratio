//
//  The_RatioApp.swift
//  The Ratio
//
//  Created by ishaan on 12/25/25.
//

import SwiftUI

@main
struct The_RatioApp: App {
    init() {
        // Request notification permissions on app launch
        NotificationManager.shared.requestAuthorization()
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

//
//  HomeView.swift
//  The Ratio
//
//  Created by ishaan on 12/25/25.
//

import SwiftUI

struct HomeView: View {
    @ObservedObject var manager: ConsistencyManager
    @State private var currentTime = Date()
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        VStack(spacing: 20) {
            // Title
            Text("the / ratio")
                .font(.system(size: 70, weight: .light))
                .padding(.top, 20)
            
            // Countdown
            Text(countdownString)
                .font(.system(size: 18, weight: .regular))
                .monospacedDigit()
                .foregroundColor(.gray)
            
            Spacer()
            
            // Ratio - the star of the show
            Text(manager.ratioDisplay)
                .font(.system(size: 100, weight: .light))
            
            Spacer()
            
            // Question
            Text("were you consistent today?")
                .font(.system(size: 20, weight: .regular))
            
            // Show recorded status or buttons - fixed height to prevent layout shift
            ZStack {
                if let todayStatus = manager.isConsistent(for: Date()) {
                    // Show recorded status
                    HStack(spacing: 4) {
                        Text("recorded:")
                            .font(.system(size: 14))
                            .foregroundColor(.secondary)
                        Text(todayStatus ? "yes" : "no")
                            .font(.system(size: 14))
                            .foregroundColor(todayStatus ? .green : .red)
                    }
                    .onTapGesture {
                        manager.removeMark()
                    }
                } else {
                    // Show buttons
                    HStack(spacing: 20) {
                        // Yes button
                        Button(action: {
                            manager.markConsistent()
                        }) {
                            Text("yes")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.white)
                                .padding(.horizontal, 24)
                                .padding(.vertical, 12)
                                .background(Color.green)
                                .cornerRadius(8)
                        }
                        
                        // No button
                        Button(action: {
                            manager.markInconsistent()
                        }) {
                            Text("no")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.white)
                                .padding(.horizontal, 24)
                                .padding(.vertical, 12)
                                .background(Color.red)
                                .cornerRadius(8)
                        }
                    }
                }
            }
            .frame(height: 50) // Fixed height to prevent layout shift
            
            Spacer()
        }
        .padding()
        .onReceive(timer) { _ in
            currentTime = Date()
        }
    }
    
    private var countdownString: String {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.month, .day, .hour, .minute, .second], from: currentTime, to: manager.targetDate)
        
        let months = max(0, components.month ?? 0)
        let days = max(0, components.day ?? 0)
        let hours = max(0, components.hour ?? 0)
        let minutes = max(0, components.minute ?? 0)
        let seconds = max(0, components.second ?? 0)
        
        switch manager.countdownGranularity {
        case .all:
            return String(format: "%dmo, %dd, %dhr, %dm, %ds", months, days, hours, minutes, seconds)
        case .noSeconds:
            return String(format: "%dmo, %dd, %dhr, %dm", months, days, hours, minutes)
        case .daysOnly:
            let totalDays = months * 30 + days
            return String(format: "%dd", totalDays)
        case .monthsDays:
            return String(format: "%dmo, %dd", months, days)
        }
    }
}


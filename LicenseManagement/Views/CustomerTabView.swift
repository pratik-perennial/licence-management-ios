//
//  CustomerTabView.swift
//  LicenseManagement
//
//  Created on iOS
//

import SwiftUI

enum CustomerTab: Int {
    case dashboard = 0
    case request = 1
    case history = 2
}

struct CustomerTabView: View {
    @EnvironmentObject var authManager: AuthenticationManager
    @State private var selectedTab: CustomerTab = .dashboard
    @State private var showProfile = false
    
    var body: some View {
        TabView(selection: $selectedTab) {
            CustomerDashboardView(selectedTab: $selectedTab)
                .tabItem {
                    Label("Dashboard", systemImage: "house.fill")
                }
                .tag(CustomerTab.dashboard)
            
            CustomerRequestView()
                .tabItem {
                    Label("Request", systemImage: "plus.circle.fill")
                }
                .tag(CustomerTab.request)
            
            CustomerHistoryView()
                .tabItem {
                    Label("History", systemImage: "clock.fill")
                }
                .tag(CustomerTab.history)
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    Button(action: {
                        showProfile = true
                    }) {
                        Label("Profile", systemImage: "person.fill")
                    }
                    Button(action: {
                        authManager.toggleDarkMode()
                    }) {
                        Label(authManager.isDarkMode ? "Light Mode" : "Dark Mode", 
                              systemImage: authManager.isDarkMode ? "sun.max.fill" : "moon.fill")
                    }
                    Divider()
                    Button(role: .destructive, action: {
                        authManager.clearAuth()
                    }) {
                        Label("Logout", systemImage: "arrow.right.square")
                    }
                } label: {
                    Image(systemName: "person.circle.fill")
                        .font(.title3)
                }
            }
        }
        .sheet(isPresented: $showProfile) {
            UserProfileView()
                .environmentObject(authManager)
        }
    }
}


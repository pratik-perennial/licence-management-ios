//
//  AdminTabView.swift
//  LicenseManagement
//
//  Created on iOS
//

import SwiftUI

struct AdminTabView: View {
    @EnvironmentObject var authManager: AuthenticationManager
    @State private var showProfile = false
    
    var body: some View {
        TabView {
            AdminDashboardView()
                .tabItem {
                    Label("Dashboard", systemImage: "chart.bar.fill")
                }
            
            AdminCustomersView()
                .tabItem {
                    Label("Customers", systemImage: "person.2.fill")
                }
            
            AdminPacksView()
                .tabItem {
                    Label("Packs", systemImage: "cube.box.fill")
                }
            
            AdminSubscriptionsView()
                .tabItem {
                    Label("Subscriptions", systemImage: "doc.text.fill")
                }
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


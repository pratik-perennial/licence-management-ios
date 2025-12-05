//
//  LicenseManagementApp.swift
//  LicenseManagement
//
//  Created on iOS
//

import SwiftUI

@main
struct LicenseManagementApp: App {
    @StateObject private var authManager = AuthenticationManager()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authManager)
                .preferredColorScheme(authManager.isDarkMode ? .dark : .light)
        }
    }
}



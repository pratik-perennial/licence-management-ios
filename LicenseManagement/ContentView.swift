//
//  ContentView.swift
//  LicenseManagement
//
//  Created on iOS
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var authManager: AuthenticationManager
    
    var body: some View {
        Group {
            if authManager.isAuthenticated {
                if authManager.userRole == "admin" {
                    AdminTabView()
                } else {
                    CustomerTabView()
                }
            } else {
                LoginView()
            }
        }
        .animation(.easeInOut, value: authManager.isAuthenticated)
    }
}



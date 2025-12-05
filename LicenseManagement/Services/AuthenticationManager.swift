//
//  AuthenticationManager.swift
//  LicenseManagement
//
//  Created on iOS
//

import Foundation
import SwiftUI

class AuthenticationManager: ObservableObject {
    @Published var isAuthenticated = false
    @Published var userRole: String? = nil
    @Published var userEmail: String? = nil
    @Published var userName: String? = nil
    @Published var userPhone: String? = nil
    @Published var isDarkMode = false
    
    private let tokenKey = "auth_token"
    private let roleKey = "user_role"
    private let emailKey = "user_email"
    private let nameKey = "user_name"
    private let phoneKey = "user_phone"
    private let darkModeKey = "dark_mode"
    
    init() {
        loadAuthState()
        loadDarkMode()
    }
    
    var token: String? {
        UserDefaults.standard.string(forKey: tokenKey)
    }
    
    func setAuth(token: String, role: String, email: String? = nil, name: String? = nil, phone: String? = nil) {
        UserDefaults.standard.set(token, forKey: tokenKey)
        UserDefaults.standard.set(role, forKey: roleKey)
        if let email = email {
            UserDefaults.standard.set(email, forKey: emailKey)
        }
        if let name = name {
            UserDefaults.standard.set(name, forKey: nameKey)
        }
        if let phone = phone {
            UserDefaults.standard.set(phone, forKey: phoneKey)
        }
        
        DispatchQueue.main.async {
            self.isAuthenticated = true
            self.userRole = role
            self.userEmail = email
            self.userName = name
            self.userPhone = phone
        }
    }
    
    func clearAuth() {
        UserDefaults.standard.removeObject(forKey: tokenKey)
        UserDefaults.standard.removeObject(forKey: roleKey)
        UserDefaults.standard.removeObject(forKey: emailKey)
        UserDefaults.standard.removeObject(forKey: nameKey)
        UserDefaults.standard.removeObject(forKey: phoneKey)
        
        DispatchQueue.main.async {
            self.isAuthenticated = false
            self.userRole = nil
            self.userEmail = nil
            self.userName = nil
            self.userPhone = nil
        }
    }
    
    private func loadAuthState() {
        if let token = UserDefaults.standard.string(forKey: tokenKey),
           let role = UserDefaults.standard.string(forKey: roleKey) {
            isAuthenticated = true
            userRole = role
            userEmail = UserDefaults.standard.string(forKey: emailKey)
            userName = UserDefaults.standard.string(forKey: nameKey)
            userPhone = UserDefaults.standard.string(forKey: phoneKey)
        }
    }
    
    func toggleDarkMode() {
        isDarkMode.toggle()
        UserDefaults.standard.set(isDarkMode, forKey: darkModeKey)
    }
    
    private func loadDarkMode() {
        isDarkMode = UserDefaults.standard.bool(forKey: darkModeKey)
    }
}



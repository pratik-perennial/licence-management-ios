//
//  UserProfileView.swift
//  LicenseManagement
//
//  Created on iOS
//

import SwiftUI

struct UserProfileView: View {
    @EnvironmentObject var authManager: AuthenticationManager
    @Environment(\.dismiss) var dismiss
    @State private var showLogoutAlert = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Profile Header
                    VStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [Color.blue, Color.purple],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 100, height: 100)
                            
                            if let name = authManager.userName, !name.isEmpty {
                                Text(String(name.prefix(1)).uppercased())
                                    .font(.system(size: 40, weight: .bold))
                                    .foregroundColor(.white)
                            } else {
                                Image(systemName: "person.fill")
                                    .font(.system(size: 40))
                                    .foregroundColor(.white)
                            }
                        }
                        
                        VStack(spacing: 4) {
                            Text(authManager.userName ?? "User")
                                .font(.title2)
                                .fontWeight(.bold)
                            
                            Text(authManager.userEmail ?? "")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            
                            if let role = authManager.userRole {
                                Text(role.capitalized)
                                    .font(.caption)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 4)
                                    .background(
                                        role == "admin" ? Color.blue.opacity(0.2) : Color.green.opacity(0.2)
                                    )
                                    .foregroundColor(
                                        role == "admin" ? Color.blue : Color.green
                                    )
                                    .cornerRadius(8)
                                    .padding(.top, 4)
                            }
                        }
                    }
                    .padding(.top, 20)
                    
                    // Profile Information Section
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Profile Information")
                            .font(.headline)
                            .foregroundColor(.secondary)
                            .padding(.horizontal)
                        
                        VStack(spacing: 0) {
                            ProfileInfoRow(
                                icon: "person.fill",
                                title: "Name",
                                value: authManager.userName ?? "Not available"
                            )
                            
                            Divider()
                                .padding(.leading, 60)
                            
                            ProfileInfoRow(
                                icon: "envelope.fill",
                                title: "Email",
                                value: authManager.userEmail ?? "Not available"
                            )
                            
                            if let phone = authManager.userPhone, !phone.isEmpty {
                                Divider()
                                    .padding(.leading, 60)
                                
                                ProfileInfoRow(
                                    icon: "phone.fill",
                                    title: "Phone",
                                    value: phone
                                )
                            }
                            
                            Divider()
                                .padding(.leading, 60)
                            
                            ProfileInfoRow(
                                icon: "person.badge.key.fill",
                                title: "Role",
                                value: (authManager.userRole ?? "Unknown").capitalized
                            )
                        }
                        .background(Color(.systemBackground))
                        .cornerRadius(16)
                        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
                        .padding(.horizontal)
                    }
                    
                    // Settings Section
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Settings")
                            .font(.headline)
                            .foregroundColor(.secondary)
                            .padding(.horizontal)
                        
                        VStack(spacing: 0) {
                            Button(action: {
                                authManager.toggleDarkMode()
                            }) {
                                HStack {
                                    Image(systemName: authManager.isDarkMode ? "sun.max.fill" : "moon.fill")
                                        .foregroundColor(.blue)
                                        .frame(width: 30)
                                    Text(authManager.isDarkMode ? "Light Mode" : "Dark Mode")
                                        .foregroundColor(.primary)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                .padding()
                            }
                        }
                        .background(Color(.systemBackground))
                        .cornerRadius(16)
                        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
                        .padding(.horizontal)
                    }
                    
                    // Logout Button
                    Button(action: {
                        showLogoutAlert = true
                    }) {
                        HStack {
                            Spacer()
                            Image(systemName: "arrow.right.square.fill")
                            Text("Logout")
                                .fontWeight(.semibold)
                            Spacer()
                        }
                        .foregroundColor(.white)
                        .padding()
                        .background(Color.red)
                        .cornerRadius(12)
                    }
                    .padding(.horizontal)
                    .padding(.top, 8)
                    
                    Spacer()
                        .frame(height: 20)
                }
            }
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .alert("Logout", isPresented: $showLogoutAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Logout", role: .destructive) {
                    authManager.clearAuth()
                }
            } message: {
                Text("Are you sure you want to logout?")
            }
        }
    }
}

struct ProfileInfoRow: View {
    let icon: String
    let title: String
    let value: String
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .foregroundColor(.blue)
                .frame(width: 30)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(value)
                    .font(.body)
                    .foregroundColor(.primary)
            }
            
            Spacer()
        }
        .padding()
    }
}


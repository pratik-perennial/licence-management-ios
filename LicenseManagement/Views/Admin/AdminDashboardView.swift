//
//  AdminDashboardView.swift
//  LicenseManagement
//
//  Created on iOS
//

import SwiftUI

struct AdminDashboardView: View {
    @EnvironmentObject var authManager: AuthenticationManager
    @State private var dashboard: DashboardResponse?
    @State private var isLoading = true
    @State private var errorMessage = ""
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Header
                    HStack {
                        VStack(alignment: .leading) {
                            Text("Admin Dashboard")
                                .font(.largeTitle)
                                .fontWeight(.bold)
                            Text("Overview of your license management system")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                        Button(action: loadDashboard) {
                            Image(systemName: "arrow.clockwise")
                                .font(.title3)
                                .foregroundColor(.blue)
                        }
                        .disabled(isLoading)
                    }
                    .padding()
                    
                    if isLoading {
                        ProgressView()
                            .frame(maxWidth: .infinity, minHeight: 200)
                    } else if let error = errorMessage.isEmpty ? nil : errorMessage {
                        ErrorView(message: error, retry: loadDashboard)
                    } else if let dashboard = dashboard {
                        // Stats Grid
                        LazyVGrid(columns: [
                            GridItem(.flexible()),
                            GridItem(.flexible())
                        ], spacing: 16) {
                            StatCard(
                                title: "Total Customers",
                                value: "\(dashboard.data.total_customers)",
                                subtitle: "Active users",
                                icon: "person.2.fill",
                                color: .blue
                            )
                            
                            StatCard(
                                title: "Active Subscriptions",
                                value: "\(dashboard.data.active_subscriptions)",
                                subtitle: "Currently active",
                                icon: "checkmark.circle.fill",
                                color: .green
                            )
                            
                            StatCard(
                                title: "Pending Requests",
                                value: "\(dashboard.data.pending_requests)",
                                subtitle: "Awaiting approval",
                                icon: "clock.fill",
                                color: .orange
                            )
                            
                            StatCard(
                                title: "Total Revenue",
                                value: String(format: "$%.2f", dashboard.data.total_revenue),
                                subtitle: "All time",
                                icon: "dollarsign.circle.fill",
                                color: .purple
                            )
                        }
                        .padding(.horizontal)
                        
                        // Recent Activities
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Recent Activities")
                                .font(.title2)
                                .fontWeight(.bold)
                                .padding(.horizontal)
                            
                            if dashboard.data.recent_activities.isEmpty {
                                VStack(spacing: 12) {
                                    Image(systemName: "doc.text")
                                        .font(.system(size: 48))
                                        .foregroundColor(.secondary)
                                    Text("No recent activities")
                                        .foregroundColor(.secondary)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 40)
                            } else {
                                ForEach(Array(dashboard.data.recent_activities.enumerated()), id: \.offset) { index, activity in
                                    ActivityRow(activity: activity)
                                }
                            }
                        }
                        .padding(.top)
                    }
                }
            }
            .navigationBarHidden(true)
            .onAppear {
                loadDashboard()
            }
        }
    }
    
    private func loadDashboard() {
        guard let token = authManager.token else { return }
        
        isLoading = true
        errorMessage = ""
        
        Task {
            do {
                let response = try await APIService.shared.getDashboard(token: token)
                await MainActor.run {
                    dashboard = response
                    isLoading = false
                }
            } catch {
                await MainActor.run {
                    if let apiError = error as? APIError {
                        errorMessage = apiError.errorDescription ?? "Failed to load dashboard"
                    } else {
                        errorMessage = error.localizedDescription
                    }
                    isLoading = false
                }
            }
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let subtitle: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(value)
                        .font(.title)
                        .fontWeight(.bold)
                    Text(subtitle)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                Spacer()
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [color, color.opacity(0.7)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 50, height: 50)
                    Image(systemName: icon)
                        .font(.title3)
                        .foregroundColor(.white)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
    }
}

struct ActivityRow: View {
    let activity: ActivityItem
    
    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.blue, Color.purple],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 40, height: 40)
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.white)
                    .font(.caption)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text("\(activity.customer) \(formatActivityType(activity.type)) \(activity.pack)")
                    .font(.subheadline)
                Text(formatDate(activity.timestamp))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .padding(.horizontal)
    }
    
    private func formatActivityType(_ type: String) -> String {
        let types: [String: String] = [
            "subscription_requested": "requested",
            "subscription_approved": "approved",
            "subscription_activated": "activated",
            "subscription_deactivated": "deactivated",
            "subscription_expired": "expired"
        ]
        return types[type] ?? type
    }
    
    private func formatDate(_ dateString: String) -> String {
        let formatter = ISO8601DateFormatter()
        if let date = formatter.date(from: dateString) {
            let displayFormatter = DateFormatter()
            displayFormatter.dateStyle = .short
            displayFormatter.timeStyle = .short
            return displayFormatter.string(from: date)
        }
        return dateString
    }
}

struct ErrorView: View {
    let message: String
    let retry: () -> Void
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 48))
                .foregroundColor(.red)
            Text(message)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            Button("Retry", action: retry)
                .buttonStyle(.borderedProminent)
        }
        .padding()
        .frame(maxWidth: .infinity)
    }
}



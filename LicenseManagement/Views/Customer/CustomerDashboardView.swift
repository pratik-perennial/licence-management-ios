//
//  CustomerDashboardView.swift
//  LicenseManagement
//
//  Created on iOS
//

import SwiftUI

struct CustomerDashboardView: View {
    @EnvironmentObject var authManager: AuthenticationManager
    @Binding var selectedTab: CustomerTab
    @State private var subscription: CustomerSubscriptionResponse?
    @State private var isLoading = true
    @State private var errorMessage = ""
    @State private var deactivating = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Header
                    HStack {
                        VStack(alignment: .leading) {
                            Text("My Subscription")
                                .font(.largeTitle)
                                .fontWeight(.bold)
                            Text("Manage your subscription details")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                        Button(action: loadSubscription) {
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
                        ErrorView(message: error, retry: loadSubscription)
                    } else if let subscription = subscription {
                        // Subscription Card
                        VStack(alignment: .leading, spacing: 16) {
                            HStack {
                                ZStack {
                                    Circle()
                                        .fill(
                                            LinearGradient(
                                                colors: [Color.purple, Color.pink],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                        .frame(width: 60, height: 60)
                                    Image(systemName: "checkmark.shield.fill")
                                        .font(.title2)
                                        .foregroundColor(.white)
                                }
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(subscription.subscription.pack.name)
                                        .font(.title2)
                                        .fontWeight(.bold)
                                    Text("SKU: \(subscription.subscription.pack.sku)")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                
                                Spacer()
                                
                                StatusBadge(status: subscription.subscription.status)
                            }
                            
                            Divider()
                            
                            // Details Grid
                            LazyVGrid(columns: [
                                GridItem(.flexible()),
                                GridItem(.flexible())
                            ], spacing: 16) {
                                DetailCard(title: "Price", value: String(format: "$%.2f", subscription.subscription.pack.price))
                                DetailCard(title: "Validity", value: "\(subscription.subscription.pack.validity_months) months")
                                
                                if let assignedAt = subscription.subscription.assigned_at {
                                    DetailCard(title: "Assigned At", value: formatDate(assignedAt))
                                }
                                
                                if let expiresAt = subscription.subscription.expires_at {
                                    DetailCard(title: "Expires At", value: formatDate(expiresAt))
                                }
                            }
                            
                            Divider()
                            
                            // Status and Actions
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Status")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                    Text(subscription.subscription.is_valid ? "Valid" : "Invalid")
                                        .font(.headline)
                                        .foregroundColor(subscription.subscription.is_valid ? .green : .red)
                                }
                                
                                Spacer()
                                
                                if subscription.subscription.status == .active {
                                    Button(action: handleDeactivate) {
                                        HStack {
                                            if deactivating {
                                                ProgressView()
                                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                            } else {
                                                Image(systemName: "xmark.circle")
                                                Text("Deactivate")
                                            }
                                        }
                                        .padding(.horizontal, 20)
                                        .padding(.vertical, 12)
                                        .background(Color.red)
                                        .foregroundColor(.white)
                                        .font(.headline)
                                        .cornerRadius(12)
                                    }
                                    .disabled(deactivating)
                                }
                            }
                        }
                        .padding()
                        .background(Color(.systemBackground))
                        .cornerRadius(16)
                        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
                        .padding(.horizontal)
                        
                        // Approved Status Message
                        if subscription.subscription.status == .approved {
                            HStack {
                                Image(systemName: "info.circle.fill")
                                    .foregroundColor(.blue)
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Subscription Approved")
                                        .font(.headline)
                                    Text("Your subscription has been approved and will be activated soon.")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                Spacer()
                            }
                            .padding()
                            .background(Color.blue.opacity(0.1))
                            .cornerRadius(12)
                            .padding(.horizontal)
                        }
                    } else {
                        // No Subscription State
                        VStack(spacing: 16) {
                            ZStack {
                                Circle()
                                    .fill(
                                        LinearGradient(
                                            colors: [Color.purple, Color.pink],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .frame(width: 80, height: 80)
                                Image(systemName: "plus.circle.fill")
                                    .font(.system(size: 40))
                                    .foregroundColor(.white)
                            }
                            
                            Text("No Active Subscription")
                                .font(.title2)
                                .fontWeight(.bold)
                            Text("You don't have an active subscription yet.")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                            
                            Button(action: {
                                selectedTab = .request
                            }) {
                                Text("Request a Subscription")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                    .padding()
                                    .frame(maxWidth: .infinity)
                                    .background(Color.blue)
                                    .cornerRadius(12)
                            }
                            .padding(.horizontal)
                        }
                        .padding(.vertical, 40)
                    }
                }
            }
            .navigationBarHidden(true)
            .onAppear {
                loadSubscription()
            }
        }
    }
    
    private func loadSubscription() {
        guard let token = authManager.token else { return }
        
        isLoading = true
        errorMessage = ""
        
        Task {
            do {
                let response = try await APIService.shared.getCurrentSubscription(token: token)
                await MainActor.run {
                    subscription = response
                    isLoading = false
                }
            } catch {
                await MainActor.run {
                    if let apiError = error as? APIError {
                        if case .serverError(let message) = apiError, message.contains("404") {
                            subscription = nil
                        } else {
                            errorMessage = apiError.errorDescription ?? "Failed to load subscription"
                        }
                    } else {
                        errorMessage = error.localizedDescription
                    }
                    isLoading = false
                }
            }
        }
    }
    
    private func handleDeactivate() {
        guard let token = authManager.token else { return }
        
        deactivating = true
        
        Task {
            do {
                _ = try await APIService.shared.deactivateSubscription(token: token)
                await MainActor.run {
                    deactivating = false
                    loadSubscription()
                }
            } catch {
                await MainActor.run {
                    if let apiError = error as? APIError {
                        errorMessage = apiError.errorDescription ?? "Failed to deactivate subscription"
                    } else {
                        errorMessage = error.localizedDescription
                    }
                    deactivating = false
                }
            }
        }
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

struct DetailCard: View {
    let title: String
    let value: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            Text(value)
                .font(.headline)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}


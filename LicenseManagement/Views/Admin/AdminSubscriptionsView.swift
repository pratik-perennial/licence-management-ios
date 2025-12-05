//
//  AdminSubscriptionsView.swift
//  LicenseManagement
//
//  Created on iOS
//

import SwiftUI

struct AdminSubscriptionsView: View {
    @EnvironmentObject var authManager: AuthenticationManager
    @State private var subscriptions: PaginatedResponse<Subscription>?
    @State private var isLoading = true
    @State private var errorMessage = ""
    @State private var currentPage = 1
    @State private var selectedStatus: String? = nil
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header
                HStack {
                    VStack(alignment: .leading) {
                        Text("Subscriptions")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        Text("Manage customer subscriptions")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                }
                .padding()
                
                // Status Filter
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        FilterButton(title: "All", isSelected: selectedStatus == nil) {
                            selectedStatus = nil
                            loadSubscriptions()
                        }
                        FilterButton(title: "Requested", isSelected: selectedStatus == "requested") {
                            selectedStatus = "requested"
                            loadSubscriptions()
                        }
                        FilterButton(title: "Approved", isSelected: selectedStatus == "approved") {
                            selectedStatus = "approved"
                            loadSubscriptions()
                        }
                        FilterButton(title: "Active", isSelected: selectedStatus == "active") {
                            selectedStatus = "active"
                            loadSubscriptions()
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical, 8)
                
                if isLoading {
                    Spacer()
                    ProgressView()
                    Spacer()
                } else if let error = errorMessage.isEmpty ? nil : errorMessage {
                    Spacer()
                    ErrorView(message: error, retry: loadSubscriptions)
                    Spacer()
                } else if let subscriptions = subscriptions {
                    if subscriptions.data.isEmpty {
                        Spacer()
                        VStack(spacing: 12) {
                            Image(systemName: "doc.text")
                                .font(.system(size: 48))
                                .foregroundColor(.secondary)
                            Text("No subscriptions found")
                                .font(.headline)
                        }
                        Spacer()
                    } else {
                        List {
                            ForEach(subscriptions.data) { subscription in
                                SubscriptionRow(subscription: subscription) {
                                    approveSubscription(subscription)
                                }
                            }
                            
                            // Pagination
                            if subscriptions.pagination.total > subscriptions.pagination.limit {
                                HStack {
                                    Button("Previous") {
                                        if currentPage > 1 {
                                            currentPage -= 1
                                            loadSubscriptions()
                                        }
                                    }
                                    .disabled(currentPage == 1)
                                    
                                    Spacer()
                                    
                                    Text("Page \(currentPage)")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                    
                                    Spacer()
                                    
                                    Button("Next") {
                                        if currentPage * subscriptions.pagination.limit < subscriptions.pagination.total {
                                            currentPage += 1
                                            loadSubscriptions()
                                        }
                                    }
                                    .disabled(currentPage * subscriptions.pagination.limit >= subscriptions.pagination.total)
                                }
                                .padding()
                            }
                        }
                        .listStyle(.plain)
                    }
                }
            }
            .navigationBarHidden(true)
            .onAppear {
                loadSubscriptions()
            }
        }
    }
    
    private func loadSubscriptions() {
        guard let token = authManager.token else { return }
        
        isLoading = true
        errorMessage = ""
        
        Task {
            do {
                let response = try await APIService.shared.listSubscriptions(
                    page: currentPage,
                    limit: 10,
                    status: selectedStatus,
                    token: token
                )
                await MainActor.run {
                    subscriptions = response
                    isLoading = false
                }
            } catch {
                await MainActor.run {
                    if let apiError = error as? APIError {
                        errorMessage = apiError.errorDescription ?? "Failed to load subscriptions"
                    } else {
                        errorMessage = error.localizedDescription
                    }
                    isLoading = false
                }
            }
        }
    }
    
    private func approveSubscription(_ subscription: Subscription) {
        guard let token = authManager.token else { return }
        
        Task {
            do {
                _ = try await APIService.shared.approveSubscription(id: subscription.id, token: token)
                await MainActor.run {
                    loadSubscriptions()
                }
            } catch {
                await MainActor.run {
                    if let apiError = error as? APIError {
                        errorMessage = apiError.errorDescription ?? "Failed to approve subscription"
                    } else {
                        errorMessage = error.localizedDescription
                    }
                }
            }
        }
    }
}

struct FilterButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .fontWeight(isSelected ? .semibold : .regular)
                .foregroundColor(isSelected ? .white : .primary)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? Color.blue : Color(.systemGray6))
                .cornerRadius(20)
        }
    }
}

struct SubscriptionRow: View {
    let subscription: Subscription
    let onApprove: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(subscription.pack_name)
                        .font(.headline)
                    Text("SKU: \(subscription.pack_sku)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("Customer ID: \(subscription.customer_id)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
                StatusBadge(status: subscription.status)
            }
            
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(String(format: "$%.2f", subscription.price))
                        .font(.title3)
                        .fontWeight(.bold)
                    Text("\(subscription.validity_months) months")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
                if subscription.status == .requested {
                    Button("Approve") {
                        onApprove()
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
        }
        .padding(.vertical, 8)
    }
}

struct StatusBadge: View {
    let status: SubscriptionStatus
    
    var body: some View {
        Text(status.rawValue.capitalized)
            .font(.caption)
            .fontWeight(.semibold)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(backgroundColor)
            .foregroundColor(foregroundColor)
            .cornerRadius(12)
    }
    
    private var backgroundColor: Color {
        switch status {
        case .active: return .green.opacity(0.2)
        case .approved: return .blue.opacity(0.2)
        case .requested: return .orange.opacity(0.2)
        case .inactive, .expired: return .gray.opacity(0.2)
        }
    }
    
    private var foregroundColor: Color {
        switch status {
        case .active: return .green
        case .approved: return .blue
        case .requested: return .orange
        case .inactive, .expired: return .gray
        }
    }
}



//
//  CustomerHistoryView.swift
//  LicenseManagement
//
//  Created on iOS
//

import SwiftUI

struct CustomerHistoryView: View {
    @EnvironmentObject var authManager: AuthenticationManager
    @State private var history: PaginatedResponse<SubscriptionHistoryItem>?
    @State private var isLoading = true
    @State private var errorMessage = ""
    @State private var currentPage = 1
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header
                HStack {
                    VStack(alignment: .leading) {
                        Text("Subscription History")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        Text("View your subscription history")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                }
                .padding()
                
                if isLoading {
                    Spacer()
                    ProgressView()
                    Spacer()
                } else if !errorMessage.isEmpty {
                    // Show error placeholder when API fails or there's an error
                    Spacer()
                    ErrorView(message: errorMessage, retry: loadHistory)
                    Spacer()
                } else if let history = history {
                    if history.data.isEmpty {
                        // Show placeholder when data is missing/empty
                        Spacer()
                        VStack(spacing: 16) {
                            Image(systemName: "clock.badge.questionmark")
                                .font(.system(size: 64))
                                .foregroundColor(.secondary)
                            Text("No History Found")
                                .font(.title2)
                                .fontWeight(.semibold)
                            Text("You don't have any subscription history yet.")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal)
                        }
                        .padding(.vertical, 60)
                        Spacer()
                    } else {
                        List {
                            ForEach(history.data) { item in
                                HistoryRow(item: item)
                            }
                            
                            // Pagination
                            if history.pagination.total > history.pagination.limit {
                                HStack {
                                    Button("Previous") {
                                        if currentPage > 1 {
                                            currentPage -= 1
                                            loadHistory()
                                        }
                                    }
                                    .disabled(currentPage == 1)
                                    
                                    Spacer()
                                    
                                    Text("Page \(currentPage)")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                    
                                    Spacer()
                                    
                                    Button("Next") {
                                        if currentPage * history.pagination.limit < history.pagination.total {
                                            currentPage += 1
                                            loadHistory()
                                        }
                                    }
                                    .disabled(currentPage * history.pagination.limit >= history.pagination.total)
                                }
                                .padding()
                            }
                        }
                        .listStyle(.plain)
                    }
                } else {
                    // Show placeholder when data is nil (shouldn't happen normally, but handle it)
                    Spacer()
                    VStack(spacing: 16) {
                        Image(systemName: "exclamationmark.circle")
                            .font(.system(size: 64))
                            .foregroundColor(.orange)
                        Text("Unable to Load History")
                            .font(.title2)
                            .fontWeight(.semibold)
                        Text("We couldn't load your subscription history. Please try again.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                        Button("Retry", action: loadHistory)
                            .buttonStyle(.borderedProminent)
                            .padding(.top, 8)
                    }
                    .padding(.vertical, 60)
                    Spacer()
                }
            }
            .navigationBarHidden(true)
            .onAppear {
                if history == nil && !isLoading {
                    loadHistory()
                }
            }
        }
    }
    
    private func loadHistory() {
        guard let token = authManager.token else {
            errorMessage = "Authentication required. Please log in again."
            isLoading = false
            return
        }
        
        isLoading = true
        errorMessage = ""
        
        Task {
            do {
                let response = try await APIService.shared.getSubscriptionHistory(
                    page: currentPage,
                    limit: 10,
                    token: token
                )
                await MainActor.run {
                    history = response
                    isLoading = false
                    errorMessage = ""
                }
            } catch {
                await MainActor.run {
                    isLoading = false
                    if let apiError = error as? APIError {
                        switch apiError {
                        case .unauthorized:
                            errorMessage = "Your session has expired. Please log in again."
                        case .invalidURL:
                            errorMessage = "Invalid server configuration. Please contact support."
                        case .invalidResponse:
                            errorMessage = "Received an invalid response from the server. Please try again."
                        case .decodingError(let message):
                            errorMessage = "Failed to process server response. Please try again."
                        case .serverError(let message):
                            errorMessage = message.isEmpty ? "Server error occurred. Please try again later." : message
                        }
                    } else {
                        // Handle network errors
                        let nsError = error as NSError
                        if nsError.domain == NSURLErrorDomain {
                            switch nsError.code {
                            case NSURLErrorNotConnectedToInternet:
                                errorMessage = "No internet connection. Please check your network and try again."
                            case NSURLErrorTimedOut:
                                errorMessage = "Request timed out. Please try again."
                            case NSURLErrorCannotFindHost, NSURLErrorCannotConnectToHost:
                                errorMessage = "Cannot connect to server. Please check your connection and try again."
                            default:
                                errorMessage = "Network error occurred. Please try again."
                            }
                        } else {
                            errorMessage = error.localizedDescription.isEmpty ? "An unexpected error occurred. Please try again." : error.localizedDescription
                        }
                    }
                }
            }
        }
    }
}

struct HistoryRow: View {
    let item: SubscriptionHistoryItem
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(item.pack_name)
                    .font(.headline)
                Spacer()
                StatusBadge(status: item.status)
            }
            
            if let assignedAt = item.assigned_at {
                Text("Assigned: \(formatDate(assignedAt))")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            if let expiresAt = item.expires_at {
                Text("Expires: \(formatDate(expiresAt))")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 8)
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



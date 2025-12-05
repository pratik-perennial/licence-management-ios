//
//  CustomerRequestView.swift
//  LicenseManagement
//
//  Created on iOS
//

import SwiftUI

struct CustomerRequestView: View {
    @EnvironmentObject var authManager: AuthenticationManager
    @State private var packs: PaginatedResponse<SubscriptionPack>?
    @State private var isLoading = true
    @State private var errorMessage = ""
    @State private var requesting = false
    @State private var selectedPack: SubscriptionPack?
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Header
                    HStack {
                        VStack(alignment: .leading) {
                            Text("Request Subscription")
                                .font(.largeTitle)
                                .fontWeight(.bold)
                            Text("Select a subscription pack")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                        Button(action: loadPacks) {
                            Image(systemName: "arrow.clockwise")
                                .font(.title3)
                                .foregroundColor(.blue)
                        }
                        .disabled(isLoading)
                    }
                    .padding()
                    
                    if isLoading {
                        Spacer()
                        ProgressView()
                            .frame(maxWidth: .infinity, minHeight: 200)
                        Spacer()
                    } else if !errorMessage.isEmpty {
                        // Show error placeholder when API fails or there's an error
                        Spacer()
                        ErrorView(message: errorMessage, retry: loadPacks)
                        Spacer()
                    } else if let packs = packs {
                        if packs.data.isEmpty {
                            // Show placeholder when data is missing/empty
                            Spacer()
                            VStack(spacing: 16) {
                                Image(systemName: "cube.box")
                                    .font(.system(size: 64))
                                    .foregroundColor(.secondary)
                                Text("No Packs Available")
                                    .font(.title2)
                                    .fontWeight(.semibold)
                                Text("There are no subscription packs available at the moment.")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal)
                            }
                            .padding(.vertical, 60)
                            Spacer()
                        } else {
                            ForEach(packs.data) { pack in
                                PackCard(pack: pack) {
                                    requestSubscription(pack)
                                }
                            }
                            .padding(.horizontal)
                        }
                    } else {
                        // Show placeholder when data is nil (shouldn't happen normally, but handle it)
                        Spacer()
                        VStack(spacing: 16) {
                            Image(systemName: "exclamationmark.circle")
                                .font(.system(size: 64))
                                .foregroundColor(.orange)
                            Text("Unable to Load Data")
                                .font(.title2)
                                .fontWeight(.semibold)
                            Text("We couldn't load the subscription packs. Please try again.")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal)
                            Button("Retry", action: loadPacks)
                                .buttonStyle(.borderedProminent)
                                .padding(.top, 8)
                        }
                        .padding(.vertical, 60)
                        Spacer()
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                if packs == nil && !isLoading {
                    loadPacks()
                }
            }
        }
    }
    
    private func loadPacks() {
        guard let token = authManager.token else {
            errorMessage = "Authentication required. Please log in again."
            isLoading = false
            return
        }
        
        isLoading = true
        errorMessage = ""
        
        Task {
            do {
                print("📦 Loading available packs...")
                print("🔗 Endpoint: /api/v1/customer/subscription-packs")
                let response = try await APIService.shared.listAvailablePacks(page: 1, limit: 100, token: token)
                print("✅ Received \(response.data.count) packs")
                print("📊 Pagination: page \(response.pagination.page), total: \(response.pagination.total)")
                
                if response.data.isEmpty {
                    print("⚠️ No packs in response - data array is empty")
                } else {
                    print("📦 Packs received:")
                    for pack in response.data {
                        print("   - \(pack.name) (SKU: \(pack.sku))")
                    }
                }
                
                await MainActor.run {
                    packs = response
                    isLoading = false
                    errorMessage = ""
                }
            } catch {
                print("❌ Error loading packs: \(error)")
                if let urlError = error as? URLError {
                    print("🌐 URL Error: \(urlError.localizedDescription)")
                    print("   Code: \(urlError.code.rawValue)")
                }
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
    
    private func requestSubscription(_ pack: SubscriptionPack) {
        guard let token = authManager.token else { return }
        
        requesting = true
        selectedPack = pack
        
        Task {
            do {
                _ = try await APIService.shared.requestSubscription(sku: pack.sku, token: token)
                await MainActor.run {
                    requesting = false
                    selectedPack = nil
                    errorMessage = ""
                    // Show success message or navigate
                }
            } catch {
                await MainActor.run {
                    if let apiError = error as? APIError {
                        errorMessage = apiError.errorDescription ?? "Failed to request subscription"
                    } else {
                        errorMessage = error.localizedDescription
                    }
                    requesting = false
                    selectedPack = nil
                }
            }
        }
    }
}

struct PackCard: View {
    let pack: SubscriptionPack
    let onRequest: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(pack.name)
                        .font(.title2)
                        .fontWeight(.bold)
                    Text("SKU: \(pack.sku)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    if let description = pack.description {
                        Text(description)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .lineLimit(3)
                    }
                }
                Spacer()
            }
            
            Divider()
            
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(String(format: "$%.2f", pack.price))
                        .font(.title)
                        .fontWeight(.bold)
                    Text("\(pack.validity_months) months validity")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
                Button(action: onRequest) {
                    Text("Request")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 12)
                        .background(Color.blue)
                        .cornerRadius(12)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
    }
}



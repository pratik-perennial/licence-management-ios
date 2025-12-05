//
//  AdminPacksView.swift
//  LicenseManagement
//
//  Created on iOS
//

import SwiftUI

struct AdminPacksView: View {
    @EnvironmentObject var authManager: AuthenticationManager
    @State private var packs: PaginatedResponse<SubscriptionPack>?
    @State private var isLoading = true
    @State private var errorMessage = ""
    @State private var currentPage = 1
    @State private var showCreateModal = false
    @State private var editingPack: SubscriptionPack?
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header
                HStack {
                    VStack(alignment: .leading) {
                        Text("Subscription Packs")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        Text("Manage subscription packages")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    Button(action: { showCreateModal = true }) {
                        Image(systemName: "plus")
                            .font(.title3)
                            .foregroundColor(.white)
                            .padding(12)
                            .background(Color.blue)
                            .cornerRadius(10)
                    }
                }
                .padding()
                
                if isLoading {
                    Spacer()
                    ProgressView()
                    Spacer()
                } else if let error = errorMessage.isEmpty ? nil : errorMessage {
                    Spacer()
                    ErrorView(message: error, retry: loadPacks)
                    Spacer()
                } else if let packs = packs {
                    if packs.data.isEmpty {
                        Spacer()
                        VStack(spacing: 12) {
                            Image(systemName: "cube.box")
                                .font(.system(size: 48))
                                .foregroundColor(.secondary)
                            Text("No packs found")
                                .font(.headline)
                            Button("Create Pack") {
                                showCreateModal = true
                            }
                            .buttonStyle(.borderedProminent)
                        }
                        Spacer()
                    } else {
                        List {
                            ForEach(packs.data) { pack in
                                PackRow(pack: pack) {
                                    editingPack = pack
                                } onDelete: {
                                    deletePack(pack)
                                }
                            }
                            
                            // Pagination
                            if packs.pagination.total > packs.pagination.limit {
                                HStack {
                                    Button("Previous") {
                                        if currentPage > 1 {
                                            currentPage -= 1
                                            loadPacks()
                                        }
                                    }
                                    .disabled(currentPage == 1)
                                    
                                    Spacer()
                                    
                                    Text("Page \(currentPage)")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                    
                                    Spacer()
                                    
                                    Button("Next") {
                                        if currentPage * packs.pagination.limit < packs.pagination.total {
                                            currentPage += 1
                                            loadPacks()
                                        }
                                    }
                                    .disabled(currentPage * packs.pagination.limit >= packs.pagination.total)
                                }
                                .padding()
                            }
                        }
                        .listStyle(.plain)
                    }
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showCreateModal) {
                PackFormView(pack: editingPack) {
                    editingPack = nil
                    showCreateModal = false
                    loadPacks()
                }
            }
            .onChange(of: editingPack?.id) { _ in
                showCreateModal = editingPack != nil
            }
            .onAppear {
                loadPacks()
            }
        }
    }
    
    private func loadPacks() {
        guard let token = authManager.token else { return }
        
        isLoading = true
        errorMessage = ""
        
        Task {
            do {
                let response = try await APIService.shared.listPacks(
                    page: currentPage,
                    limit: 10,
                    token: token
                )
                await MainActor.run {
                    packs = response
                    isLoading = false
                }
            } catch {
                await MainActor.run {
                    if let apiError = error as? APIError {
                        errorMessage = apiError.errorDescription ?? "Failed to load packs"
                    } else {
                        errorMessage = error.localizedDescription
                    }
                    isLoading = false
                }
            }
        }
    }
    
    private func deletePack(_ pack: SubscriptionPack) {
        guard let token = authManager.token else { return }
        
        Task {
            do {
                _ = try await APIService.shared.deletePack(id: pack.id, token: token)
                await MainActor.run {
                    loadPacks()
                }
            } catch {
                await MainActor.run {
                    if let apiError = error as? APIError {
                        errorMessage = apiError.errorDescription ?? "Failed to delete pack"
                    } else {
                        errorMessage = error.localizedDescription
                    }
                }
            }
        }
    }
}

struct PackRow: View {
    let pack: SubscriptionPack
    let onEdit: () -> Void
    let onDelete: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(pack.name)
                        .font(.headline)
                    Text("SKU: \(pack.sku)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    if let description = pack.description {
                        Text(description)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .lineLimit(2)
                    }
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 4) {
                    Text(String(format: "$%.2f", pack.price))
                        .font(.title2)
                        .fontWeight(.bold)
                    Text("\(pack.validity_months) months")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            HStack {
                Spacer()
                Button(action: onEdit) {
                    Image(systemName: "pencil")
                        .foregroundColor(.blue)
                }
                Button(action: onDelete) {
                    Image(systemName: "trash")
                        .foregroundColor(.red)
                }
            }
        }
        .padding(.vertical, 8)
    }
}

struct PackFormView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var authManager: AuthenticationManager
    let pack: SubscriptionPack?
    let onSave: () -> Void
    
    @State private var name = ""
    @State private var description = ""
    @State private var sku = ""
    @State private var price = ""
    @State private var validityMonths = ""
    @State private var isLoading = false
    @State private var errorMessage = ""
    
    var body: some View {
        NavigationView {
            Form {
                Section("Pack Information") {
                    TextField("Name", text: $name)
                    TextField("Description", text: $description, axis: .vertical)
                        .lineLimit(3...6)
                    TextField("SKU", text: $sku)
                        .disabled(pack != nil)
                        .autocapitalization(.none)
                    TextField("Price", text: $price)
                        .keyboardType(.decimalPad)
                    TextField("Validity (months)", text: $validityMonths)
                        .keyboardType(.numberPad)
                }
                
                if !errorMessage.isEmpty {
                    Section {
                        Text(errorMessage)
                            .foregroundColor(.red)
                    }
                }
            }
            .navigationTitle(pack == nil ? "Create Pack" : "Edit Pack")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        savePack()
                    }
                    .disabled(isLoading || name.isEmpty || sku.isEmpty || price.isEmpty || validityMonths.isEmpty)
                }
            }
            .onAppear {
                if let pack = pack {
                    name = pack.name
                    description = pack.description ?? ""
                    sku = pack.sku
                    price = String(format: "%.2f", pack.price)
                    validityMonths = "\(pack.validity_months)"
                }
            }
        }
    }
    
    private func savePack() {
        guard let token = authManager.token,
              let priceValue = Double(price),
              let validityValue = Int(validityMonths) else {
            errorMessage = "Invalid price or validity"
            return
        }
        
        isLoading = true
        errorMessage = ""
        
        Task {
            do {
                if let pack = pack {
                    _ = try await APIService.shared.updatePack(
                        id: pack.id,
                        name: name,
                        description: description.isEmpty ? nil : description,
                        sku: nil,
                        price: priceValue,
                        validityMonths: validityValue,
                        token: token
                    )
                } else {
                    _ = try await APIService.shared.createPack(
                        name: name,
                        description: description.isEmpty ? nil : description,
                        sku: sku,
                        price: priceValue,
                        validityMonths: validityValue,
                        token: token
                    )
                }
                await MainActor.run {
                    isLoading = false
                    dismiss()
                    onSave()
                }
            } catch {
                await MainActor.run {
                    if let apiError = error as? APIError {
                        errorMessage = apiError.errorDescription ?? "Failed to save pack"
                    } else {
                        errorMessage = error.localizedDescription
                    }
                    isLoading = false
                }
            }
        }
    }
}



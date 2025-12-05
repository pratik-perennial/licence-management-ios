//
//  AdminCustomersView.swift
//  LicenseManagement
//
//  Created on iOS
//

import SwiftUI

struct AdminCustomersView: View {
    @EnvironmentObject var authManager: AuthenticationManager
    @State private var customers: PaginatedResponse<Customer>?
    @State private var isLoading = true
    @State private var errorMessage = ""
    @State private var searchText = ""
    @State private var currentPage = 1
    @State private var showCreateModal = false
    @State private var editingCustomer: Customer?
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header
                HStack {
                    VStack(alignment: .leading) {
                        Text("Customers")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        Text("Manage customer accounts")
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
                
                // Search Bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.secondary)
                    TextField("Search by name or email...", text: $searchText)
                        .textFieldStyle(.plain)
                        .onSubmit {
                            loadCustomers()
                        }
                    if !searchText.isEmpty {
                        Button(action: {
                            searchText = ""
                            loadCustomers()
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.secondary)
                        }
                    }
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
                .padding(.horizontal)
                
                if isLoading {
                    Spacer()
                    ProgressView()
                    Spacer()
                } else if let error = errorMessage.isEmpty ? nil : errorMessage {
                    Spacer()
                    ErrorView(message: error, retry: loadCustomers)
                    Spacer()
                } else if let customers = customers {
                    if customers.data.isEmpty {
                        Spacer()
                        VStack(spacing: 12) {
                            Image(systemName: "person.2")
                                .font(.system(size: 48))
                                .foregroundColor(.secondary)
                            Text("No customers found")
                                .font(.headline)
                            if searchText.isEmpty {
                                Button("Create Customer") {
                                    showCreateModal = true
                                }
                                .buttonStyle(.borderedProminent)
                            }
                        }
                        Spacer()
                    } else {
                        List {
                            ForEach(customers.data) { customer in
                                CustomerRow(customer: customer) {
                                    editingCustomer = customer
                                } onDelete: {
                                    deleteCustomer(customer)
                                }
                            }
                            
                            // Pagination
                            if customers.pagination.total > customers.pagination.limit {
                                HStack {
                                    Button("Previous") {
                                        if currentPage > 1 {
                                            currentPage -= 1
                                            loadCustomers()
                                        }
                                    }
                                    .disabled(currentPage == 1)
                                    
                                    Spacer()
                                    
                                    Text("Page \(currentPage) of \(Int(ceil(Double(customers.pagination.total) / Double(customers.pagination.limit))))")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                    
                                    Spacer()
                                    
                                    Button("Next") {
                                        if currentPage * customers.pagination.limit < customers.pagination.total {
                                            currentPage += 1
                                            loadCustomers()
                                        }
                                    }
                                    .disabled(currentPage * customers.pagination.limit >= customers.pagination.total)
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
                CustomerFormView(customer: editingCustomer) {
                    editingCustomer = nil
                    showCreateModal = false
                    loadCustomers()
                }
            }
            .onChange(of: editingCustomer?.id) { newValue in
                showCreateModal = newValue != nil
            }
            .onAppear {
                loadCustomers()
            }
        }
    }
    
    private func loadCustomers() {
        guard let token = authManager.token else { return }
        
        isLoading = true
        errorMessage = ""
        
        Task {
            do {
                let response = try await APIService.shared.listCustomers(
                    page: currentPage,
                    limit: 10,
                    search: searchText.isEmpty ? nil : searchText,
                    token: token
                )
                await MainActor.run {
                    customers = response
                    isLoading = false
                }
            } catch {
                await MainActor.run {
                    if let apiError = error as? APIError {
                        errorMessage = apiError.errorDescription ?? "Failed to load customers"
                    } else {
                        errorMessage = error.localizedDescription
                    }
                    isLoading = false
                }
            }
        }
    }
    
    private func deleteCustomer(_ customer: Customer) {
        guard let token = authManager.token else { return }
        
        Task {
            do {
                _ = try await APIService.shared.deleteCustomer(id: customer.id, token: token)
                await MainActor.run {
                    loadCustomers()
                }
            } catch {
                await MainActor.run {
                    if let apiError = error as? APIError {
                        errorMessage = apiError.errorDescription ?? "Failed to delete customer"
                    } else {
                        errorMessage = error.localizedDescription
                    }
                }
            }
        }
    }
}

struct CustomerRow: View {
    let customer: Customer
    let onEdit: () -> Void
    let onDelete: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            // Avatar
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.blue, Color.purple],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 50, height: 50)
                Text(String(customer.name.prefix(1)).uppercased())
                    .font(.headline)
                    .foregroundColor(.white)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(customer.name)
                    .font(.headline)
                Text(customer.email)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                if let phone = customer.phone {
                    Text(phone)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            HStack(spacing: 8) {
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

struct CustomerFormView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var authManager: AuthenticationManager
    let customer: Customer?
    let onSave: () -> Void
    
    @State private var name = ""
    @State private var email = ""
    @State private var phone = ""
    @State private var isLoading = false
    @State private var errorMessage = ""
    
    var body: some View {
        NavigationView {
            Form {
                Section("Customer Information") {
                    TextField("Name", text: $name)
                    TextField("Email", text: $email)
                        .disabled(customer != nil)
                        .textContentType(.emailAddress)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                    TextField("Phone", text: $phone)
                        .textContentType(.telephoneNumber)
                        .keyboardType(.phonePad)
                }
                
                if !errorMessage.isEmpty {
                    Section {
                        Text(errorMessage)
                            .foregroundColor(.red)
                    }
                }
            }
            .navigationTitle(customer == nil ? "Create Customer" : "Edit Customer")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveCustomer()
                    }
                    .disabled(isLoading || name.isEmpty || email.isEmpty || phone.isEmpty)
                }
            }
            .onAppear {
                if let customer = customer {
                    name = customer.name
                    email = customer.email
                    phone = customer.phone ?? ""
                }
            }
        }
    }
    
    private func saveCustomer() {
        guard let token = authManager.token else { return }
        
        isLoading = true
        errorMessage = ""
        
        Task {
            do {
                if let customer = customer {
                    _ = try await APIService.shared.updateCustomer(
                        id: customer.id,
                        name: name,
                        phone: phone,
                        token: token
                    )
                } else {
                    _ = try await APIService.shared.createCustomer(
                        name: name,
                        email: email,
                        phone: phone,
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
                        errorMessage = apiError.errorDescription ?? "Failed to save customer"
                    } else {
                        errorMessage = error.localizedDescription
                    }
                    isLoading = false
                }
            }
        }
    }
}



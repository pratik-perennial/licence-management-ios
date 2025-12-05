//
//  APIService.swift
//  LicenseManagement
//
//  Created on iOS
//

import Foundation

class APIService {
    static let shared = APIService()
    
    // NOTE: For physical devices, replace localhost with your computer's IP address
    // Example: "http://192.168.1.100:8080"
    // For iOS Simulator, localhost works fine
    private let baseURL = "http://localhost:8080"
    private let session = URLSession.shared
    
    private init() {}
    
    // MARK: - Request Helper
    private func request<T: Decodable>(
        endpoint: String,
        method: String = "GET",
        body: Data? = nil,
        token: String? = nil
    ) async throws -> T {
        guard let url = URL(string: "\(baseURL)\(endpoint)") else {
            throw APIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        if let token = token {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        if let body = body {
            request.httpBody = body
        }
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            print("❌ API Error: Invalid response type")
            throw APIError.invalidResponse
        }
        
        // Debug logging
        print("🌐 API Request: \(method) \(endpoint)")
        print("📊 Status Code: \(httpResponse.statusCode)")
        
        if httpResponse.statusCode == 401 {
            print("🔒 API Error: Unauthorized")
            throw APIError.unauthorized
        }
        
        guard (200...299).contains(httpResponse.statusCode) else {
            let responseString = String(data: data, encoding: .utf8) ?? "Unable to decode response"
            print("❌ API Error: Status \(httpResponse.statusCode)")
            print("📄 Response: \(responseString)")
            
            if let errorResponse = try? JSONDecoder().decode(ErrorResponse.self, from: data) {
                throw APIError.serverError(errorResponse.message)
            }
            throw APIError.serverError("Request failed with status \(httpResponse.statusCode)")
        }
        
        do {
            let decoded = try JSONDecoder().decode(T.self, from: data)
            print("✅ API Success: \(method) \(endpoint)")
            
            // Log response data for debugging (only for pack listing)
            if endpoint.contains("subscription-packs") {
                let responseString = String(data: data, encoding: .utf8) ?? "Unable to decode response"
                print("📦 Pack Response Data: \(responseString.prefix(500))")
            }
            
            return decoded
        } catch {
            let responseString = String(data: data, encoding: .utf8) ?? "Unable to decode response"
            print("❌ Decoding Error: \(error.localizedDescription)")
            print("📄 Response: \(responseString)")
            print("📄 Full Error: \(error)")
            throw APIError.decodingError(error.localizedDescription)
        }
    }
    
    // MARK: - Authentication APIs
    func adminLogin(email: String, password: String) async throws -> LoginResponse {
        let body = try JSONEncoder().encode(["email": email, "password": password])
        return try await request(endpoint: "/api/admin/login", method: "POST", body: body)
    }
    
    func customerLogin(email: String, password: String) async throws -> LoginResponse {
        let body = try JSONEncoder().encode(["email": email, "password": password])
        return try await request(endpoint: "/api/customer/login", method: "POST", body: body)
    }
    
    func customerSignup(name: String, email: String, password: String, phone: String) async throws -> SignupResponse {
        let body = try JSONEncoder().encode([
            "name": name,
            "email": email,
            "password": password,
            "phone": phone
        ])
        return try await request(endpoint: "/api/customer/signup", method: "POST", body: body)
    }
    
    // MARK: - Dashboard APIs
    func getDashboard(token: String) async throws -> DashboardResponse {
        return try await request(endpoint: "/api/v1/admin/dashboard", token: token)
    }
    
    // MARK: - Customer Management APIs
    func listCustomers(page: Int = 1, limit: Int = 10, search: String? = nil, token: String) async throws -> PaginatedResponse<Customer> {
        var endpoint = "/api/v1/admin/customers?page=\(page)&limit=\(limit)"
        if let search = search {
            endpoint += "&search=\(search.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")"
        }
        return try await request(endpoint: endpoint, token: token)
    }
    
    func getCustomer(id: String, token: String) async throws -> CustomerDetailResponse {
        return try await request(endpoint: "/api/v1/admin/customers/\(id)", token: token)
    }
    
    func createCustomer(name: String, email: String, phone: String, token: String) async throws -> CustomerDetailResponse {
        let body = try JSONEncoder().encode([
            "name": name,
            "email": email,
            "phone": phone
        ])
        return try await request(endpoint: "/api/v1/admin/customers", method: "POST", body: body, token: token)
    }
    
    func updateCustomer(id: String, name: String?, phone: String?, token: String) async throws -> CustomerDetailResponse {
        var bodyDict: [String: Any] = [:]
        if let name = name { bodyDict["name"] = name }
        if let phone = phone { bodyDict["phone"] = phone }
        let body = try JSONSerialization.data(withJSONObject: bodyDict)
        return try await request(endpoint: "/api/v1/admin/customers/\(id)", method: "PUT", body: body, token: token)
    }
    
    func deleteCustomer(id: String, token: String) async throws -> SuccessResponse {
        return try await request(endpoint: "/api/v1/admin/customers/\(id)", method: "DELETE", token: token)
    }
    
    // MARK: - Subscription Pack APIs
    func listPacks(page: Int = 1, limit: Int = 10, token: String) async throws -> PaginatedResponse<SubscriptionPack> {
        let endpoint = "/api/v1/admin/subscription-packs?page=\(page)&limit=\(limit)"
        return try await request(endpoint: endpoint, token: token)
    }
    
    func getPack(id: String, token: String) async throws -> PackDetailResponse {
        return try await request(endpoint: "/api/v1/admin/subscription-packs/\(id)", token: token)
    }
    
    func createPack(name: String, description: String?, sku: String, price: Double, validityMonths: Int, token: String) async throws -> PackDetailResponse {
        var bodyDict: [String: Any] = [
            "name": name,
            "sku": sku,
            "price": price,
            "validity_months": validityMonths
        ]
        if let description = description {
            bodyDict["description"] = description
        }
        let body = try JSONSerialization.data(withJSONObject: bodyDict)
        return try await request(endpoint: "/api/v1/admin/subscription-packs", method: "POST", body: body, token: token)
    }
    
    func updatePack(id: String, name: String?, description: String?, sku: String?, price: Double?, validityMonths: Int?, token: String) async throws -> PackDetailResponse {
        var bodyDict: [String: Any] = [:]
        if let name = name { bodyDict["name"] = name }
        if let description = description { bodyDict["description"] = description }
        if let sku = sku { bodyDict["sku"] = sku }
        if let price = price { bodyDict["price"] = price }
        if let validityMonths = validityMonths { bodyDict["validity_months"] = validityMonths }
        let body = try JSONSerialization.data(withJSONObject: bodyDict)
        return try await request(endpoint: "/api/v1/admin/subscription-packs/\(id)", method: "PUT", body: body, token: token)
    }
    
    func deletePack(id: String, token: String) async throws -> SuccessResponse {
        return try await request(endpoint: "/api/v1/admin/subscription-packs/\(id)", method: "DELETE", token: token)
    }
    
    // MARK: - Subscription Management APIs
    func listSubscriptions(page: Int = 1, limit: Int = 10, status: String? = nil, token: String) async throws -> PaginatedResponse<Subscription> {
        var endpoint = "/api/v1/admin/subscriptions?page=\(page)&limit=\(limit)"
        if let status = status {
            endpoint += "&status=\(status)"
        }
        return try await request(endpoint: endpoint, token: token)
    }
    
    func approveSubscription(id: String, token: String) async throws -> SuccessResponse {
        return try await request(endpoint: "/api/v1/admin/subscriptions/\(id)/approve", method: "POST", token: token)
    }
    
    func assignSubscription(customerId: String, packId: String, token: String) async throws -> SuccessResponse {
        let body = try JSONEncoder().encode(["pack_id": packId])
        return try await request(endpoint: "/api/v1/admin/customers/\(customerId)/assign-subscription", method: "POST", body: body, token: token)
    }
    
    func unassignSubscription(customerId: String, subscriptionId: String, token: String) async throws -> SuccessResponse {
        return try await request(endpoint: "/api/v1/admin/customers/\(customerId)/subscription/\(subscriptionId)", method: "DELETE", token: token)
    }
    
    // MARK: - Customer Self-Service APIs
    func getCurrentSubscription(token: String) async throws -> CustomerSubscriptionResponse {
        return try await request(endpoint: "/api/v1/customer/subscription", token: token)
    }
    
    func requestSubscription(sku: String, token: String) async throws -> SuccessResponse {
        let body = try JSONEncoder().encode(["sku": sku])
        return try await request(endpoint: "/api/v1/customer/subscription", method: "POST", body: body, token: token)
    }
    
    func deactivateSubscription(token: String) async throws -> SuccessResponse {
        return try await request(endpoint: "/api/v1/customer/subscription", method: "DELETE", token: token)
    }
    
    func getSubscriptionHistory(page: Int = 1, limit: Int = 10, token: String) async throws -> PaginatedResponse<SubscriptionHistoryItem> {
        let endpoint = "/api/v1/customer/subscription-history?page=\(page)&limit=\(limit)"
        return try await request(endpoint: endpoint, token: token)
    }
    
    func listAvailablePacks(page: Int = 1, limit: Int = 100, token: String) async throws -> PaginatedResponse<SubscriptionPack> {
        let endpoint = "/api/v1/customer/subscription-packs?page=\(page)&limit=\(limit)"
        return try await request(endpoint: endpoint, token: token)
    }
}

// MARK: - API Errors
enum APIError: LocalizedError {
    case invalidURL
    case invalidResponse
    case unauthorized
    case serverError(String)
    case decodingError(String)
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .invalidResponse:
            return "Invalid response from server"
        case .unauthorized:
            return "Unauthorized. Please log in again."
        case .serverError(let message):
            return message
        case .decodingError(let message):
            return "Failed to decode response: \(message)"
        }
    }
}



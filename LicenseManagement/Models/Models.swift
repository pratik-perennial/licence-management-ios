//
//  Models.swift
//  LicenseManagement
//
//  Created on iOS
//

import Foundation

// MARK: - Authentication Models
struct LoginResponse: Codable {
    let success: Bool
    let token: String
    let email: String?
    let name: String?
    let phone: String?
    let expires_in: Int
}

struct SignupResponse: Codable {
    let success: Bool
    let message: String
    let token: String
    let name: String
    let phone: String
    let expires_in: Int
}

// MARK: - Customer Models
struct Customer: Codable, Identifiable {
    let id: String
    let name: String
    let email: String
    let phone: String?
    let created_at: String?
    let updated_at: String?
}

struct CustomerDetailResponse: Codable {
    let success: Bool
    let customer: Customer
}

// MARK: - Subscription Pack Models
struct SubscriptionPack: Codable, Identifiable {
    let id: String
    let name: String
    let description: String?
    let sku: String
    let price: Double
    let validity_months: Int
    let created_at: String?
    let updated_at: String?
}

struct PackDetailResponse: Codable {
    let success: Bool
    let pack: SubscriptionPack
}

// MARK: - Subscription Models
enum SubscriptionStatus: String, Codable {
    case requested
    case approved
    case active
    case inactive
    case expired
}

struct Subscription: Codable, Identifiable {
    let id: String
    let customer_id: String
    let pack_id: String
    let status: SubscriptionStatus
    let pack_name: String
    let pack_sku: String
    let price: Double
    let validity_months: Int
    let requested_at: String?
    let approved_at: String?
    let assigned_at: String?
    let expires_at: String?
    let deactivated_at: String?
    let created_at: String?
    let updated_at: String?
}

struct SubscriptionDetail: Codable {
    let id: String
    let pack: PackInfo
    let status: SubscriptionStatus
    let assigned_at: String?
    let expires_at: String?
    let is_valid: Bool
}

struct PackInfo: Codable {
    let name: String
    let sku: String
    let price: Double
    let validity_months: Int
}

struct CustomerSubscriptionResponse: Codable {
    let success: Bool
    let subscription: SubscriptionDetail
}

struct SubscriptionHistoryItem: Codable, Identifiable {
    let id: String
    let pack_name: String
    let status: SubscriptionStatus
    let assigned_at: String?
    let expires_at: String?
}

// MARK: - Dashboard Models
struct ActivityItem: Codable {
    let type: String
    let customer: String
    let pack: String
    let timestamp: String
}

struct DashboardData: Codable {
    let total_customers: Int
    let active_subscriptions: Int
    let pending_requests: Int
    let total_revenue: Double
    let recent_activities: [ActivityItem]
}

struct DashboardResponse: Codable {
    let success: Bool
    let data: DashboardData
}

// MARK: - Pagination Models
struct PaginationInfo: Codable {
    let page: Int
    let limit: Int
    let total: Int
}

struct PaginatedResponse<T: Codable>: Codable {
    let success: Bool
    let data: [T]
    let pagination: PaginationInfo
}

// MARK: - Error Response
struct ErrorResponse: Codable {
    let success: Bool
    let message: String
}

// MARK: - Success Response
struct SuccessResponse: Codable {
    let success: Bool
    let message: String
}



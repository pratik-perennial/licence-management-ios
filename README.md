# License Management iOS App

iOS application for the License Management System, built with SwiftUI.

## Features

- **Authentication**: Login and signup for both admin and customer roles
- **Admin Features**:
  - Dashboard with statistics and recent activities
  - Customer management (CRUD operations)
  - Subscription pack management
  - Subscription approval and management
- **Customer Features**:
  - View current subscription
  - Request new subscriptions
  - View subscription history
  - Deactivate subscriptions

## Requirements

- iOS 15.0+
- Xcode 14.0+
- Swift 5.7+

## Setup

1. Open `LicenseManagement.xcworkspace` in Xcode
2. Configure the API base URL in `APIService.swift` if needed (default: `http://localhost:8080`)
3. For iOS Simulator, use `http://localhost:8080`
4. For physical device, update the base URL to your computer's IP address (e.g., `http://192.168.1.100:8080`)

## Project Structure

```
LicenseManagement/
├── Models/
│   └── Models.swift          # Data models
├── Services/
│   ├── APIService.swift      # API client
│   └── AuthenticationManager.swift  # Auth state management
├── Views/
│   ├── Auth/
│   │   ├── LoginView.swift
│   │   └── SignupView.swift
│   ├── Admin/
│   │   ├── AdminDashboardView.swift
│   │   ├── AdminCustomersView.swift
│   │   ├── AdminPacksView.swift
│   │   └── AdminSubscriptionsView.swift
│   ├── Customer/
│   │   ├── CustomerDashboardView.swift
│   │   ├── CustomerRequestView.swift
│   │   └── CustomerHistoryView.swift
│   ├── AdminTabView.swift
│   ├── CustomerTabView.swift
│   └── ContentView.swift
├── LicenseManagementApp.swift
└── Info.plist
```

## Design

The app follows the same design language as the web application:
- Apple-inspired UI with rounded corners and shadows
- Gradient accents (blue to purple)
- Dark mode support
- Smooth animations and transitions
- Card-based layouts

## API Integration

The app uses the same backend API as the web application:
- Base URL: `http://localhost:8080` (configurable)
- JWT token-based authentication
- RESTful API endpoints

## Notes

- For testing on a physical device, ensure your device and computer are on the same network
- Update the base URL in `APIService.swift` to match your backend server address
- The app stores authentication tokens securely using UserDefaults



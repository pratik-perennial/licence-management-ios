# iOS App Setup Instructions

## Opening the Project

1. Open Xcode
2. Select "Open a project or file"
3. Navigate to the `licence-management-ios` directory
4. Open `LicenseManagement.xcworkspace` (NOT the .xcodeproj file)

## Initial Configuration

### 1. Configure API Base URL

If your backend is not running on `localhost:8080`, update the base URL in:
- `LicenseManagement/Services/APIService.swift`
- Change the `baseURL` property to match your backend server

For physical devices:
- Use your computer's IP address instead of `localhost`
- Example: `http://192.168.1.100:8080`

### 2. Configure App Transport Security (if needed)

If you're using HTTP (not HTTPS) for local development:

1. Open `Info.plist`
2. Add the following key:
   ```xml
   <key>NSAppTransportSecurity</key>
   <dict>
       <key>NSAllowsArbitraryLoads</key>
       <true/>
   </dict>
   ```

### 3. Select a Development Team

1. Select the project in the navigator
2. Go to "Signing & Capabilities"
3. Select your development team
4. Xcode will automatically manage provisioning profiles

## Building and Running

1. Select a simulator or connected device
2. Press `Cmd + R` or click the Run button
3. The app will build and launch

## Project Structure

The project follows a clean architecture:

- **Models/**: Data models matching the backend API
- **Services/**: API client and authentication manager
- **Views/**: SwiftUI views organized by feature
  - **Auth/**: Login and signup screens
  - **Admin/**: Admin-specific views
  - **Customer/**: Customer-specific views

## Troubleshooting

### Build Errors

If you encounter build errors:
1. Clean build folder: `Cmd + Shift + K`
2. Delete derived data
3. Restart Xcode
4. Try building again

### API Connection Issues

- Ensure the backend server is running
- Check the base URL matches your server
- For physical devices, ensure device and computer are on the same network
- Check firewall settings

### Authentication Issues

- Clear app data and reinstall
- Check that tokens are being stored correctly
- Verify backend JWT token validation

## Notes

- The app requires iOS 15.0 or later
- Dark mode is supported and can be toggled in the app
- All API endpoints match the web application's backend



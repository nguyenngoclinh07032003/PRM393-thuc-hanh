# Lab 10.1 - Mock Login

Mock authentication implementation demonstrating login flow with simulated backend.

## Features

✅ Login UI with email and password fields  
✅ Form validation (email format, password length)  
✅ Mock authentication service with 2-second delay  
✅ Loading state during authentication  
✅ Error message display for failed login  
✅ Navigation to Home screen on success  
✅ Show/hide password toggle  
✅ Display mock credentials button for testing  

## How to Run

```bash
cd lab10\Lab10_1_MockLogin
flutter run -d chrome
```

## Test Credentials

**Email:** user@example.com  
**Password:** password123

Click "Xem thông tin đăng nhập mẫu" button to auto-fill the credentials.

## Project Structure

```
lib/
├── main.dart                      # App entry point
├── screens/
│   ├── login_screen.dart         # Login UI with form validation
│   └── home_screen.dart          # Home screen after successful login
└── services/
    └── mock_auth_service.dart    # Mock authentication logic
```

## Implementation Details

### Mock Authentication
- Validates against hardcoded credentials
- Simulates 2-second network delay with `Future.delayed`
- Returns mock JWT token on success

### Form Validation
- Email format validation using regex
- Password minimum length check (6+ characters)
- Real-time error display

### Navigation Flow
1. User enters credentials
2. Press login → form validation
3. Show loading indicator
4. Simulate backend delay (2s)
5. On success → navigate to Home with token
6. On failure → show error message

## Lab Requirements Met

- ✅ Create project Lab10_1_MockLogin
- ✅ Build Login UI (email, password, login button)
- ✅ Validate input using Flutter Form
- ✅ Simulate authentication with delay and mock token
- ✅ Navigate to Home screen on success

## Score: 15% of Lab 10

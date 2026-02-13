# QuickSeat - Restaurant Table Reservation System

A Flutter-based table reservation management system built with Clean Architecture, BLoC state management, and Firebase backend. Designed for restaurant staff to efficiently manage reservations, tables, and customer bookings.

## Demo Login Credentials

### Staff
- **Email:** staff@quickseat.com
- **Password:** staff123

### Manager
- **Email:** manager@quickseat.com
- **Password:** manager123


## 📱 Features

### Core Functionality

#### 1. **Reservation Management**
- **Create Reservations** - Book tables for customers with full validation
  - Customer details (first name, last name, phone number)
  - Date and time selection with restaurant hours validation
  - Real-time table availability checking
  - Special requests support
  - Automatic table assignment based on capacity
  
- **Edit Reservations** - Modify existing bookings
  - Update customer information
  - Change date, time, and party size
  - Re-check availability and reassign tables
  - Convert waitlist to confirmed reservations
  
- **View Reservations** - Comprehensive reservation list
  - Sorted by date and time
  - Filter by status (All, Confirmed, Waitlist, Cancelled, Completed)
  - Customer details and table assignments
  - Status indicators with color coding
  - Cancel reservation functionality
  
- **Waitlist System** - Handle overbooking gracefully
  - Automatic waitlist when no tables available
  - Convert waitlist to confirmed when tables become available
  - Visual indicators for waitlist status

#### 2. **Table Management**
- **Add/Edit Tables** - Configure restaurant seating
  - Table number assignment
  - Capacity configuration (1-20 guests)
  - Active/inactive status toggle
  - Validation for unique table numbers
  
- **View Tables** - Complete table inventory
  - Active/inactive status display
  - Edit and delete functionality
  - Real-time updates

#### 3. **Dashboard & Analytics**
- **Operational Metrics**
  - Total reservations count
  - Today's reservations
  - Available tables count
  - Active tables count
  
- **Weekly Reservations Chart**
  - Visual representation of booking trends
  - Last 7 days data
  - Interactive bar chart

#### 4. **Authentication**
- Firebase Authentication integration
- Email/password login
- Secure session management
- User-specific data access

## 🎯 State Management

**BLoC Pattern** (Business Logic Component) using `flutter_bloc`:

- **Events** - User actions and triggers
- **States** - UI states (loading, loaded, error, etc.)
- **BLoC** - Business logic processor
- Clear separation of business logic from UI
- Testable and maintainable code structure

### Key BLoCs

- **ReservationBloc** - Handles all reservation operations
- **TableBloc** - Manages table CRUD operations
- **DashboardBloc** - Aggregates analytics data
- **AuthBloc** - Manages authentication state

## 🔥 Firebase Structure

### Firestore Collections

#### `reservations`
```json
{
  "id": "uuid-string",
  "firstName": "John",
  "lastName": "Doe",
  "phoneNumber": "9876543210",
  "dateTime": Timestamp,
  "startDateTime": Timestamp,
  "endDateTime": Timestamp,
  "partySize": 4,
  "tableId": "table-uuid",
  "tableNumber": 5,
  "status": "confirmed",
  "specialRequests": "Window seat preferred",
  "createdBy": "user-id",
  "createdAt": Timestamp
}
```

**Status Values:**
- `confirmed` - Table assigned and confirmed
- `waitlist` - No table available, on waitlist
- `cancelled` - Reservation cancelled
- `completed` - Reservation completed

**Indexes Required:**
- `dateTime` (Ascending)
- `status` (Ascending)
- Composite: `dateTime` (Ascending) + `status` (Ascending)
- Composite: `startDateTime` (Ascending) + `endDateTime` (Ascending)

#### `tables`
```json
{
  "id": "uuid-string",
  "tableNumber": 5,
  "capacity": 4,
  "isActive": true,
  "createdBy": "user-id",
  "createdAt": Timestamp
}
```

**Indexes Required:**
- `tableNumber` (Ascending)
- `isActive` (Ascending)

## 🚀 Setup Instructions

### Prerequisites
- Flutter SDK (^3.38.0)
- Dart SDK (^3.10.0)
- Firebase project
- Android Studio / VS Code with Flutter extensions
- Git

### 1. Clone the Repository
```bash
git clone <repository-url>
cd quickseat_task
```

### 2. Install Dependencies
```bash
flutter pub get
```

### 3. Firebase Setup

#### A. Create Firebase Project
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add project" and follow the wizard
3. Enable Google Analytics (optional)

#### B. Enable Firebase Services

**Firestore Database:**
1. Go to Firestore Database
2. Click "Create database"
3. Start in **test mode** (we'll add security rules later)
4. Choose a location close to your users

**Authentication:**
1. Go to Authentication
2. Click "Get started"
3. Enable "Email/Password" sign-in method

#### C. Configure Android App
1. In Firebase Console, click "Add app" → Android
2. Register app with package name: `com.example.quickseat_task`
3. Download `google-services.json`
4. Place it in `android/app/` directory
5. Configuration is already done in `android/app/build.gradle.kts`

### 4. Create Initial User (First Time Setup)

Since the app requires authentication, you need to create a user:

**Option 1: Firebase Console**
1. Go to Firebase Console → Authentication → Users
2. Click "Add user"
3. Enter email and password
4. Use these credentials to login

**Option 2: Modify app temporarily**
- Add a sign-up page (or use Firebase Auth UI)
- Create your admin account
- Remove sign-up functionality if not needed

### 5. Run the App
```bash
# Check for issues
flutter doctor

# Run on connected device/emulator
flutter run

# Run in release mode
flutter run --release
```

## 💼 Business Logic

### Table Availability Algorithm

1. **Time Slot Validation**
   - Validates that start time is not in the past
   - Ensures end time is after start time

2**Capacity Matching**
   - Filters tables by party size (table capacity ≥ party size)
   - Prioritizes tables closest to party size (best fit)
   - Returns available tables sorted by capacity

3**Waitlist Handling**
   - If no tables available, creates waitlist reservation
   - Staff can later convert waitlist to confirmed when tables free up

### Reservation Workflow

**Creating a Reservation:**
1. Staff enters customer details (name, phone)
2. Selects date, start time, and end time
3. Chooses party size (1-12 guests)
4. Clicks "Check Availability"
5. System validates and shows available tables
6. Staff selects a table from available options
7. Adds special requests (optional)
8. Confirms reservation
9. System saves to Firestore with status "confirmed"

**Editing a Reservation:**
1. Staff opens existing reservation
2. Modifies details as needed
3. Re-checks availability if time/party size changed
4. Selects new table if needed
5. Updates reservation in Firestore

## 📦 Dependencies

### Core Dependencies
- **firebase_core** (^3.6.0) - Firebase initialization
- **cloud_firestore** (^5.4.4) - Firestore database
- **firebase_auth** (^5.3.1) - Authentication

### State Management
- **flutter_bloc** (^8.1.6) - BLoC pattern implementation
- **equatable** (^2.0.5) - Value equality for BLoC

### Dependency Injection
- **get_it** (^8.0.2) - Service locator

### Utilities
- **dartz** (^0.10.1) - Functional programming (Either, Option)
- **uuid** (^4.5.1) - Unique ID generation
- **intl** (^0.19.0) - Date/time formatting

### UI
- **fl_chart** (^0.70.1) - Charts and graphs
- **cupertino_icons** (^1.0.8) - iOS-style icons

### Development Mode
```bash
flutter run
```

### Release Mode (Android)
```bash
flutter build apk --release
# APK location: build/app/outputs/flutter-apk/app-release.apk
```
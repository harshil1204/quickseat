class AppConstants {
  // Firebase Collections
  static const String reservationsCollection = 'reservations';
  static const String tablesCollection = 'tables';
  static const String usersCollection = 'users';

  // Table Configuration
  static const int totalTables = 20;
  static const int maxPartySize = 12;
  static const int minPartySize = 1;

  // Time Configuration
  static const int reservationDurationMinutes = 90; // 90 minutes
  static const int reservationDurationHours = 2; // Kept for backward compatibility
  static const int openingHour = 10; // 10 AM
  static const int closingHour = 22; // 10 PM
}

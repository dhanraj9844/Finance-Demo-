// All constant values used across the app in one place
class AppConstants {
  // Firestore collection names
  static const String usersCollection = 'users';
  static const String transactionsCollection = 'transactions';
  static const String goalsCollection = 'goals';
  static const String summaryCollection = 'summary';
  static const String fcmTokensCollection = 'fcmTokens';

  // Transaction types
  static const String income = 'income';
  static const String expense = 'expense';

  // Goal types
  static const String savingsGoal = 'savings';
  static const String budgetGoal = 'budget';

  // Shared preferences keys
  static const String themeKey = 'theme_mode';
  static const String currencyKey = 'currency';

  // Default currency
  static const String defaultCurrency = 'INR';
  static const String currencySymbol = '₹';
}

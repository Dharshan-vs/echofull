class ApiConfig {
  // Get your Gemini API key from: https://makersuite.google.com/app/apikey
  // Set it as an environment variable: GEMINI_API_KEY=your_actual_api_key_here
  static const String geminiApiKey = String.fromEnvironment(
    'GEMINI_API_KEY',
    defaultValue: 'AIzaSyCq5boGByEJqQ-JisF-VlLG3aYPXtbEAVw', // Using provided API key
  );
  
  static const String firebaseProjectId = 'your-project-id';
  static const String geminiApiUrl = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-pro:generateContent';
  static const int maxRequestsPerMinute = 60;
  static const Duration requestCooldown = Duration(milliseconds: 1000);
  
  // Check if we have a valid API key
  static bool get hasValidApiKey => 
      geminiApiKey.isNotEmpty && 
      geminiApiKey != 'YOUR_GEMINI_API_KEY_HERE' &&
      geminiApiKey != 'AIzaSyBQKQKQKQKQKQKQKQKQKQKQKQKQKQKQKQ' &&
      geminiApiKey.length > 20; // Basic validation for API key format
}

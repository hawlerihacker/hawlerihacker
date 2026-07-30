import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Use `.env` and `flutter_dotenv` to load the Gemini API key at runtime.
/// Do not hardcode the key in source control.
class AIConfig {
  static String get geminiApiKey => dotenv.env['GEMINI_API_KEY']?.trim() ?? '';
}

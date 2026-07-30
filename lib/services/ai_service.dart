import 'dart:convert';
import 'dart:typed_data';
import 'package:buckler_inspector/config/ai_config.dart';
import 'package:buckler_inspector/config/ai_prompt.dart';
import 'package:buckler_inspector/models/ai_message.dart';
import 'package:buckler_inspector/models/pest_analysis.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

class AiService {
  // Singleton pattern
  AiService._();
  static final AiService instance = AiService._();

  static const String _modelName = 'gemini-1.5-flash-latest';
  
  GenerativeModel? _modelCache;

  bool get _hasApiKey => AIConfig.geminiApiKey.isNotEmpty;

  // Initialize the model once and reuse it
  GenerativeModel get _model {
    _modelCache ??= GenerativeModel(
      model: _modelName,
      apiKey: AIConfig.geminiApiKey,
      // The system prompt tells the AI how to behave (Pest Control Expert)
      systemInstruction: Content.system(bucklerAISystemPrompt),
    );
    return _modelCache!;
  }

  /// 1. General Chat Assistant logic
  Future<String> getAssistantResponse(String prompt) async {
    if (!_hasApiKey) return 'API Key is missing. Check your .env file.';
    if (prompt.trim().isEmpty) return 'Please enter a question.';

    try {
      final content = [Content.text(prompt.trim())];
      final response = await _model.generateContent(content);
      
      final text = response.text?.trim();
      return (text == null || text.isEmpty) 
          ? 'The AI did not return a response. Please try again.' 
          : text;
    } on GenerativeAIException catch (e) {
      return 'AI Service Error: ${e.message}';
    } catch (e) {
      return 'Connection Error: Please check your internet or API key.';
    }
  }

  /// 2. Image Analysis logic
  Future<PestAnalysis> analyzeSiteImage(Uint8List imageBytes) async {
    if (!_hasApiKey) {
      return PestAnalysis(
        pestName: 'N/A',
        riskLevel: 'Error',
        recommendedTreatment: 'API Key missing.',
        followUpAction: 'Set API Key.',
        summary: 'Cannot analyze without API Key.',
      );
    }

    // Modern Gemini API prompt for structured JSON
    final prompt = '''
      Analyze the provided site image for pest problems. 
      Respond ONLY with a JSON object using these exact keys:
      "pestName", "riskLevel", "recommendedTreatment", "followUpAction", "summary".
      Do not include markdown formatting like ```json.
    ''';

    try {
      // Correct way to send Text + Image to Gemini
      final content = [
        Content.multi([
          TextPart(prompt),
          DataPart('image/jpeg', imageBytes),
        ])
      ];

      final response = await _model.generateContent(content);
      final text = response.text ?? '';
      
      return _parsePestAnalysisFromText(text);
    } catch (error) {
      return PestAnalysis(
        pestName: 'Analysis Failed',
        riskLevel: 'Unknown',
        recommendedTreatment: 'Could not reach AI service.',
        followUpAction: 'Check your internet connection.',
        summary: error.toString(),
      );
    }
  }

  /// 3. Parsing logic to handle JSON safely
  PestAnalysis _parsePestAnalysisFromText(String text) {
    try {
      // Remove any markdown characters that Gemini might add
      String cleanedJson = text.trim();
      if (cleanedJson.contains('```')) {
        cleanedJson = cleanedJson.replaceAll(RegExp(r'```json|```'), '').trim();
      }

      final map = jsonDecode(cleanedJson) as Map<String, dynamic>;
      
      return PestAnalysis(
        pestName: map['pestName']?.toString() ?? 'Unknown Pest',
        riskLevel: map['riskLevel']?.toString() ?? 'Medium',
        recommendedTreatment: map['recommendedTreatment']?.toString() ?? 'No treatment suggested.',
        followUpAction: map['followUpAction']?.toString() ?? 'Schedule a follow-up.',
        summary: map['summary']?.toString() ?? 'No summary provided.',
      );
    } catch (e) {
      // If JSON parsing fails, put the raw text into the summary
      return PestAnalysis(
        pestName: 'Parsing Error',
        riskLevel: 'N/A',
        recommendedTreatment: 'The AI response was not in the correct format.',
        followUpAction: 'Try again with a clearer photo.',
        summary: text,
      );
    }
  }

  Future<AiMessage> createAssistantMessage(String prompt) async {
    final response = await getAssistantResponse(prompt);
    return AiMessage(text: response, isUser: false);
  }
}
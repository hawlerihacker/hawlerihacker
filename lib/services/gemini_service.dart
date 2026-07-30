import 'dart:convert';
import 'dart:typed_data';

import 'package:buckler_inspector/config/ai_config.dart';
import 'package:buckler_inspector/config/ai_prompt.dart';
import 'package:buckler_inspector/models/pest_analysis.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

/// Image analysis service using the Gemini SDK directly.
class GeminiService {
  GeminiService._();

  static final GeminiService instance = GeminiService._();

  static const String _modelName = 'gemini-1.5-flash-latest';

  bool get _hasApiKey => AIConfig.geminiApiKey.isNotEmpty;

  GenerativeModel get _model => GenerativeModel(
        model: _modelName,
        apiKey: AIConfig.geminiApiKey,
      );

  Map<String, dynamic> get _missingKeyResult => {
        'pestName': 'Unknown',
        'riskLevel': 'Medium',
        'description': 'Gemini API key is missing. Set GEMINI_API_KEY in .env to enable image analysis.',
        'recommendation': 'Provide a valid GEMINI_API_KEY and restart the app.',
        'actionPlan': 'Verify your .env configuration.',
        'followUpDays': '7',
      };

  /// Analyze a pest image and return a JSON-like map with expected keys.
  /// Keys: pestName, riskLevel, description, recommendation, actionPlan, followUpDays
  Future<Map<String, dynamic>> analyzePestImage(Uint8List imageBytes) async {
    if (!_hasApiKey) {
      return _missingKeyResult;
    }

    if (imageBytes.isEmpty) {
      return {
        'pestName': 'Unknown',
        'riskLevel': 'Medium',
        'description': 'No image bytes were provided for analysis.',
        'recommendation': 'Select a valid site photo and try again.',
        'actionPlan': 'Capture or select a valid image.',
        'followUpDays': '7',
      };
    }

    const prompt = '''Analyze this inspection image for pest issues.
Return a structured response with pestName, riskLevel, description, recommendation, actionPlan, and followUpDays.''';

    try {
      final contents = [
        Content.system(bucklerAISystemPrompt),
        Content.text(prompt),
        Content.data('image/jpeg', imageBytes),
      ];
      final response = await _model.generateContent(contents);
      final textOutput = response.text?.trim() ?? '';

      if (textOutput.isEmpty) {
        return {
          'pestName': 'Unknown',
          'riskLevel': 'Medium',
          'description': 'The Gemini response did not include any text.',
          'recommendation': 'Retry with a clearer, higher-quality photo.',
          'actionPlan': 'Use a different image and try again.',
          'followUpDays': '7',
        };
      }

      try {
        final parsed = jsonDecode(textOutput) as Map<String, dynamic>;
        return parsed;
      } catch (_) {
        return {
          'pestName': 'Unknown',
          'riskLevel': 'Medium',
          'description': textOutput,
          'recommendation': 'Review the raw Gemini output for guidance.',
          'actionPlan': 'No structured action plan returned.',
          'followUpDays': '7',
        };
      }
    } on InvalidApiKey {
      return {
        'pestName': 'Unknown',
        'riskLevel': 'Medium',
        'description': 'Gemini API key is invalid. Check GEMINI_API_KEY in .env.',
        'recommendation': 'Update the key and restart the app.',
        'actionPlan': 'Verify your credentials.',
        'followUpDays': '7',
      };
    } on GenerativeAIException catch (error) {
      return {
        'pestName': 'Unknown',
        'riskLevel': 'Medium',
        'description': error.message ?? 'Gemini image analysis failed.',
        'recommendation': 'Retry after checking network and API settings.',
        'actionPlan': 'Try again later.',
        'followUpDays': '7',
      };
    } catch (error) {
      return {
        'pestName': 'Unknown',
        'riskLevel': 'Medium',
        'description': 'Image analysis failed: ${error.toString()}',
        'recommendation': 'Check connectivity and try again.',
        'actionPlan': 'Retry after verifying the environment.',
        'followUpDays': '7',
      };
    }
  }

  /// Convert Gemini-like result into the app's PestAnalysis model.
  PestAnalysis getPestRecommendation(Map<String, dynamic> result) {
    return PestAnalysis(
      pestName: result['pestName']?.toString() ?? 'Unknown',
      riskLevel: result['riskLevel']?.toString() ?? 'Medium',
      recommendedTreatment: result['recommendation']?.toString() ?? 'No recommendation available.',
      followUpAction: result['actionPlan']?.toString() ?? 'Schedule a follow-up visit.',
      summary: result['description']?.toString() ?? result.toString(),
    );
  }
}

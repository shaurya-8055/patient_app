import 'dart:convert';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/symptom_analysis.dart';
import '../constants/app_constants.dart';

/// AI-powered symptom analysis service supporting multiple languages
/// Provides intelligent health analysis for Hindi, Punjabi, and English
class AISymptomService {
  static final AISymptomService _instance = AISymptomService._internal();
  factory AISymptomService() => _instance;
  AISymptomService._internal();

  final SupabaseClient _supabase = Supabase.instance.client;

  /// Analyze symptoms using multilingual AI
  Future<SymptomAnalysis> analyzeSymptoms({
    required String symptomsText,
    required String language, // 'en', 'hi', 'pa'
    required String patientId,
    Map<String, dynamic>? patientContext,
  }) async {
    try {
      // Call Supabase Edge Function for AI analysis
      final response = await _supabase.functions.invoke(
        'analyze-symptoms',
        body: {
          'symptoms': symptomsText,
          'language': language,
          'patient_id': patientId,
          'patient_context': patientContext ?? {},
          'timestamp': DateTime.now().toIso8601String(),
        },
      );

      if (response.data != null) {
        final analysisData = response.data as Map<String, dynamic>;

        // Save analysis to database
        await _saveAnalysisToDatabase(
          patientId: patientId,
          symptomsText: symptomsText,
          language: language,
          analysisResult: analysisData,
        );

        return SymptomAnalysis.fromJson(analysisData);
      } else {
        throw Exception('No response from AI analysis service');
      }
    } catch (e) {
      print('❌ AI Analysis Error: $e');

      // Fallback to rule-based analysis
      return await _ruleBasedAnalysis(
        symptomsText: symptomsText,
        language: language,
        patientId: patientId,
      );
    }
  }

  /// Fallback rule-based symptom analysis for offline/AI failure scenarios
  Future<SymptomAnalysis> _ruleBasedAnalysis({
    required String symptomsText,
    required String language,
    required String patientId,
  }) async {
    print('⚠️ Using fallback rule-based analysis');

    // Basic keyword matching for common symptoms
    final symptoms = symptomsText.toLowerCase();
    final conditions = <MedicalCondition>[];
    String urgencyLevel = 'low';
    String recommendedSpecialist = 'General Medicine';

    // Common symptom patterns with multilingual support
    if (_containsSymptoms(symptoms,
        ['fever', 'बुखार', 'ਬੁਖਾਰ', 'headache', 'सिर दर्द', 'ਸਿਰ ਦਰਦ'])) {
      conditions.add(MedicalCondition(
        name: _getLocalizedCondition('Viral Fever', language),
        confidence: 0.7,
        description:
            _getLocalizedDescription('Common viral infection', language),
        severity: 'medium',
      ));
      urgencyLevel = 'medium';
    }

    if (_containsSymptoms(symptoms, [
      'chest pain',
      'सीने में दर्द',
      'ਛਾਤੀ ਦਾ ਦਰਦ',
      'breathing',
      'सांस',
      'ਸਾਹ'
    ])) {
      conditions.add(MedicalCondition(
        name: _getLocalizedCondition('Respiratory Issue', language),
        confidence: 0.8,
        description:
            _getLocalizedDescription('Requires immediate attention', language),
        severity: 'high',
      ));
      urgencyLevel = 'high';
      recommendedSpecialist = 'Cardiology';
    }

    // Emergency keywords
    if (_containsSymptoms(symptoms, [
      'unconscious',
      'बेहोश',
      'ਬੇਹੋਸ਼',
      'severe pain',
      'तेज दर्द',
      'ਤੇਜ਼ ਦਰਦ'
    ])) {
      urgencyLevel = 'critical';
      recommendedSpecialist = 'Emergency Medicine';
    }

    final analysis = SymptomAnalysis(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      patientId: patientId,
      symptomsText: symptomsText,
      language: language,
      conditions: conditions.isNotEmpty
          ? conditions
          : [
              MedicalCondition(
                name: _getLocalizedCondition(
                    'General Consultation Needed', language),
                confidence: 0.5,
                description: _getLocalizedDescription(
                    'Please consult a doctor for proper diagnosis', language),
                severity: 'low',
              )
            ],
      urgencyLevel: urgencyLevel,
      recommendedSpecialist: recommendedSpecialist,
      confidenceScore: 0.5,
      analysisTimestamp: DateTime.now(),
      isRuleBasedFallback: true,
    );

    // Save fallback analysis
    await _saveAnalysisToDatabase(
      patientId: patientId,
      symptomsText: symptomsText,
      language: language,
      analysisResult: analysis.toJson(),
    );

    return analysis;
  }

  /// Check if text contains any of the symptom keywords
  bool _containsSymptoms(String text, List<String> keywords) {
    return keywords.any((keyword) => text.contains(keyword.toLowerCase()));
  }

  /// Get localized condition name
  String _getLocalizedCondition(String condition, String language) {
    final translations = {
      'Viral Fever': {
        'hi': 'वायरल बुखार',
        'pa': 'ਵਾਇਰਲ ਬੁਖਾਰ',
        'en': 'Viral Fever',
      },
      'Respiratory Issue': {
        'hi': 'श्वसन संबंधी समस्या',
        'pa': 'ਸਾਹ ਸੰਬੰਧੀ ਸਮੱਸਿਆ',
        'en': 'Respiratory Issue',
      },
      'General Consultation Needed': {
        'hi': 'सामान्य परामर्श आवश्यक',
        'pa': 'ਆਮ ਸਲਾਹ ਦੀ ਲੋੜ',
        'en': 'General Consultation Needed',
      },
    };

    return translations[condition]?[language] ?? condition;
  }

  /// Get localized description
  String _getLocalizedDescription(String description, String language) {
    final translations = {
      'Common viral infection': {
        'hi': 'सामान्य वायरल संक्रमण',
        'pa': 'ਆਮ ਵਾਇਰਲ ਇਨਫੈਕਸ਼ਨ',
        'en': 'Common viral infection',
      },
      'Requires immediate attention': {
        'hi': 'तुरंत ध्यान देने की आवश्यकता',
        'pa': 'ਤੁਰੰਤ ਧਿਆਨ ਦੀ ਲੋੜ',
        'en': 'Requires immediate attention',
      },
      'Please consult a doctor for proper diagnosis': {
        'hi': 'उचित निदान के लिए डॉक्टर से सलाह लें',
        'pa': 'ਸਹੀ ਨਿਦਾਨ ਲਈ ਡਾਕਟਰ ਨਾਲ ਸਲਾਹ ਕਰੋ',
        'en': 'Please consult a doctor for proper diagnosis',
      },
    };

    return translations[description]?[language] ?? description;
  }

  /// Save analysis results to database
  Future<void> _saveAnalysisToDatabase({
    required String patientId,
    required String symptomsText,
    required String language,
    required Map<String, dynamic> analysisResult,
  }) async {
    try {
      await _supabase.from('symptom_analyses').insert({
        'patient_id': patientId,
        'symptoms_text': symptomsText,
        'language': language,
        'analysis_result': analysisResult,
        'confidence_score': analysisResult['confidenceScore'] ?? 0.5,
        'recommended_specialist':
            analysisResult['recommendedSpecialist'] ?? 'General Medicine',
        'urgency_level': analysisResult['urgencyLevel'] ?? 'low',
        'created_at': DateTime.now().toIso8601String(),
      });

      print('✅ Symptom analysis saved to database');
    } catch (e) {
      print('⚠️ Failed to save analysis to database: $e');
      // Non-critical error, continue with analysis
    }
  }

  /// Get previous symptom analyses for a patient
  Future<List<SymptomAnalysis>> getPatientAnalysisHistory(
      String patientId) async {
    try {
      final response = await _supabase
          .from('symptom_analyses')
          .select()
          .eq('patient_id', patientId)
          .order('created_at', ascending: false)
          .limit(10);

      return response
          .map<SymptomAnalysis>(
              (data) => SymptomAnalysis.fromDatabaseJson(data))
          .toList();
    } catch (e) {
      print('❌ Error fetching analysis history: $e');
      return [];
    }
  }

  /// Get recommended doctors based on analysis
  Future<List<String>> getRecommendedDoctors({
    required String specialization,
    String? location,
  }) async {
    try {
      final query = _supabase
          .from('doctors')
          .select('id, full_name, specialization, rating')
          .eq('specialization', specialization)
          .eq('is_available', true);

      if (location != null) {
        // Add location-based filtering if needed
        query.ilike('city', '%$location%');
      }

      final response = await query.order('rating', ascending: false).limit(5);

      return response
          .map<String>((doctor) => doctor['full_name'] as String)
          .toList();
    } catch (e) {
      print('❌ Error fetching recommended doctors: $e');
      return [];
    }
  }

  /// Check if AI service is available
  Future<bool> checkAIServiceStatus() async {
    try {
      final response = await _supabase.functions.invoke(
        'check-ai-status',
        body: {'timestamp': DateTime.now().toIso8601String()},
      );

      return response.data?['status'] == 'healthy';
    } catch (e) {
      print('⚠️ AI service check failed: $e');
      return false;
    }
  }
}

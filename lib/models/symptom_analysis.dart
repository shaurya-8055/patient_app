import 'package:json_annotation/json_annotation.dart';

part 'symptom_analysis.g.dart';

/// Medical condition detected from symptom analysis
@JsonSerializable()
class MedicalCondition {
  final String name;
  final double confidence;
  final String description;
  final String severity; // 'low', 'medium', 'high', 'critical'
  final List<String>? symptoms;
  final String? treatmentAdvice;

  const MedicalCondition({
    required this.name,
    required this.confidence,
    required this.description,
    required this.severity,
    this.symptoms,
    this.treatmentAdvice,
  });

  factory MedicalCondition.fromJson(Map<String, dynamic> json) =>
      _$MedicalConditionFromJson(json);

  Map<String, dynamic> toJson() => _$MedicalConditionToJson(this);

  @override
  String toString() => 'MedicalCondition(name: $name, confidence: $confidence)';
}

/// Doctor recommendation based on symptom analysis
@JsonSerializable()
class DoctorRecommendation {
  final String specialization;
  final String reason;
  final String urgency; // 'routine', 'soon', 'urgent', 'emergency'
  final List<String>? preferredDoctors;
  final Map<String, dynamic>? additionalNotes;

  const DoctorRecommendation({
    required this.specialization,
    required this.reason,
    required this.urgency,
    this.preferredDoctors,
    this.additionalNotes,
  });

  factory DoctorRecommendation.fromJson(Map<String, dynamic> json) =>
      _$DoctorRecommendationFromJson(json);

  Map<String, dynamic> toJson() => _$DoctorRecommendationToJson(this);

  @override
  String toString() =>
      'DoctorRecommendation(specialization: $specialization, urgency: $urgency)';
}

/// Next steps recommendation for patient
@JsonSerializable()
class NextStepsRecommendation {
  final List<String> immediateActions;
  final List<String>? homeRemedies;
  final List<String>? warningSignsToWatch;
  final String? followUpTimeframe;
  final bool requiresEmergencyCare;

  const NextStepsRecommendation({
    required this.immediateActions,
    this.homeRemedies,
    this.warningSignsToWatch,
    this.followUpTimeframe,
    this.requiresEmergencyCare = false,
  });

  factory NextStepsRecommendation.fromJson(Map<String, dynamic> json) =>
      _$NextStepsRecommendationFromJson(json);

  Map<String, dynamic> toJson() => _$NextStepsRecommendationToJson(this);
}

/// Complete symptom analysis result
@JsonSerializable()
class SymptomAnalysis {
  final String id;
  final String patientId;
  final String symptomsText;
  final String language; // 'en', 'hi', 'pa'
  final List<MedicalCondition> conditions;
  final String urgencyLevel; // 'low', 'medium', 'high', 'critical'
  final String recommendedSpecialist;
  final double confidenceScore; // 0.0 to 1.0
  final DateTime analysisTimestamp;
  final DoctorRecommendation? doctorRecommendation;
  final NextStepsRecommendation? nextSteps;
  final bool isRuleBasedFallback;
  final Map<String, dynamic>? additionalMetadata;

  const SymptomAnalysis({
    required this.id,
    required this.patientId,
    required this.symptomsText,
    required this.language,
    required this.conditions,
    required this.urgencyLevel,
    required this.recommendedSpecialist,
    required this.confidenceScore,
    required this.analysisTimestamp,
    this.doctorRecommendation,
    this.nextSteps,
    this.isRuleBasedFallback = false,
    this.additionalMetadata,
  });

  factory SymptomAnalysis.fromJson(Map<String, dynamic> json) =>
      _$SymptomAnalysisFromJson(json);

  Map<String, dynamic> toJson() => _$SymptomAnalysisToJson(this);

  /// Create from database JSON (different structure)
  factory SymptomAnalysis.fromDatabaseJson(Map<String, dynamic> json) {
    final analysisResult =
        json['analysis_result'] as Map<String, dynamic>? ?? {};

    return SymptomAnalysis(
      id: json['id']?.toString() ?? '',
      patientId: json['patient_id']?.toString() ?? '',
      symptomsText: json['symptoms_text']?.toString() ?? '',
      language: json['language']?.toString() ?? 'en',
      conditions: (analysisResult['conditions'] as List<dynamic>?)
              ?.map((c) => MedicalCondition.fromJson(c as Map<String, dynamic>))
              .toList() ??
          [],
      urgencyLevel: json['urgency_level']?.toString() ?? 'low',
      recommendedSpecialist:
          json['recommended_specialist']?.toString() ?? 'General Medicine',
      confidenceScore: (json['confidence_score'] as num?)?.toDouble() ?? 0.5,
      analysisTimestamp: DateTime.parse(
          json['created_at']?.toString() ?? DateTime.now().toIso8601String()),
      doctorRecommendation: analysisResult['doctorRecommendation'] != null
          ? DoctorRecommendation.fromJson(
              analysisResult['doctorRecommendation'] as Map<String, dynamic>)
          : null,
      nextSteps: analysisResult['nextSteps'] != null
          ? NextStepsRecommendation.fromJson(
              analysisResult['nextSteps'] as Map<String, dynamic>)
          : null,
      isRuleBasedFallback:
          analysisResult['isRuleBasedFallback'] as bool? ?? false,
      additionalMetadata:
          analysisResult['additionalMetadata'] as Map<String, dynamic>?,
    );
  }

  /// Get primary condition (highest confidence)
  MedicalCondition? get primaryCondition {
    if (conditions.isEmpty) return null;

    return conditions.reduce((a, b) => a.confidence > b.confidence ? a : b);
  }

  /// Check if this analysis indicates emergency
  bool get isEmergency =>
      urgencyLevel == 'critical' || nextSteps?.requiresEmergencyCare == true;

  /// Get severity color for UI
  String get severityColor {
    switch (urgencyLevel) {
      case 'critical':
        return '#FF0000'; // Red
      case 'high':
        return '#FF6600'; // Orange
      case 'medium':
        return '#FFAA00'; // Yellow
      case 'low':
      default:
        return '#00AA00'; // Green
    }
  }

  /// Get localized urgency text
  String getLocalizedUrgency(String language) {
    final translations = {
      'critical': {'en': 'Critical', 'hi': 'गंभीर', 'pa': 'ਗੰਭੀਰ'},
      'high': {'en': 'High', 'hi': 'उच्च', 'pa': 'ਉੱਚ'},
      'medium': {'en': 'Medium', 'hi': 'मध्यम', 'pa': 'ਮਧਿਅਮ'},
      'low': {'en': 'Low', 'hi': 'कम', 'pa': 'ਘੱਟ'},
    };

    return translations[urgencyLevel]?[language] ?? urgencyLevel;
  }

  /// Create a copy with updated fields
  SymptomAnalysis copyWith({
    String? id,
    String? patientId,
    String? symptomsText,
    String? language,
    List<MedicalCondition>? conditions,
    String? urgencyLevel,
    String? recommendedSpecialist,
    double? confidenceScore,
    DateTime? analysisTimestamp,
    DoctorRecommendation? doctorRecommendation,
    NextStepsRecommendation? nextSteps,
    bool? isRuleBasedFallback,
    Map<String, dynamic>? additionalMetadata,
  }) {
    return SymptomAnalysis(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      symptomsText: symptomsText ?? this.symptomsText,
      language: language ?? this.language,
      conditions: conditions ?? this.conditions,
      urgencyLevel: urgencyLevel ?? this.urgencyLevel,
      recommendedSpecialist:
          recommendedSpecialist ?? this.recommendedSpecialist,
      confidenceScore: confidenceScore ?? this.confidenceScore,
      analysisTimestamp: analysisTimestamp ?? this.analysisTimestamp,
      doctorRecommendation: doctorRecommendation ?? this.doctorRecommendation,
      nextSteps: nextSteps ?? this.nextSteps,
      isRuleBasedFallback: isRuleBasedFallback ?? this.isRuleBasedFallback,
      additionalMetadata: additionalMetadata ?? this.additionalMetadata,
    );
  }

  @override
  String toString() =>
      'SymptomAnalysis(id: $id, urgency: $urgencyLevel, conditions: ${conditions.length})';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SymptomAnalysis &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

/// Conversation state for multi-turn symptom analysis
@JsonSerializable()
class SymptomConversation {
  final String id;
  final String patientId;
  final String language;
  final List<ConversationTurn> turns;
  final DateTime startedAt;
  final DateTime? completedAt;
  final SymptomAnalysis? finalAnalysis;
  final ConversationStatus status;

  const SymptomConversation({
    required this.id,
    required this.patientId,
    required this.language,
    required this.turns,
    required this.startedAt,
    this.completedAt,
    this.finalAnalysis,
    this.status = ConversationStatus.inProgress,
  });

  factory SymptomConversation.fromJson(Map<String, dynamic> json) =>
      _$SymptomConversationFromJson(json);

  Map<String, dynamic> toJson() => _$SymptomConversationToJson(this);

  /// Add a new turn to the conversation
  SymptomConversation addTurn(ConversationTurn turn) {
    return copyWith(turns: [...turns, turn]);
  }

  /// Complete the conversation with final analysis
  SymptomConversation complete(SymptomAnalysis analysis) {
    return copyWith(
      finalAnalysis: analysis,
      completedAt: DateTime.now(),
      status: ConversationStatus.completed,
    );
  }

  SymptomConversation copyWith({
    String? id,
    String? patientId,
    String? language,
    List<ConversationTurn>? turns,
    DateTime? startedAt,
    DateTime? completedAt,
    SymptomAnalysis? finalAnalysis,
    ConversationStatus? status,
  }) {
    return SymptomConversation(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      language: language ?? this.language,
      turns: turns ?? this.turns,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      finalAnalysis: finalAnalysis ?? this.finalAnalysis,
      status: status ?? this.status,
    );
  }
}

/// Individual turn in symptom analysis conversation
@JsonSerializable()
class ConversationTurn {
  final String id;
  final TurnType type; // question or answer
  final String content;
  final DateTime timestamp;
  final Map<String, dynamic>? metadata;

  const ConversationTurn({
    required this.id,
    required this.type,
    required this.content,
    required this.timestamp,
    this.metadata,
  });

  factory ConversationTurn.fromJson(Map<String, dynamic> json) =>
      _$ConversationTurnFromJson(json);

  Map<String, dynamic> toJson() => _$ConversationTurnToJson(this);
}

/// Conversation status enum
enum ConversationStatus {
  @JsonValue('in_progress')
  inProgress,
  @JsonValue('completed')
  completed,
  @JsonValue('abandoned')
  abandoned,
  @JsonValue('error')
  error,
}

/// Turn type enum
enum TurnType {
  @JsonValue('question')
  question,
  @JsonValue('answer')
  answer,
  @JsonValue('clarification')
  clarification,
}

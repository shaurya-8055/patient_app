// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'symptom_analysis.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MedicalCondition _$MedicalConditionFromJson(Map<String, dynamic> json) =>
    MedicalCondition(
      name: json['name'] as String,
      confidence: (json['confidence'] as num).toDouble(),
      description: json['description'] as String,
      severity: json['severity'] as String,
      symptoms: (json['symptoms'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      treatmentAdvice: json['treatmentAdvice'] as String?,
    );

Map<String, dynamic> _$MedicalConditionToJson(MedicalCondition instance) =>
    <String, dynamic>{
      'name': instance.name,
      'confidence': instance.confidence,
      'description': instance.description,
      'severity': instance.severity,
      'symptoms': instance.symptoms,
      'treatmentAdvice': instance.treatmentAdvice,
    };

DoctorRecommendation _$DoctorRecommendationFromJson(
  Map<String, dynamic> json,
) => DoctorRecommendation(
  specialization: json['specialization'] as String,
  reason: json['reason'] as String,
  urgency: json['urgency'] as String,
  preferredDoctors: (json['preferredDoctors'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  additionalNotes: json['additionalNotes'] as Map<String, dynamic>?,
);

Map<String, dynamic> _$DoctorRecommendationToJson(
  DoctorRecommendation instance,
) => <String, dynamic>{
  'specialization': instance.specialization,
  'reason': instance.reason,
  'urgency': instance.urgency,
  'preferredDoctors': instance.preferredDoctors,
  'additionalNotes': instance.additionalNotes,
};

NextStepsRecommendation _$NextStepsRecommendationFromJson(
  Map<String, dynamic> json,
) => NextStepsRecommendation(
  immediateActions: (json['immediateActions'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  homeRemedies: (json['homeRemedies'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  warningSignsToWatch: (json['warningSignsToWatch'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  followUpTimeframe: json['followUpTimeframe'] as String?,
  requiresEmergencyCare: json['requiresEmergencyCare'] as bool? ?? false,
);

Map<String, dynamic> _$NextStepsRecommendationToJson(
  NextStepsRecommendation instance,
) => <String, dynamic>{
  'immediateActions': instance.immediateActions,
  'homeRemedies': instance.homeRemedies,
  'warningSignsToWatch': instance.warningSignsToWatch,
  'followUpTimeframe': instance.followUpTimeframe,
  'requiresEmergencyCare': instance.requiresEmergencyCare,
};

SymptomAnalysis _$SymptomAnalysisFromJson(Map<String, dynamic> json) =>
    SymptomAnalysis(
      id: json['id'] as String,
      patientId: json['patientId'] as String,
      symptomsText: json['symptomsText'] as String,
      language: json['language'] as String,
      conditions: (json['conditions'] as List<dynamic>)
          .map((e) => MedicalCondition.fromJson(e as Map<String, dynamic>))
          .toList(),
      urgencyLevel: json['urgencyLevel'] as String,
      recommendedSpecialist: json['recommendedSpecialist'] as String,
      confidenceScore: (json['confidenceScore'] as num).toDouble(),
      analysisTimestamp: DateTime.parse(json['analysisTimestamp'] as String),
      doctorRecommendation: json['doctorRecommendation'] == null
          ? null
          : DoctorRecommendation.fromJson(
              json['doctorRecommendation'] as Map<String, dynamic>,
            ),
      nextSteps: json['nextSteps'] == null
          ? null
          : NextStepsRecommendation.fromJson(
              json['nextSteps'] as Map<String, dynamic>,
            ),
      isRuleBasedFallback: json['isRuleBasedFallback'] as bool? ?? false,
      additionalMetadata: json['additionalMetadata'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$SymptomAnalysisToJson(SymptomAnalysis instance) =>
    <String, dynamic>{
      'id': instance.id,
      'patientId': instance.patientId,
      'symptomsText': instance.symptomsText,
      'language': instance.language,
      'conditions': instance.conditions,
      'urgencyLevel': instance.urgencyLevel,
      'recommendedSpecialist': instance.recommendedSpecialist,
      'confidenceScore': instance.confidenceScore,
      'analysisTimestamp': instance.analysisTimestamp.toIso8601String(),
      'doctorRecommendation': instance.doctorRecommendation,
      'nextSteps': instance.nextSteps,
      'isRuleBasedFallback': instance.isRuleBasedFallback,
      'additionalMetadata': instance.additionalMetadata,
    };

SymptomConversation _$SymptomConversationFromJson(Map<String, dynamic> json) =>
    SymptomConversation(
      id: json['id'] as String,
      patientId: json['patientId'] as String,
      language: json['language'] as String,
      turns: (json['turns'] as List<dynamic>)
          .map((e) => ConversationTurn.fromJson(e as Map<String, dynamic>))
          .toList(),
      startedAt: DateTime.parse(json['startedAt'] as String),
      completedAt: json['completedAt'] == null
          ? null
          : DateTime.parse(json['completedAt'] as String),
      finalAnalysis: json['finalAnalysis'] == null
          ? null
          : SymptomAnalysis.fromJson(
              json['finalAnalysis'] as Map<String, dynamic>,
            ),
      status:
          $enumDecodeNullable(_$ConversationStatusEnumMap, json['status']) ??
          ConversationStatus.inProgress,
    );

Map<String, dynamic> _$SymptomConversationToJson(
  SymptomConversation instance,
) => <String, dynamic>{
  'id': instance.id,
  'patientId': instance.patientId,
  'language': instance.language,
  'turns': instance.turns,
  'startedAt': instance.startedAt.toIso8601String(),
  'completedAt': instance.completedAt?.toIso8601String(),
  'finalAnalysis': instance.finalAnalysis,
  'status': _$ConversationStatusEnumMap[instance.status]!,
};

const _$ConversationStatusEnumMap = {
  ConversationStatus.inProgress: 'in_progress',
  ConversationStatus.completed: 'completed',
  ConversationStatus.abandoned: 'abandoned',
  ConversationStatus.error: 'error',
};

ConversationTurn _$ConversationTurnFromJson(Map<String, dynamic> json) =>
    ConversationTurn(
      id: json['id'] as String,
      type: $enumDecode(_$TurnTypeEnumMap, json['type']),
      content: json['content'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      metadata: json['metadata'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$ConversationTurnToJson(ConversationTurn instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': _$TurnTypeEnumMap[instance.type]!,
      'content': instance.content,
      'timestamp': instance.timestamp.toIso8601String(),
      'metadata': instance.metadata,
    };

const _$TurnTypeEnumMap = {
  TurnType.question: 'question',
  TurnType.answer: 'answer',
  TurnType.clarification: 'clarification',
};

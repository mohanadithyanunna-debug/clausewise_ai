class AnalysisResult {
  final String documentName;
  final String summary;
  final String riskLevel;
  final int riskScore;
  final int authenticityScore;
  final List<String> keyPoints;
  final List<String> redFlags;
  final List<ClauseExplanation> clauses;
  final String disclaimer;
  final DateTime createdAt;

  const AnalysisResult({
    required this.documentName, required this.summary, required this.riskLevel,
    required this.riskScore, required this.authenticityScore, required this.keyPoints,
    required this.redFlags, required this.clauses, required this.disclaimer,
    required this.createdAt,
  });

  factory AnalysisResult.fromJson(Map<String, dynamic> json, {String name = 'Document'}) {
    List<String> strings(dynamic value) => value is List ? value.map((e) => e.toString()).toList() : <String>[];
    final rawClauses = json['clauses'] is List ? json['clauses'] as List : const [];
    return AnalysisResult(
      documentName: name,
      summary: json['summary']?.toString() ?? 'No summary was returned.',
      riskLevel: json['risk_level']?.toString() ?? 'Unrated',
      riskScore: _score(json['risk_score'], 0),
      authenticityScore: _score(json['authenticity_score'], 0),
      keyPoints: strings(json['key_points']),
      redFlags: strings(json['red_flags']),
      clauses: rawClauses.whereType<Map>().map((e) => ClauseExplanation.fromJson(Map<String, dynamic>.from(e))).toList(),
      disclaimer: json['disclaimer']?.toString() ?? 'AI-generated information is not legal advice. Have important documents reviewed by a qualified lawyer.',
      createdAt: DateTime.now(),
    );
  }

  static int _score(dynamic value, int fallback) {
    final n = value is num ? value.toInt() : int.tryParse('$value');
    return (n ?? fallback).clamp(0, 100);
  }

  Map<String, dynamic> toJson() => {
    'document_name': documentName, 'summary': summary, 'risk_level': riskLevel,
    'risk_score': riskScore, 'authenticity_score': authenticityScore,
    'key_points': keyPoints, 'red_flags': redFlags,
    'clauses': clauses.map((e) => e.toJson()).toList(), 'disclaimer': disclaimer,
    'created_at': createdAt.toIso8601String(),
  };

  factory AnalysisResult.fromStored(Map<String, dynamic> json) {
    final result = AnalysisResult.fromJson(json, name: json['document_name']?.toString() ?? 'Document');
    return AnalysisResult(
      documentName: result.documentName, summary: result.summary, riskLevel: result.riskLevel,
      riskScore: result.riskScore, authenticityScore: result.authenticityScore,
      keyPoints: result.keyPoints, redFlags: result.redFlags, clauses: result.clauses,
      disclaimer: result.disclaimer, createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
    );
  }
}

class ClauseExplanation {
  final String original;
  final String plainEnglish;
  final String risk;
  const ClauseExplanation({required this.original, required this.plainEnglish, required this.risk});
  factory ClauseExplanation.fromJson(Map<String, dynamic> json) => ClauseExplanation(
    original: json['original']?.toString() ?? '',
    plainEnglish: json['plain_english']?.toString() ?? '',
    risk: json['risk']?.toString() ?? 'Unclear',
  );
  Map<String, dynamic> toJson() => {'original': original, 'plain_english': plainEnglish, 'risk': risk};
}

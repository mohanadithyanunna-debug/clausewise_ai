import 'dart:convert';
import 'dart:io';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/analysis_result.dart';

class AiService {
  AiService(this.apiKey);
  final String apiKey;

  Future<AnalysisResult> analyze(File file, {required String language}) async {
    if (apiKey.trim().isEmpty || apiKey.contains('PASTE_YOUR')) {
      throw Exception('Gemini API key is missing. Create a .env file and add GEMINI_API_KEY. See README.md.');
    }
    final ext = file.path.split('.').last.toLowerCase();
    final mime = switch (ext) {
      'pdf' => 'application/pdf', 'png' => 'image/png', 'webp' => 'image/webp',
      'jpg' || 'jpeg' => 'image/jpeg', 'heic' || 'heif' => 'image/heic',
      _ => throw Exception('Unsupported file type. Please choose a PDF, JPG, PNG or WEBP image.'),
    };
    final bytes = await file.readAsBytes();
    if (bytes.length > 18 * 1024 * 1024) throw Exception('File is larger than 18 MB. Please choose a smaller document.');

    final model = GenerativeModel(
      model: 'gemini-2.5-flash', apiKey: apiKey,
      generationConfig: GenerationConfig(responseMimeType: 'application/json', temperature: 0.2),
      systemInstruction: Content.system('''You are ClauseWise, a careful legal-document explainer. You are not a lawyer. Never claim that a document is authentic or forged with certainty. Distinguish visible evidence from uncertainty. Do not invent clauses, signatures, stamps, dates, or facts. Explain risks in plain language, avoid definitive legal conclusions, and encourage professional review for consequential decisions.'''),
    );
    final prompt = '''Analyze the attached legal document and respond ONLY as valid JSON with this schema:
{"summary":"plain-language overview","risk_level":"Low, Medium, or High","risk_score":0,"authenticity_score":0,"key_points":["..."],"red_flags":["..."],"clauses":[{"original":"quoted or closely transcribed clause","plain_english":"simple explanation","risk":"Low, Medium, or High"}],"disclaimer":"..."}
Scores are 0-100. risk_score is a heuristic indicator of potential contractual risk, not a legal determination. authenticity_score is a confidence indicator based only on visible/document-provided evidence; if authenticity cannot be assessed, use 0 and explain uncertainty. Do not infer authenticity from appearance alone. Include up to 6 useful clauses. Write all explanatory fields in $language. If the document is unreadable or not legal, state that clearly in summary and avoid fabricated analysis.''';
    final response = await model.generateContent([Content.multi([TextPart(prompt), DataPart(mime, bytes)])]);
    final raw = response.text;
    if (raw == null || raw.trim().isEmpty) throw Exception('The AI returned an empty response. Try again.');
    final decoded = jsonDecode(raw.trim());
    if (decoded is! Map<String, dynamic>) throw Exception('The AI response had an unexpected format.');
    return AnalysisResult.fromJson(decoded, name: file.uri.pathSegments.last);
  }

  Future<String> ask(AnalysisResult result, String question) async {
    if (apiKey.trim().isEmpty || apiKey.contains('PASTE_YOUR')) throw Exception('Add your Gemini API key in .env to use the assistant.');
    final model = GenerativeModel(model: 'gemini-2.5-flash', apiKey: apiKey,
      systemInstruction: Content.system('You are a plain-language legal document explainer. Answer only from the supplied analysis. State uncertainty, do not invent facts, and do not present yourself as a lawyer.'));
    final context = 'Document: ${result.documentName}\nSummary: ${result.summary}\nRed flags: ${result.redFlags.join('; ')}\nKey points: ${result.keyPoints.join('; ')}';
    final response = await model.generateContent([Content.text('$context\n\nUser question: $question')]);
    return response.text ?? 'I could not generate an answer. Please try again.';
  }
}

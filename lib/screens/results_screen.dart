import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../models/analysis_result.dart';
import '../services/ai_service.dart';
import '../services/vault_service.dart';
import 'chat_screen.dart';

class ResultsScreen extends StatefulWidget {
  const ResultsScreen({super.key, required this.result, required this.ai});
  final AnalysisResult result; final AiService ai;
  @override State<ResultsScreen> createState() => _ResultsScreenState();
}
class _ResultsScreenState extends State<ResultsScreen> {
  final _vault = VaultService(); final _tts = FlutterTts(); bool _saved = false;
  Color get _riskColor => widget.result.riskScore >= 70 ? const Color(0xFFB54735) : widget.result.riskScore >= 35 ? const Color(0xFFB7791F) : const Color(0xFF25815E);
  Future<void> _save() async { await _vault.save(widget.result); if (!mounted) return; setState(() => _saved = true); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Analysis saved to your library.'))); }
  String _report() => 'ClauseWise AI – Document Analysis\n\nDocument: ${widget.result.documentName}\nRisk: ${widget.result.riskLevel} (${widget.result.riskScore}/100)\n\nSummary\n${widget.result.summary}\n\nKey points\n${widget.result.keyPoints.map((e) => '• $e').join('\n')}\n\nPotential red flags\n${widget.result.redFlags.map((e) => '• $e').join('\n')}\n\nDisclaimer: ${widget.result.disclaimer}';
  @override void dispose() { _tts.stop(); super.dispose(); }
  @override Widget build(BuildContext context) {
    final r = widget.result;
    return Scaffold(appBar: AppBar(title: const Text('Analysis report'), actions: [IconButton(onPressed: () => SharePlus.instance.share(ShareParams(text: _report())), icon: const Icon(Icons.ios_share_rounded), tooltip: 'Share report')]),
      body: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 30), children: [
        Text(r.documentName, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, color: Color(0xFF68766E))), const SizedBox(height: 15),
        Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: const Color(0xFF153D31), borderRadius: BorderRadius.circular(22)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('INDICATIVE RISK OVERVIEW', style: TextStyle(color: Color(0xFFBDE8D5), fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1)), const SizedBox(height: 16), Row(crossAxisAlignment: CrossAxisAlignment.end, children: [Text('${r.riskScore}', style: const TextStyle(color: Colors.white, fontSize: 47, fontWeight: FontWeight.w800, height: 1)), const Padding(padding: EdgeInsets.only(bottom: 7), child: Text('/100', style: TextStyle(color: Color(0xFFBDE8D5), fontSize: 15))), const Spacer(), Container(padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8), decoration: BoxDecoration(color: _riskColor, borderRadius: BorderRadius.circular(30)), child: Text(r.riskLevel.toUpperCase(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 11)))]), const SizedBox(height: 14), ClipRRect(borderRadius: BorderRadius.circular(20), child: LinearProgressIndicator(value: r.riskScore / 100, minHeight: 8, backgroundColor: Colors.white24, color: _riskColor)), const SizedBox(height: 12), const Text('A heuristic indicator to help prioritize review. It is not a legal assessment.', style: TextStyle(color: Color(0xFFD0E1D9), fontSize: 11, height: 1.4))])),
        const SizedBox(height: 17),
        _Section(title: 'Plain-language summary', child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(r.summary, style: const TextStyle(fontSize: 14, height: 1.6)), Align(alignment: Alignment.centerRight, child: TextButton.icon(onPressed: () async { await _tts.speak(r.summary); }, icon: const Icon(Icons.volume_up_outlined, size: 18), label: const Text('Read aloud')))])),
        if (r.keyPoints.isNotEmpty) _Section(title: 'Key points', child: Column(children: r.keyPoints.map((e) => _Bullet(text: e, icon: Icons.check_circle_outline, color: const Color(0xFF25815E))).toList())),
        if (r.redFlags.isNotEmpty) _Section(title: 'Potential red flags', child: Column(children: r.redFlags.map((e) => _Bullet(text: e, icon: Icons.warning_amber_rounded, color: const Color(0xFFB7791F))).toList())) else _Section(title: 'Potential red flags', child: const Text('No specific red flags were returned. This does not mean the document is risk-free.')),
        _Section(title: 'Authenticity evidence', child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(children: [Text('${r.authenticityScore}/100', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)), const SizedBox(width: 10), const Expanded(child: Text('Evidence confidence indicator', style: TextStyle(color: Color(0xFF68766E), fontSize: 12)))]), const SizedBox(height: 7), const Text('This score is not proof of authenticity. A document’s origin and signatures require independent verification.', style: TextStyle(fontSize: 12, height: 1.5))])),
        if (r.clauses.isNotEmpty) _Section(title: 'Clause-by-clause explanations', child: Column(children: r.clauses.map((c) => ExpansionTile(title: Text(c.risk.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 11)), subtitle: Text(c.original, maxLines: 2, overflow: TextOverflow.ellipsis), childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 15), children: [Align(alignment: Alignment.centerLeft, child: Text(c.plainEnglish, style: const TextStyle(height: 1.5)))] )).toList())),
        const SizedBox(height: 8),
        FilledButton.icon(onPressed: _saved ? null : _save, icon: Icon(_saved ? Icons.check : Icons.bookmark_add_outlined), label: Text(_saved ? 'Saved to library' : 'Save analysis'), style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52), backgroundColor: const Color(0xFF176B52))),
        const SizedBox(height: 10), OutlinedButton.icon(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(result: r, ai: widget.ai))), icon: const Icon(Icons.chat_bubble_outline_rounded), label: const Text('Ask ClauseWise about this document'), style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52))),
        const SizedBox(height: 18), Text(r.disclaimer, style: const TextStyle(fontSize: 11, color: Color(0xFF7B877F), height: 1.5)),
      ]));
  }
}
class _Section extends StatelessWidget { const _Section({required this.title, required this.child}); final String title; final Widget child; @override Widget build(BuildContext context) => Container(margin: const EdgeInsets.only(bottom: 13), padding: const EdgeInsets.all(17), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFE7ECE7))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)), const SizedBox(height: 12), child])); }
class _Bullet extends StatelessWidget { const _Bullet({required this.text, required this.icon, required this.color}); final String text; final IconData icon; final Color color; @override Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: 11), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(icon, size: 18, color: color), const SizedBox(width: 10), Expanded(child: Text(text, style: const TextStyle(fontSize: 13, height: 1.45)))])); }

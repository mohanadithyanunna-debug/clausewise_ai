import 'package:flutter/material.dart';
import '../models/analysis_result.dart';
import '../services/vault_service.dart';
import '../services/ai_service.dart';
import 'results_screen.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class VaultScreen extends StatefulWidget { const VaultScreen({super.key}); @override State<VaultScreen> createState() => _VaultScreenState(); }
class _VaultScreenState extends State<VaultScreen> {
  final _vault = VaultService(); late Future<List<AnalysisResult>> _future;
  @override void initState() { super.initState(); _future = _vault.load(); }
  Future<void> _refresh() async { setState(() => _future = _vault.load()); }
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Saved analyses')), body: FutureBuilder<List<AnalysisResult>>(future: _future, builder: (context, snapshot) {
    if (snapshot.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
    final docs = snapshot.data ?? [];
    if (docs.isEmpty) return const Center(child: Padding(padding: EdgeInsets.all(30), child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.folder_open_outlined, size: 48, color: Color(0xFF91A097)), SizedBox(height: 13), Text('Your library is empty', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)), SizedBox(height: 6), Text('Analyze a document and save its report to find it here.', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF68766E)))])));
    return ListView.builder(padding: const EdgeInsets.all(17), itemCount: docs.length, itemBuilder: (context, index) { final doc = docs[index]; final color = doc.riskScore >= 70 ? const Color(0xFFB54735) : doc.riskScore >= 35 ? const Color(0xFFB7791F) : const Color(0xFF25815E); return Card(color: Colors.white, elevation: 0, margin: const EdgeInsets.only(bottom: 11), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17), side: const BorderSide(color: Color(0xFFE7ECE7))), child: ListTile(contentPadding: const EdgeInsets.all(15), leading: CircleAvatar(backgroundColor: color.withValues(alpha: .12), child: Icon(Icons.description_outlined, color: color)), title: Text(doc.documentName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800)), subtitle: Padding(padding: const EdgeInsets.only(top: 5), child: Text('${doc.riskLevel} risk • ${doc.createdAt.toLocal().toString().split('.').first}', style: const TextStyle(fontSize: 11))), trailing: PopupMenuButton<String>(onSelected: (v) async { if (v == 'delete') { await _vault.deleteAt(index); _refresh(); } }, itemBuilder: (_) => const [PopupMenuItem(value: 'delete', child: Text('Delete'))]), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ResultsScreen(result: doc, ai: AiService(dotenv.env['GEMINI_API_KEY'] ?? ''))))); });
  }));
}

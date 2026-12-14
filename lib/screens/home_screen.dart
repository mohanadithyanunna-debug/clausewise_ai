import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:image_picker/image_picker.dart';
import '../models/analysis_result.dart';
import '../services/ai_service.dart';
import 'results_screen.dart';
import 'vault_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _busy = false;
  String _language = 'English';
  final _ai = AiService(dotenv.env['GEMINI_API_KEY'] ?? '');
  final _picker = ImagePicker();
  final _languages = const ['English', 'Telugu', 'Hindi', 'Spanish', 'French', 'Arabic'];

  Future<void> _choosePdf() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['pdf'], withData: false);
    if (result?.files.single.path != null) await _analyze(File(result!.files.single.path!));
  }
  Future<void> _chooseImage(ImageSource source) async {
    final picked = await _picker.pickImage(source: source, imageQuality: 90);
    if (picked != null) await _analyze(File(picked.path));
  }
  Future<void> _analyze(File file) async {
    setState(() => _busy = true);
    try {
      final AnalysisResult result = await _ai.analyze(file, language: _language);
      if (!mounted) return;
      await Navigator.push(context, MaterialPageRoute(builder: (_) => ResultsScreen(result: result, ai: _ai)));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))));
    } finally { if (mounted) setState(() => _busy = false); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: _busy ? _loading() : CustomScrollView(slivers: [
        SliverPadding(padding: const EdgeInsets.fromLTRB(22, 18, 22, 28), sliver: SliverList(delegate: SliverChildListDelegate([
          Row(children: [
            Container(width: 42, height: 42, decoration: BoxDecoration(color: const Color(0xFF176B52), borderRadius: BorderRadius.circular(14)), child: const Icon(Icons.balance_rounded, color: Colors.white)),
            const SizedBox(width: 11), const Text('ClauseWise', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 21, letterSpacing: -0.5)),
            const Spacer(), IconButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const VaultScreen())), icon: const Icon(Icons.folder_open_rounded), tooltip: 'My library'),
          ]),
          const SizedBox(height: 30),
          Container(padding: const EdgeInsets.all(23), decoration: BoxDecoration(color: const Color(0xFF153D31), borderRadius: BorderRadius.circular(26)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7), decoration: BoxDecoration(color: Colors.white.withValues(alpha: .12), borderRadius: BorderRadius.circular(30)), child: const Text('YOUR DOCUMENT, MADE CLEAR', style: TextStyle(color: Color(0xFFBDE8D5), fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.1)),
            const SizedBox(height: 20), const Text('Understand what\nyou’re signing.', style: TextStyle(color: Colors.white, fontSize: 31, height: 1.12, fontWeight: FontWeight.w800, letterSpacing: -1)),
            const SizedBox(height: 12), const Text('Turn complicated legal documents into clear, practical explanations.', style: TextStyle(color: Color(0xFFD0E1D9), height: 1.5, fontSize: 14)),
            const SizedBox(height: 20), Row(children: [const Icon(Icons.shield_outlined, color: Color(0xFFBDE8D5), size: 17), const SizedBox(width: 7), const Expanded(child: Text('Private analysis on your device session', style: TextStyle(color: Color(0xFFD0E1D9), fontSize: 12)))])
          ])),
          const SizedBox(height: 27),
          const Text('Start an analysis', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: -.4)),
          const SizedBox(height: 7), const Text('Upload a document or take a picture of it.', style: TextStyle(color: Color(0xFF68766E), fontSize: 13)),
          const SizedBox(height: 18),
          _UploadTile(icon: Icons.picture_as_pdf_rounded, title: 'Choose a PDF', subtitle: 'Best for contracts and agreements', onTap: _choosePdf, primary: true),
          const SizedBox(height: 11),
          Row(children: [Expanded(child: _SmallAction(icon: Icons.camera_alt_outlined, label: 'Use camera', onTap: () => _chooseImage(ImageSource.camera))), const SizedBox(width: 11), Expanded(child: _SmallAction(icon: Icons.photo_library_outlined, label: 'Photo library', onTap: () => _chooseImage(ImageSource.gallery)))]),
          const SizedBox(height: 23),
          Row(children: [const Text('Explain in', style: TextStyle(fontWeight: FontWeight.w700)), const Spacer(), DropdownButton<String>(value: _language, underline: const SizedBox(), borderRadius: BorderRadius.circular(14), items: _languages.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) => setState(() => _language = v ?? 'English'))]),
          const SizedBox(height: 19),
          Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: const Color(0xFFEAF2EC), borderRadius: BorderRadius.circular(18)), child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(Icons.lightbulb_outline_rounded, color: Color(0xFF176B52)), SizedBox(width: 11), Expanded(child: Text('You’ll get a plain-language summary, potential red flags, clause explanations and an indicative risk overview.', style: TextStyle(fontSize: 13, height: 1.45, color: Color(0xFF365548))))])),
          const SizedBox(height: 22),
          OutlinedButton.icon(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const VaultScreen())), icon: const Icon(Icons.bookmarks_outlined), label: const Text('Open saved analyses'), style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52), foregroundColor: const Color(0xFF176B52), side: const BorderSide(color: Color(0xFFB8CEC1)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)))),
          const SizedBox(height: 22), const Text('ClauseWise provides educational explanations, not legal advice. AI can make mistakes. Do not rely on it alone for legal decisions.', style: TextStyle(fontSize: 11, height: 1.45, color: Color(0xFF7B877F))),
        ])))
      ]))),
    );
  }

  Widget _loading() => Center(child: Padding(padding: const EdgeInsets.all(32), child: Column(mainAxisSize: MainAxisSize.min, children: [const SizedBox(width: 46, height: 46, child: CircularProgressIndicator(strokeWidth: 3)), const SizedBox(height: 24), const Text('Reading your document', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800)), const SizedBox(height: 8), const Text('Finding key terms and preparing a plain-language explanation. This may take a moment.', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF68766E), height: 1.5)), const SizedBox(height: 16), const Text('Please keep the app open.', style: TextStyle(fontSize: 12, color: Color(0xFF87928B)))])));
}

class _UploadTile extends StatelessWidget {
  const _UploadTile({required this.icon, required this.title, required this.subtitle, required this.onTap, this.primary = false});
  final IconData icon; final String title; final String subtitle; final VoidCallback onTap; final bool primary;
  @override Widget build(BuildContext context) => Material(color: primary ? const Color(0xFF176B52) : Colors.white, borderRadius: BorderRadius.circular(19), child: InkWell(borderRadius: BorderRadius.circular(19), onTap: onTap, child: Padding(padding: const EdgeInsets.all(17), child: Row(children: [Container(width: 46, height: 46, decoration: BoxDecoration(color: primary ? Colors.white.withValues(alpha: .14) : const Color(0xFFEAF2EC), borderRadius: BorderRadius.circular(14)), child: Icon(icon, color: primary ? Colors.white : const Color(0xFF176B52))), const SizedBox(width: 14), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: TextStyle(color: primary ? Colors.white : const Color(0xFF18251F), fontWeight: FontWeight.w800, fontSize: 15)), const SizedBox(height: 4), Text(subtitle, style: TextStyle(color: primary ? const Color(0xFFD0E1D9) : const Color(0xFF68766E), fontSize: 12))])), Icon(Icons.arrow_forward_rounded, color: primary ? Colors.white : const Color(0xFF176B52))]))));
}
class _SmallAction extends StatelessWidget {
  const _SmallAction({required this.icon, required this.label, required this.onTap}); final IconData icon; final String label; final VoidCallback onTap;
  @override Widget build(BuildContext context) => Material(color: Colors.white, borderRadius: BorderRadius.circular(16), child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(16), child: Padding(padding: const EdgeInsets.symmetric(vertical: 17, horizontal: 12), child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(icon, color: const Color(0xFF176B52), size: 19), const SizedBox(width: 8), Flexible(child: Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)))]))));
}

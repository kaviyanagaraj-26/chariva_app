import 'package:material_ui/material_ui.dart';
import '../state/app_state.dart';
import '../widgets/heritage_widgets.dart';
import '../widgets/section_header.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});
  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _index = 0;
  final Map<String, int> _answers = {};
  Map<String, dynamic>? _result;

  @override
  Widget build(BuildContext context) {
    final state = AppState.of(context);
    final questions = state.quizQuestions;
    final theme = Theme.of(context);
    if (questions.isEmpty) return const Scaffold(body: Center(child: Text('Quiz unavailable offline.')));

    if (_result != null) {
      final pct = (_result!['percentage'] as num).toInt();
      return Scaffold(
        appBar: AppBar(title: const Text('Quiz Result')),
        body: HeritageBackground(
          child: SafeArea(
            child: ListView(padding: const EdgeInsets.all(16), children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF7A1F2B), Color(0xFFB45309), Color(0xFFD4A017)]), borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: const Color(0xFF7A1F2B).withValues(alpha: 0.25), blurRadius: 16, offset: const Offset(0, 6))]),
                child: Column(children: [
                  const Icon(Icons.emoji_events, color: Color(0xFFFFE7A3), size: 52),
                  const SizedBox(height: 8),
                  Text('${_result!['score']}/${_result!['total']}', style: const TextStyle(color: Colors.white, fontSize: 42, fontWeight: FontWeight.w800)),
                  Text('You scored $pct%', style: const TextStyle(color: Colors.white, fontSize: 16)),
                  const SizedBox(height: 10),
                  Text(pct >= 70 ? 'Wonderful! You know your heritage.' : 'Keep exploring the stories!', style: TextStyle(color: Colors.white.withValues(alpha: 0.9))),
                ]),
              ),
              const SizedBox(height: 16),
              const SectionHeader(title: 'Explanations'),
              const SizedBox(height: 8),
              ...List<Map<String, dynamic>>.from(_result!['results'] as List).map((item) {
                final q = questions.firstWhere((e) => e.id == item['id']);
                final correct = item['correct'] == true;
                return Card(margin: const EdgeInsets.only(bottom: 10), child: ListTile(contentPadding: const EdgeInsets.all(12), leading: CircleAvatar(backgroundColor: (correct ? Colors.green : Colors.red).withValues(alpha: 0.12), child: Icon(correct ? Icons.check_circle : Icons.cancel, color: correct ? Colors.green : Colors.red)), title: Text(q.prompt, style: const TextStyle(fontWeight: FontWeight.w600)), subtitle: Padding(padding: const EdgeInsets.only(top: 6), child: Text(q.explanation))));
              }),
              const SizedBox(height: 10),
              FilledButton.icon(onPressed: () => setState(() { _index = 0; _answers.clear(); _result = null; }), icon: const Icon(Icons.refresh), label: const Text('Play Again')),
            ]),
          ),
        ),
      );
    }

    final question = questions[_index];
    final selected = _answers[question.id];
    final progress = (_index + 1) / questions.length;
    return Scaffold(
      appBar: AppBar(title: Text('Cultural Quiz (${_index + 1}/${questions.length})')),
      body: HeritageBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(value: progress, minHeight: 10, backgroundColor: const Color(0xFFF3E2C7), color: const Color(0xFFB45309))),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(gradient: LinearGradient(colors: [const Color(0xFFFFF3E0), Colors.white], begin: Alignment.topLeft, end: Alignment.bottomRight), borderRadius: BorderRadius.circular(22), border: Border.all(color: const Color(0xFFD4A017).withValues(alpha: 0.3)), boxShadow: [BoxShadow(color: const Color(0xFFB45309).withValues(alpha: 0.08), blurRadius: 10, offset: const Offset(0, 4))]),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: const Color(0xFF7A1F2B).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)), child: Text('Question ${_index + 1}', style: const TextStyle(color: Color(0xFF7A1F2B), fontWeight: FontWeight.w700, fontSize: 12))), const Spacer(), const Icon(Icons.psychology_alt_outlined, color: Color(0xFFB45309))]),
                  const SizedBox(height: 12),
                  Text(question.prompt, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700, height: 1.35)),
                ]),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: RadioGroup<int>(
                  groupValue: selected,
                  onChanged: (value) => setState(() => _answers[question.id] = value!),
                  child: ListView.builder(
                    itemCount: question.options.length,
                    itemBuilder: (context, i) {
                      final isSel = selected == i;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(color: isSel ? const Color(0xFFB45309).withValues(alpha: 0.1) : Colors.white.withValues(alpha: 0.92), borderRadius: BorderRadius.circular(16), border: Border.all(color: isSel ? const Color(0xFFB45309) : const Color(0xFFD4A017).withValues(alpha: 0.2), width: isSel ? 1.5 : 1)),
                        child: RadioListTile<int>(value: i, activeColor: const Color(0xFF7A1F2B), title: Text(question.options[i], style: TextStyle(fontWeight: isSel ? FontWeight.w700 : FontWeight.w500)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                      );
                    },
                  ),
                ),
              ),
              FilledButton(onPressed: selected == null ? null : () { if (_index < questions.length - 1) { setState(() => _index++); } else { setState(() => _result = state.submitQuiz(_answers)); } }, child: Text(_index < questions.length - 1 ? 'Next Question' : 'Submit Quiz')),
            ]),
          ),
        ),
      ),
    );
  }
}

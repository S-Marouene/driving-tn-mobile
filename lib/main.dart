import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

void main() => runApp(const PermisApp());

class Question {
  String text;
  List<String> options;
  int correct;
  Question({required this.text, required this.options, required this.correct});
}

class Exam {
  String title;
  List<Question> questions;
  Exam(this.title, this.questions);
}

List<Question> demoQuestions() {
  const texts = <String>[
    'ماذا يعني الضوء الأحمر في مفترق الطرق؟', 'شنوة السرعة القصوى داخل المدينة؟',
    'شكون عندو الأولوية في الدوّار؟', 'قبل ما تبدّل المسلك، آش تعمل؟',
    'شنوة تعمل كي تشوف علامة قف؟', 'حزام الأمان إجباري على شكون؟',
    'في الطريق المبلولة، كيفاش تسوق؟', 'شنوة معناها الخطّة المتواصلة؟',
    'وقتاش تستعمل أضواء الضباب؟', 'كيفاش تتصرف قدّام ممرّ المترجّلين؟',
  ];
  const options = <List<String>>[
    ['تعدّي بحذر', 'توقّف', 'تزيد في السرعة'], ['30 كم/س', '50 كم/س', '90 كم/س'],
    ['السيارة داخل الدوّار', 'السيارة القادمة من اليمين', 'الأسرع'], ['تستعمل الإشارة وتتثبت', 'تبدّل فجأة', 'تغمض عينيك'],
    ['توقّف وتثبت', 'تواصل بلا توقف', 'تستعمل المنبّه فقط'], ['السائق فقط', 'كل الركاب', 'الأطفال فقط'],
    ['تنقص السرعة وتزيد المسافة', 'تفرمل بقوة', 'تسوق أسرع'], ['ممنوع التجاوز', 'موقف سيارات', 'طريق ذات اتجاهين فقط'],
    ['في الضباب فقط', 'في كل وقت', 'داخل المرآب'], ['تعطي الأولوية للمترجّل', 'تزيد السرعة', 'تتجاوز من اليمين'],
  ];
  return List.generate(30, (i) {
    final n = i % 10;
    return Question(text: texts[n], options: List<String>.from(options[n]), correct: n == 1 ? 1 : 0);
  });
}

class PermisApp extends StatefulWidget {
  const PermisApp({super.key});
  @override State<PermisApp> createState() => _PermisAppState();
}
class _PermisAppState extends State<PermisApp> {
  final exams = <Exam>[Exam('Examen blanc 1', demoQuestions()), Exam('Examen blanc 2', demoQuestions())];
  @override Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false, title: 'Permis Tunisie',
    theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff0c6b58)), useMaterial3: true),
    home: HomePage(exams: exams),
  );
}

class HomePage extends StatelessWidget {
  final List<Exam> exams;
  const HomePage({super.key, required this.exams});
  @override Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xfff5f7f6),
    appBar: AppBar(title: const Text('Permis Tunisie', style: TextStyle(fontWeight: FontWeight.bold)), backgroundColor: Colors.white),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(color: const Color(0xff0c6b58), borderRadius: BorderRadius.circular(24)), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Préparez votre examen', style: TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.bold)),
        SizedBox(height: 8), Text('30 questions · Réussite à partir de 24 bonnes réponses', style: TextStyle(color: Colors.white70)),
      ])),
      const SizedBox(height: 24), const Text('Examens disponibles', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)), const SizedBox(height: 12),
      ...exams.asMap().entries.map((entry) => Card(child: ListTile(
        leading: CircleAvatar(child: Text('${entry.key + 1}')), title: Text(entry.value.title, style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: const Text('30 questions · Audio et images'),
        trailing: FilledButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => QuizPage(exam: entry.value))), child: const Text('Commencer')),
      ))),
      const SizedBox(height: 18), OutlinedButton.icon(onPressed: () { Navigator.push(context, MaterialPageRoute(builder: (_) => AdminPage(exams: exams))); }, icon: const Icon(Icons.admin_panel_settings_outlined), label: const Text('Ouvrir le mode administrateur')),
    ],
  ));
}

class QuizPage extends StatefulWidget {
  final Exam exam;
  const QuizPage({super.key, required this.exam});
  @override State<QuizPage> createState() => _QuizPageState();
}
class _QuizPageState extends State<QuizPage> {
  int index = 0; final answers = <int>[]; final player = AudioPlayer();
  @override void dispose() { player.dispose(); super.dispose(); }
  void next(int answer) {
    answers.add(answer);
    if (index == 29) {
      final score = List.generate(30, (i) => answers[i] == widget.exam.questions[i].correct).where((x) => x).length;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => ResultPage(score: score)));
    } else { setState(() => index++); }
  }
  Future<void> playAudio() async { try { await player.setAsset('assets/audio/question.wav'); await player.play(); } catch (_) {} }
  @override Widget build(BuildContext context) {
    final question = widget.exam.questions[index];
    return Scaffold(appBar: AppBar(title: Text('Question ${index + 1}/30')), body: Directionality(textDirection: TextDirection.rtl, child: ListView(padding: const EdgeInsets.all(18), children: [
      LinearProgressIndicator(value: (index + 1) / 30, minHeight: 8), const SizedBox(height: 18),
      CustomPaint(size: const Size(double.infinity, 180), painter: RoadPainter(seed: index)), const SizedBox(height: 16),
      Card(child: Padding(padding: const EdgeInsets.all(16), child: Row(children: [Expanded(child: Text(question.text, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold))), IconButton(onPressed: playAudio, icon: const Icon(Icons.volume_up_rounded, size: 32))]))),
      const SizedBox(height: 16), ...question.options.asMap().entries.map((entry) => Padding(padding: const EdgeInsets.only(bottom: 12), child: FilledButton.tonal(onPressed: () => next(entry.key), style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 17), alignment: Alignment.centerRight), child: Text('${entry.key + 1}. ${entry.value}', style: const TextStyle(fontSize: 17))))),
      const SizedBox(height: 8), const Text('Écoutez la question avec le bouton audio, puis choisissez une proposition.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
    ])));
  }
}

class ResultPage extends StatelessWidget {
  final int score; const ResultPage({super.key, required this.score});
  @override Widget build(BuildContext context) { final passed = score >= 24; return Scaffold(appBar: AppBar(title: const Text('Résultat')), body: Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
    Icon(passed ? Icons.check_circle : Icons.cancel, size: 100, color: passed ? Colors.green : Colors.red), const SizedBox(height: 20), Text(passed ? 'Félicitations !' : 'Examen non réussi', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)), const SizedBox(height: 10), Text('$score / 30', style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold)), Text(passed ? 'Vous avez atteint le seuil de réussite (24/30).' : 'Il faut obtenir au moins 24 bonnes réponses.', textAlign: TextAlign.center), const SizedBox(height: 28), FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Retour aux examens')),
  ])))); }
}

class AdminPage extends StatefulWidget {
  final List<Exam> exams; const AdminPage({super.key, required this.exams});
  @override State<AdminPage> createState() => _AdminPageState();
}
class _AdminPageState extends State<AdminPage> {
  final title = TextEditingController(text: 'Nouvel examen');
  void create() { final name = title.text.trim().isEmpty ? 'Examen personnalisé' : title.text.trim(); setState(() => widget.exams.add(Exam(name, demoQuestions()))); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Examen créé avec 30 questions de base.'))); }
  Future<void> pick(String label) async { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Sélecteur $label prêt pour l’ajout du fichier.'))); }
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Administration')), body: ListView(padding: const EdgeInsets.all(20), children: [
    const Text('Gestion des examens', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)), const SizedBox(height: 8), const Text('Créez un examen puis complétez ses 30 questions. Les médias peuvent être remplacés question par question.'), const SizedBox(height: 20), TextField(controller: title, decoration: const InputDecoration(labelText: 'Nom de l’examen', border: OutlineInputBorder())), const SizedBox(height: 12), FilledButton.icon(onPressed: create, icon: const Icon(Icons.add), label: const Text('Créer un examen')), const SizedBox(height: 20),
    ...widget.exams.map((exam) => Card(child: ExpansionTile(title: Text(exam.title), subtitle: const Text('30 questions'), children: [Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const Text('Questions et réponses', style: TextStyle(fontWeight: FontWeight.bold)), ...exam.questions.take(3).toList().asMap().entries.map((q) => ListTile(dense: true, title: Text('Question ${q.key + 1}: ${q.value.text}', textDirection: TextDirection.rtl), subtitle: Text('Bonne réponse : ${q.value.options[q.value.correct]}', textDirection: TextDirection.rtl))), const Text('… 27 autres questions prêtes à modifier', style: TextStyle(color: Colors.grey)),
      OutlinedButton.icon(onPressed: () => pick('Image'), icon: const Icon(Icons.image_outlined), label: const Text('Importer une image')), OutlinedButton.icon(onPressed: () => pick('Audio'), icon: const Icon(Icons.mic_none), label: const Text('Importer un audio')),
    ]))]))),
  ]));
}

class RoadPainter extends CustomPainter {
  final int seed; RoadPainter({required this.seed});
  @override void paint(Canvas canvas, Size size) { final bg = Paint()..color = const Color(0xffdcece7); canvas.drawRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(18)), bg); final road = Paint()..color = const Color(0xff4e5960); final path = Path()..moveTo(size.width * .32, size.height)..lineTo(size.width * .45, 0)..lineTo(size.width * .55, 0)..lineTo(size.width * .68, size.height)..close(); canvas.drawPath(path, road); final line = Paint()..color = Colors.white..strokeWidth = 4; for (var y = 20.0; y < size.height; y += 35) { canvas.drawLine(Offset(size.width / 2, y), Offset(size.width / 2, y + 15), line); } final sign = Paint()..color = seed.isEven ? Colors.red : Colors.amber; canvas.drawCircle(Offset(size.width * .18, size.height * .35), 30, sign); final inner = Paint()..color = Colors.white; canvas.drawCircle(Offset(size.width * .18, size.height * .35), 21, inner); }
  @override bool shouldRepaint(covariant RoadPainter oldDelegate) => oldDelegate.seed != seed;
}

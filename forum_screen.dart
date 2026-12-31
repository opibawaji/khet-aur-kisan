import 'package:flutter/material.dart';

class Question {
  Question(this.text);
  final String text;
  final List<String> answers = [];
}

// سوالات صرف ایپ بند ہونے تک محفوظ رہتے ہیں
final List<Question> questions = [];

Future<String?> askText(BuildContext context, String title) {
  var value = '';
  return showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: TextField(
        autofocus: true,
        minLines: 1,
        maxLines: 4,
        onChanged: (text) => value = text,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('منسوخ'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, value.trim()),
          child: const Text('بھیجیں'),
        ),
      ],
    ),
  );
}

class ForumScreen extends StatefulWidget {
  const ForumScreen({super.key});

  @override
  State<ForumScreen> createState() => _ForumScreenState();
}

class _ForumScreenState extends State<ForumScreen> {
  Future<void> _addQuestion() async {
    final text = await askText(context, 'اپنا سوال لکھیں');
    if (!mounted || text == null || text.isEmpty) return;
    setState(() => questions.insert(0, Question(text)));
  }

  Future<void> _addAnswer(Question question) async {
    final text = await askText(context, 'جواب لکھیں');
    if (!mounted || text == null || text.isEmpty) return;
    setState(() => question.answers.add(text));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: questions.isEmpty
          ? const Center(child: Text('ابھی کوئی سوال نہیں'))
          : ListView(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
              children: [
                for (final question in questions)
                  Card(
                    child: ExpansionTile(
                      key: ObjectKey(question),
                      title: Text(question.text),
                      subtitle: Text('جوابات: ${question.answers.length}'),
                      children: [
                        for (final answer in question.answers)
                          ListTile(
                            leading: const Icon(Icons.reply),
                            title: Text(answer),
                          ),
                        TextButton(
                          onPressed: () => _addAnswer(question),
                          child: const Text('جواب دیں'),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addQuestion,
        icon: const Icon(Icons.add),
        label: const Text('سوال پوچھیں'),
      ),
    );
  }
}

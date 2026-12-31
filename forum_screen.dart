import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Question {
  Question({
    required this.id,
    required this.text,
    required this.category,
    required this.createdAt,
    List<String>? answers,
  }) : answers = answers ?? [];

  final String id;
  final String text;
  final String category;
  final DateTime createdAt;
  final List<String> answers;

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'category': category,
        'createdAt': createdAt.toIso8601String(),
        'answers': answers,
      };

  factory Question.fromJson(Map<String, dynamic> json) => Question(
        id: json['id'] as String? ??
            DateTime.now().microsecondsSinceEpoch.toString(),
        text: json['text'] as String? ?? '',
        category: json['category'] as String? ?? 'عام',
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
        answers: (json['answers'] as List<dynamic>? ?? [])
            .map((e) => e.toString())
            .toList(),
      );
}

const List<String> _forumCategories = [
  'سب',
  'گندم',
  'کپاس',
  'چاول',
  'مکئی',
  'کھاد اور مٹی',
  'عام',
];

const List<String> _postCategories = [
  'گندم',
  'کپاس',
  'چاول',
  'مکئی',
  'کھاد اور مٹی',
  'عام',
];

const String _storageKey = 'khet_aur_kisan_forum_questions_v1';

class ForumScreen extends StatefulWidget {
  const ForumScreen({super.key});

  @override
  State<ForumScreen> createState() => _ForumScreenState();
}

class _ForumScreenState extends State<ForumScreen> {
  final List<Question> _questions = [];
  String _selectedCategory = 'سب';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as List<dynamic>;
        _questions
          ..clear()
          ..addAll(
            decoded
                .whereType<Map<String, dynamic>>()
                .map(Question.fromJson)
                .where((q) => q.text.trim().isNotEmpty),
          );
      } catch (_) {
        // اگر پرانا ڈیٹا خراب ہو تو خالی فہرست کے ساتھ آگے بڑھیں
      }
    }
    if (mounted) {
      setState(() => _loading = false);
    }
  }

  Future<void> _saveQuestions() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_questions.map((q) => q.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }

  String _formatDate(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final y = dt.year.toString();
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final min = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'شام' : 'صبح';
    return '$d/$m/$y • $hour12:$min $period';
  }

  Future<void> _addQuestion() async {
    final result = await showDialog<_NewQuestionResult>(
      context: context,
      builder: (_) => const _QuestionDialog(),
    );
    if (!mounted || result == null) return;

    final newQuestion = Question(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      text: result.text,
      category: result.category,
      createdAt: DateTime.now(),
    );

    setState(() => _questions.insert(0, newQuestion));
    await _saveQuestions();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('آپ کا سوال محفوظ ہو گیا')),
      );
    }
  }

  Future<void> _addAnswer(Question question) async {
    final answer = await showDialog<String>(
      context: context,
      builder: (_) => const _AnswerDialog(),
    );
    if (!mounted || answer == null) return;

    setState(() => question.answers.add(answer));
    await _saveQuestions();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('آپ کا جواب شامل کر دیا گیا')),
      );
    }
  }

  Future<void> _deleteQuestion(Question question) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('سوال حذف کریں؟'),
        content: const Text('کیا آپ واقعی یہ سوال اور اس کے تمام جوابات ہٹانا چاہتے ہیں؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('منسوخ'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            child: const Text('حذف کریں'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;

    setState(() => _questions.removeWhere((q) => q.id == question.id));
    await _saveQuestions();
  }

  List<Question> get _filteredQuestions {
    if (_selectedCategory == 'سب') return _questions;
    return _questions
        .where((q) => q.category == _selectedCategory)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final list = _filteredQuestions;

    return Scaffold(
      body: Column(
        children: [
          SizedBox(
            height: 52,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              itemCount: _forumCategories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final cat = _forumCategories[index];
                return ChoiceChip(
                  label: Text(cat),
                  selected: cat == _selectedCategory,
                  onSelected: (_) => setState(() => _selectedCategory = cat),
                );
              },
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : list.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.forum_outlined,
                                size: 48,
                                color: Colors.green.shade300,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                _selectedCategory == 'سب'
                                    ? 'ابھی کوئی سوال نہیں۔ پہلا سوال پوچھیں!'
                                    : '$_selectedCategory کے بارے میں ابھی کوئی سوال نہیں۔',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: Colors.grey.shade700),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(12, 6, 12, 92),
                        itemCount: list.length,
                        itemBuilder: (context, index) {
                          final question = list[index];
                          return Card(
                            child: ExpansionTile(
                              key: ValueKey(question.id),
                              tilePadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 4,
                              ),
                              title: Text(
                                question.text,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Wrap(
                                  spacing: 8,
                                  runSpacing: 4,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Chip(
                                      label: Text(
                                        question.category,
                                        style: const TextStyle(fontSize: 11.5),
                                      ),
                                      visualDensity: VisualDensity.compact,
                                      padding: EdgeInsets.zero,
                                      materialTapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                      backgroundColor: Colors.green.shade50,
                                      side: BorderSide.none,
                                    ),
                                    Text(
                                      'جوابات: ${question.answers.length}',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: Colors.grey.shade700,
                                      ),
                                    ),
                                    Text(
                                      _formatDate(question.createdAt),
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              children: [
                                const Divider(height: 1),
                                if (question.answers.isEmpty)
                                  Padding(
                                    padding: const EdgeInsets.all(14),
                                    child: Text(
                                      'ابھی تک کوئی جواب نہیں آیا۔',
                                      style: TextStyle(
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  )
                                else
                                  for (final answer in question.answers)
                                    ListTile(
                                      leading: const Icon(
                                        Icons.reply,
                                        color: Color(0xFF2E7D32),
                                      ),
                                      title: Text(answer),
                                    ),
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    12,
                                    0,
                                    12,
                                    8,
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      TextButton.icon(
                                        onPressed: () =>
                                            _deleteQuestion(question),
                                        icon: Icon(
                                          Icons.delete_outline,
                                          color: Colors.red.shade700,
                                        ),
                                        label: Text(
                                          'حذف',
                                          style: TextStyle(
                                            color: Colors.red.shade700,
                                          ),
                                        ),
                                      ),
                                      FilledButton.tonalIcon(
                                        onPressed: () => _addAnswer(question),
                                        icon: const Icon(Icons.reply),
                                        label: const Text('جواب دیں'),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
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

class _NewQuestionResult {
  const _NewQuestionResult(this.text, this.category);
  final String text;
  final String category;
}

class _QuestionDialog extends StatefulWidget {
  const _QuestionDialog();

  @override
  State<_QuestionDialog> createState() => _QuestionDialogState();
}

class _QuestionDialogState extends State<_QuestionDialog> {
  final TextEditingController _controller = TextEditingController();
  String _selectedCategory = 'گندم';
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      setState(() => _error = 'براہ کرم اپنا سوال لکھیں');
      return;
    }
    Navigator.pop(context, _NewQuestionResult(text, _selectedCategory));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('اپنا سوال لکھیں'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'فصل یا موضوع منتخب کریں:',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: _postCategories.map((cat) {
                return ChoiceChip(
                  label: Text(cat),
                  selected: cat == _selectedCategory,
                  visualDensity: VisualDensity.compact,
                  onSelected: (_) => setState(() => _selectedCategory = cat),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _controller,
              autofocus: true,
              minLines: 2,
              maxLines: 5,
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
              decoration: InputDecoration(
                hintText: 'اپنی فصل کا مسئلہ یا سوال یہاں لکھیں...',
                errorText: _error,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('منسوخ'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('بھیجیں'),
        ),
      ],
    );
  }
}

class _AnswerDialog extends StatefulWidget {
  const _AnswerDialog();

  @override
  State<_AnswerDialog> createState() => _AnswerDialogState();
}

class _AnswerDialogState extends State<_AnswerDialog> {
  final TextEditingController _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      setState(() => _error = 'براہ کرم اپنا جواب لکھیں');
      return;
    }
    Navigator.pop(context, text);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('جواب لکھیں'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        minLines: 2,
        maxLines: 4,
        onChanged: (_) {
          if (_error != null) setState(() => _error = null);
        },
        decoration: InputDecoration(
          hintText: 'اپنا تجربہ یا مشورہ لکھیں...',
          errorText: _error,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('منسوخ'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('بھیجیں'),
        ),
      ],
    );
  }
}

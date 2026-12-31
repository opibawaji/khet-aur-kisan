import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class LiveSession {
  const LiveSession({
    required this.id,
    required this.title,
    required this.speaker,
    required this.dateLabel,
    required this.timeLabel,
    required this.topic,
    required this.isLive,
    required this.joinUrl,
  });

  final String id;
  final String title;
  final String speaker;
  final String dateLabel;
  final String timeLabel;
  final String topic;
  final bool isLive;
  final String joinUrl;
}

// نوٹ: یہاں اپنے اصلی YouTube Live یا Zoom لنکس درج کریں
const List<LiveSession> _sessions = [
  LiveSession(
    id: 'session_wheat_1',
    title: 'گندم میں کھاد اور پانی کا درست شیڈول',
    speaker: 'ڈاکٹر احمد رضا',
    dateLabel: 'آج',
    timeLabel: 'رات 8:00 بجے',
    topic: 'گندم',
    isLive: true,
    joinUrl: 'https://www.youtube.com/',
  ),
  LiveSession(
    id: 'session_cotton_2',
    title: 'کپاس میں سفید مکھی اور گلابی سنڈی سے بچاؤ',
    speaker: 'انجینئر ساجد محمود',
    dateLabel: 'جمعہ',
    timeLabel: 'شام 7:30 بجے',
    topic: 'کپاس',
    isLive: false,
    joinUrl: 'https://www.youtube.com/',
  ),
  LiveSession(
    id: 'session_soil_3',
    title: 'مٹی کا ٹیسٹ اور نامیاتی کھاد کے فائدے',
    speaker: 'پروفیسر طارق عزیز',
    dateLabel: 'اتوار',
    timeLabel: 'دوپہر 4:00 بجے',
    topic: 'آبپاشی اور مٹی',
    isLive: false,
    joinUrl: 'https://www.youtube.com/',
  ),
];

const String _remindersKey = 'khet_aur_kisan_session_reminders_v1';

class LiveSessionsScreen extends StatefulWidget {
  const LiveSessionsScreen({super.key});

  @override
  State<LiveSessionsScreen> createState() => _LiveSessionsScreenState();
}

class _LiveSessionsScreenState extends State<LiveSessionsScreen> {
  String _filter = 'تمام';
  Set<String> _reminders = {};

  @override
  void initState() {
    super.initState();
    _loadReminders();
  }

  Future<void> _loadReminders() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList(_remindersKey) ?? [];
    if (mounted) {
      setState(() => _reminders = saved.toSet());
    }
  }

  Future<void> _toggleReminder(LiveSession session) async {
    final prefs = await SharedPreferences.getInstance();
    final added = !_reminders.contains(session.id);
    setState(() {
      if (added) {
        _reminders.add(session.id);
      } else {
        _reminders.remove(session.id);
      }
    });
    await prefs.setStringList(_remindersKey, _reminders.toList());

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            added
                ? 'اس سیشن کی یاد دہانی محفوظ ہو گئی'
                : 'یاد دہانی ہٹا دی گئی',
          ),
        ),
      );
    }
  }

  Future<void> _joinSession(LiveSession session) async {
    final uri = Uri.parse(session.joinUrl);
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('لنک نہیں کھل سکا')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('لنک نہیں کھل سکا')),
        );
      }
    }
  }

  List<LiveSession> get _filteredSessions {
    if (_filter == 'لائیو') {
      return _sessions.where((s) => s.isLive).toList();
    }
    if (_filter == 'آنے والے') {
      return _sessions.where((s) => !s.isLive).toList();
    }
    return _sessions;
  }

  @override
  Widget build(BuildContext context) {
    final list = _filteredSessions;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: ['تمام', 'لائیو', 'آنے والے'].map((label) {
              return Padding(
                padding: const EdgeInsets.only(left: 8),
                child: ChoiceChip(
                  label: Text(label),
                  selected: _filter == label,
                  onSelected: (_) => setState(() => _filter = label),
                ),
              );
            }).toList(),
          ),
        ),
        Expanded(
          child: list.isEmpty
              ? const Center(child: Text('اس وقت کوئی سیشن دستیاب نہیں'))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                  itemCount: list.length,
                  itemBuilder: (context, index) {
                    final session = list[index];
                    final hasReminder = _reminders.contains(session.id);

                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                if (session.isLive)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.red.shade700,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: const Text(
                                      '● لائیو',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  )
                                else
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.green.shade100,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      session.topic,
                                      style: TextStyle(
                                        color: Colors.green.shade900,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                const Spacer(),
                                Text(
                                  '${session.dateLabel} • ${session.timeLabel}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              session.title,
                              style: const TextStyle(
                                fontSize: 16.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'ماہر: ${session.speaker}',
                              style: TextStyle(color: Colors.grey.shade800),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () => _toggleReminder(session),
                                    icon: Icon(
                                      hasReminder
                                          ? Icons.notifications_active
                                          : Icons.notifications_none,
                                    ),
                                    label: Text(
                                      hasReminder
                                          ? 'یاد دہانی آن'
                                          : 'یاد دہانی',
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: FilledButton.icon(
                                    onPressed: () => _joinSession(session),
                                    icon: Icon(
                                      session.isLive
                                          ? Icons.play_arrow
                                          : Icons.open_in_new,
                                    ),
                                    label: Text(
                                      session.isLive ? 'شامل ہوں' : 'لنک دیکھیں',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

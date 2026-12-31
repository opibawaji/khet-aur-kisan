import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class Expert {
  const Expert({
    required this.name,
    required this.specialty,
    required this.city,
    required this.category,
    required this.experience,
    required this.availableTime,
    required this.phone,
    required this.whatsapp,
  });

  final String name;
  final String specialty;
  final String city;
  final String category;
  final String experience;
  final String availableTime;
  final String phone;
  final String whatsapp;
}

// نوٹ: حقیقی استعمال سے پہلے یہاں اپنے اصلی ماہرین کے نام اور فون نمبر درج کریں
const List<Expert> experts = [
  Expert(
    name: 'ڈاکٹر احمد رضا',
    specialty: 'گندم اور چاول کی دیکھ بھال',
    city: 'چیچہ وطنی',
    category: 'گندم',
    experience: '12 سال تجربہ',
    availableTime: 'صبح 9 تا شام 5 بجے',
    phone: '+923000000001',
    whatsapp: '923000000001',
  ),
  Expert(
    name: 'انجینئر ساجد محمود',
    specialty: 'کپاس کی بیماریاں اور سپرے',
    city: 'ملتان',
    category: 'کپاس',
    experience: '10 سال تجربہ',
    availableTime: 'صبح 10 تا شام 6 بجے',
    phone: '+923000000002',
    whatsapp: '923000000002',
  ),
  Expert(
    name: 'پروفیسر طارق عزیز',
    specialty: 'آبپاشی، مٹی اور کھاد کا تناسب',
    city: 'فیصل آباد',
    category: 'آبپاشی',
    experience: '15 سال تجربہ',
    availableTime: 'دوپہر 1 تا شام 7 بجے',
    phone: '+923000000003',
    whatsapp: '923000000003',
  ),
  Expert(
    name: 'ندیم اکرم',
    specialty: 'چاول کی نرسری اور پیداوار',
    city: 'لاہور',
    category: 'چاول',
    experience: '8 سال تجربہ',
    availableTime: 'صبح 8 تا دوپہر 3 بجے',
    phone: '+923000000004',
    whatsapp: '923000000004',
  ),
];

const List<String> _expertCategories = ['سب', 'گندم', 'کپاس', 'چاول', 'آبپاشی'];

class ExpertsScreen extends StatefulWidget {
  const ExpertsScreen({super.key});

  @override
  State<ExpertsScreen> createState() => _ExpertsScreenState();
}

class _ExpertsScreenState extends State<ExpertsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'سب';
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openUrl(String url, String errorText) async {
    final uri = Uri.parse(url);
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorText)),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorText)),
        );
      }
    }
  }

  List<Expert> get _filteredExperts {
    final q = _query.trim();
    return experts.where((expert) {
      final matchesCategory =
          _selectedCategory == 'سب' || expert.category == _selectedCategory;
      final matchesQuery = q.isEmpty ||
          expert.name.contains(q) ||
          expert.specialty.contains(q) ||
          expert.city.contains(q);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final list = _filteredExperts;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
          child: TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              hintText: 'نام، شہر یا فصل تلاش کریں...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                    ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
            ),
          ),
        ),
        SizedBox(
          height: 48,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            itemCount: _expertCategories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final cat = _expertCategories[index];
              final selected = cat == _selectedCategory;
              return ChoiceChip(
                label: Text(cat),
                selected: selected,
                onSelected: (_) => setState(() => _selectedCategory = cat),
              );
            },
          ),
        ),
        Expanded(
          child: list.isEmpty
              ? const Center(
                  child: Text('کوئی ماہر نہیں ملا، تلاش تبدیل کریں'),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
                  itemCount: list.length,
                  itemBuilder: (context, index) {
                    final expert = list[index];
                    final whatsappMessage = Uri.encodeComponent(
                      'السلام علیکم ${expert.name}، مجھے اپنی فصل کے بارے میں مشورہ چاہیے۔',
                    );
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CircleAvatar(
                                  radius: 26,
                                  backgroundColor: Colors.green.shade100,
                                  child: const Icon(
                                    Icons.person,
                                    size: 28,
                                    color: Color(0xFF2E7D32),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        expert.name,
                                        style: const TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(expert.specialty),
                                      const SizedBox(height: 4),
                                      Wrap(
                                        spacing: 10,
                                        runSpacing: 4,
                                        children: [
                                          _MetaTag(
                                            icon: Icons.location_on_outlined,
                                            label: expert.city,
                                          ),
                                          _MetaTag(
                                            icon: Icons.workspace_premium_outlined,
                                            label: expert.experience,
                                          ),
                                          _MetaTag(
                                            icon: Icons.schedule,
                                            label: expert.availableTime,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () => _openUrl(
                                      'tel:${expert.phone}',
                                      'کال ڈائلر نہیں کھل سکا',
                                    ),
                                    icon: const Icon(Icons.call),
                                    label: const Text('کال کریں'),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: FilledButton.icon(
                                    onPressed: () => _openUrl(
                                      'https://wa.me/${expert.whatsapp}?text=$whatsappMessage',
                                      'واٹس ایپ نہیں کھل سکا',
                                    ),
                                    icon: const Icon(Icons.chat),
                                    label: const Text('واٹس ایپ'),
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

class _MetaTag extends StatelessWidget {
  const _MetaTag({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: Colors.grey.shade700),
        const SizedBox(width: 3),
        Text(
          label,
          style: TextStyle(fontSize: 12.5, color: Colors.grey.shade800),
        ),
      ],
    );
  }
}

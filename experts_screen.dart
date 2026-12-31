import 'package:flutter/material.dart';

class Expert {
  const Expert(this.name, this.specialty, this.city);
  final String name, specialty, city;
}

// فرضی ڈیٹا، صرف ٹیسٹ کے لیے
const experts = [
  Expert('ماہر الف', 'گندم اور چاول', 'لاہور'),
  Expert('ماہر ب', 'کپاس کی بیماریاں', 'ملتان'),
  Expert('ماہر ج', 'آبپاشی اور مٹی', 'فیصل آباد'),
];

class ExpertsScreen extends StatelessWidget {
  const ExpertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: experts.length,
      itemBuilder: (context, index) {
        final expert = experts[index];
        return Card(
          child: ListTile(
            leading: const CircleAvatar(child: Icon(Icons.person)),
            title: Text(expert.name),
            subtitle: Text('${expert.specialty} • ${expert.city}'),
            trailing: FilledButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${expert.name} سے رابطہ جلد دستیاب ہوگا')),
                );
              },
              child: const Text('رابطہ'),
            ),
          ),
        );
      },
    );
  }
}

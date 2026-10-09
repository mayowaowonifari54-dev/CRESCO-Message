import 'package:flutter/material.dart';
import '../../data/safety_store.dart';

class SafetyAppealScreen extends StatefulWidget {
  const SafetyAppealScreen({super.key});

  @override
  State<SafetyAppealScreen> createState() => _SafetyAppealScreenState();
}

class _SafetyAppealScreenState extends State<SafetyAppealScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final reason = _controller.text.trim();
    if (reason.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please explain your appeal.')),
      );
      return;
    }

    final id = SafetyStore.instance.submitAppeal(reason);
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Appeal submitted'),
        content: Text('Reference: $id\n\nYour appeal is recorded for review.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              Navigator.of(context).pop();
            },
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Safety appeal')),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text('Appeal a safety restriction',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                )),
            const SizedBox(height: 8),
            Text(
              'If you believe a restriction was applied incorrectly, explain the situation below.',
              style: TextStyle(color: Colors.grey.shade600, height: 1.45),
            ),
            const SizedBox(height: 22),
            TextField(
              controller: _controller,
              maxLines: 8,
              decoration: const InputDecoration(
                labelText: 'Why should this decision be reviewed?',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: _submit,
              child: const Text('Submit appeal'),
            ),
          ],
        ),
      );
}

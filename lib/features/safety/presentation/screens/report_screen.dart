import 'package:flutter/material.dart';

import '../../data/safety_store.dart';
import '../../models/safety_models.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({
    super.key,
    required this.contactId,
    required this.contactName,
  });

  final String contactId;
  final String contactName;

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  ReportReason _reason = ReportReason.spam;
  final _detailsController = TextEditingController();

  String _label(ReportReason reason) => switch (reason) {
        ReportReason.spam => 'Spam',
        ReportReason.scam => 'Scam or fraud concern',
        ReportReason.harassment => 'Harassment',
        ReportReason.impersonation => 'Impersonation',
        ReportReason.unsafeBehavior => 'Unsafe behavior',
        ReportReason.childSafety => 'Child-safety concern',
        ReportReason.other => 'Other',
      };

  @override
  void dispose() {
    _detailsController.dispose();
    super.dispose();
  }

  void _submit() {
    final id = SafetyStore.instance.submitReport(
      contactId: widget.contactId,
      contactName: widget.contactName,
      reason: _reason,
      details: _detailsController.text.trim().isEmpty
          ? null
          : _detailsController.text.trim(),
    );

    if (!mounted) return;

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Report submitted'),
        content: Text(
          'Reference: $id\n\n'
          'A report is a safety signal, not automatic proof of wrongdoing.',
        ),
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
        appBar: AppBar(
          title: const Text('Report account'),
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Report ${widget.contactName}',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Choose the reason that best describes the problem. '
              'Only submit reports you believe are genuine.',
              style: TextStyle(
                color: Colors.grey.shade600,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              'Reason',
              style: TextStyle(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),

            RadioGroup<ReportReason>(
              groupValue: _reason,
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _reason = value;
                  });
                }
              },
              child: Column(
                children: [
                  ...ReportReason.values.map(
                    (reason) => RadioListTile<ReportReason>(
                      value: reason,
                      title: Text(_label(reason)),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),
            TextField(
              controller: _detailsController,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'Additional context (optional)',
                hintText: 'Describe what happened.',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: _submit,
              icon: const Icon(Icons.flag_outlined),
              label: const Text('Submit report'),
            ),
          ],
        ),
      );
}
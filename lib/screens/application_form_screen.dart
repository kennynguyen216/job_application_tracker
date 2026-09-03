import 'package:flutter/material.dart';

import '../models/job_application.dart';

class ApplicationFormScreen extends StatefulWidget {
  const ApplicationFormScreen({super.key, this.application});

  final JobApplication? application;

  @override
  State<ApplicationFormScreen> createState() => _ApplicationFormScreenState();
}

class _ApplicationFormScreenState extends State<ApplicationFormScreen> {
  final formKey = GlobalKey<FormState>();
  late final TextEditingController company;
  late final TextEditingController position;
  late final TextEditingController url;
  late DateTime date;
  late String status;

  @override
  void initState() {
    super.initState();
    final application = widget.application;
    company = TextEditingController(text: application?.company ?? '');
    position = TextEditingController(text: application?.position ?? '');
    url = TextEditingController(text: application?.url ?? '');
    date = DateTime.tryParse(application?.dateApplied ?? '') ?? DateTime.now();
    status = application?.status ?? 'Applied';
  }

  @override
  void dispose() {
    company.dispose();
    position.dispose();
    url.dispose();
    super.dispose();
  }

  String get formattedDate => '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  Future<void> _selectDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (selected != null) setState(() => date = selected);
  }

  void _save() {
    if (!formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      JobApplication(
        id: widget.application?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        company: company.text.trim(),
        position: position.text.trim(),
        dateApplied: formattedDate,
        status: status,
        url: url.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.application == null ? 'Add application' : 'Edit application')),
    body: Form(
      key: formKey,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _Field(key: const Key('company-field'), controller: company, label: 'Company name', requiredMessage: 'Enter a company name'),
          const SizedBox(height: 12),
          _Field(key: const Key('position-field'), controller: position, label: 'Position', requiredMessage: 'Enter a position'),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: status,
            decoration: const InputDecoration(labelText: 'Status'),
            items: applicationStatuses.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
            onChanged: (value) => setState(() => status = value!),
          ),
          const SizedBox(height: 12),
          ListTile(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            tileColor: const Color(0xFFF4F6FA),
            title: const Text('Date applied'),
            subtitle: Text(formattedDate),
            trailing: const Icon(Icons.calendar_today),
            onTap: _selectDate,
          ),
          const SizedBox(height: 12),
          _Field(controller: url, label: 'Job URL (optional)', keyboardType: TextInputType.url),
          const SizedBox(height: 24),
          FilledButton(key: const Key('save-application'), onPressed: _save, child: Text(widget.application == null ? 'Save application' : 'Save changes')),
        ],
      ),
    ),
  );
}

class _Field extends StatelessWidget {
  const _Field({super.key, required this.controller, required this.label, this.requiredMessage, this.keyboardType});

  final TextEditingController controller;
  final String label;
  final String? requiredMessage;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    keyboardType: keyboardType,
    decoration: InputDecoration(labelText: label),
    validator: requiredMessage == null ? null : (value) => value == null || value.trim().isEmpty ? requiredMessage : null,
  );
}

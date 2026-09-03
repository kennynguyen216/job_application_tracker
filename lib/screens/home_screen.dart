import 'package:flutter/material.dart';

import '../models/job_application.dart';
import '../services/storage_service.dart';
import '../widgets/application_card.dart';
import 'application_form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.storage});

  final StorageService storage;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final applications = <JobApplication>[];
  String filter = 'All';
  bool loading = true;

  List<JobApplication> get filtered => filter == 'All'
      ? applications
      : applications.where((item) => item.status == filter).toList();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final saved = await widget.storage.loadApplications();
    if (!mounted) return;
    setState(() {
      applications
        ..clear()
        ..addAll(saved);
      loading = false;
    });
  }

  Future<void> _openForm([JobApplication? existing]) async {
    final result = await Navigator.push<JobApplication>(
      context,
      MaterialPageRoute(
        builder: (_) => ApplicationFormScreen(application: existing),
      ),
    );
    if (result == null) return;
    setState(() {
      if (existing == null) {
        applications.insert(0, result);
      } else {
        final index = applications.indexWhere((item) => item.id == existing.id);
        if (index >= 0) applications[index] = result;
      }
    });
    await widget.storage.saveApplications(applications);
  }

  Future<void> _delete(JobApplication application) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete application?'),
        content: Text(
          'Remove ${application.company} from your job application list?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final index = applications.indexOf(application);
    setState(() => applications.remove(application));
    await widget.storage.saveApplications(applications);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${application.company} deleted'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            setState(() => applications.insert(index, application));
            widget.storage.saveApplications(applications);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    floatingActionButton: FloatingActionButton.extended(
      key: const Key('add-job'),
      onPressed: _openForm,
      icon: const Icon(Icons.add),
      label: const Text('Add job'),
    ),
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 100),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Job Application Tracker',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '${applications.length} applications saved',
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  key: const Key('open-about'),
                  tooltip: 'About this app',
                  onPressed: () => Navigator.push<void>(
                    context,
                    MaterialPageRoute(builder: (_) => const AboutScreen()),
                  ),
                  icon: const Icon(Icons.info_outline),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Applications',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                DropdownButton<String>(
                  key: const Key('status-filter'),
                  value: filter,
                  items: ['All', ...applicationStatuses]
                      .map((status) => DropdownMenuItem(value: status, child: Text(status)))
                      .toList(),
                  onChanged: (value) => setState(() => filter = value!),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: loading
                  ? const Center(child: CircularProgressIndicator())
                  : filtered.isEmpty
                  ? _EmptyState(filtered: filter != 'All', onAdd: _openForm)
                  : ListView.separated(
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (_, index) {
                        final application = filtered[index];
                        return ApplicationCard(
                          application: application,
                          onEdit: () => _openForm(application),
                          onDelete: () => _delete(application),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.filtered, required this.onAdd});

  final bool filtered;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => Center(
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.work_outline, size: 48),
            const SizedBox(height: 12),
            Text(
              filtered ? 'No applications found' : 'Track your first application',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(filtered ? 'Choose another status to see more results.' : 'Save job opportunities in one place.'),
            if (!filtered) ...[
              const SizedBox(height: 16),
              FilledButton.icon(onPressed: onAdd, icon: const Icon(Icons.add), label: const Text('Add job')),
            ],
          ],
        ),
      ),
    ),
  );
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('About')),
    body: const Padding(
      padding: EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Job Application Tracker', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          SizedBox(height: 16),
          Text('A simple way to organize your job search and keep every opportunity in one place.'),
          SizedBox(height: 20),
          Text('Private and offline', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          Text('Your application data is stored locally on this device.'),
        ],
      ),
    ),
  );
}

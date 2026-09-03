import 'package:flutter/material.dart';

import 'models/job_application.dart';
import 'services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = StorageService();
  await storage.initialize();
  runApp(JobApplicationTracker(storage: storage));
}

class JobApplicationTracker extends StatelessWidget {
  const JobApplicationTracker({super.key, required this.storage});
  final StorageService storage;

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Job Application Tracker',
    theme: ThemeData(
      useMaterial3: true,
      splashFactory: InkRipple.splashFactory,
      scaffoldBackgroundColor: const Color(0xFFE7F3FF),
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF3454D1),
        primary: const Color(0xFF3454D1),
      ),
      cardTheme: const CardThemeData(
        elevation: 0,
        color: Colors.white,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(18)),
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: Color(0xFFF4F6FA),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(14)),
          borderSide: BorderSide.none,
        ),
      ),
    ),
    home: HomeScreen(storage: storage),
  );
}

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
      : applications
            .where((application) => application.status == filter)
            .toList();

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
    final index = applications.indexOf(application);
    setState(() => applications.remove(application));
    await widget.storage.saveApplications(applications);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${application.company} deleted'),
          behavior: SnackBarBehavior.floating,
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
      icon: const Icon(Icons.add_rounded),
      label: const Text('Add job'),
    ),
    body: SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 100),
            sliver: SliverList.list(
              children: [
                _Header(
                  count: applications.length,
                  onAbout: () => Navigator.push<void>(
                    context,
                    MaterialPageRoute(builder: (_) => const AboutScreen()),
                  ),
                ),
                const SizedBox(height: 24),
                _SummaryRow(applications: applications),
                const SizedBox(height: 26),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Applications',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    DropdownButton<String>(
                      key: const Key('status-filter'),
                      value: filter,
                      underline: const SizedBox.shrink(),
                      borderRadius: BorderRadius.circular(14),
                      items: ['All', ...applicationStatuses]
                          .map(
                            (status) => DropdownMenuItem(
                              value: status,
                              child: Text(status),
                            ),
                          )
                          .toList(),
                      onChanged: (value) => setState(() => filter = value!),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (loading)
                  const Padding(
                    padding: EdgeInsets.all(50),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (filtered.isEmpty)
                  EmptyState(filtered: filter != 'All', onAdd: _openForm)
                else
                  ...filtered.map(
                    (application) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: ApplicationCard(
                        application: application,
                        onEdit: () => _openForm(application),
                        onDelete: () => _delete(application),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _Header extends StatelessWidget {
  const _Header({required this.count, required this.onAbout});
  final int count;
  final VoidCallback onAbout;

  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.topCenter,
    children: [
      Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: Color(0xFFD6E7FF),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.work_outline_rounded,
              size: 28,
              color: Color(0xFF3454D1),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'MY JOB SEARCH',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: const Color(0xFF3454D1),
              letterSpacing: 1.5,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'Job Application Tracker',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(fontWeight: FontWeight.w900, height: 1.05),
          ),
          const SizedBox(height: 6),
          Text(
            '$count applications saved',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade600),
          ),
        ],
      ),
      Positioned(
        top: 0,
        right: 0,
        child: IconButton.filledTonal(
          key: const Key('open-about'),
          tooltip: 'About this app',
          onPressed: onAbout,
          icon: const Icon(Icons.info_outline_rounded),
        ),
      ),
    ],
  );
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.applications});
  final List<JobApplication> applications;

  int count(String status) =>
      applications.where((application) => application.status == status).length;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      _SummaryCard(
        label: 'Applied',
        value: count('Applied'),
        color: const Color(0xFF3454D1),
      ),
      const SizedBox(width: 9),
      _SummaryCard(
        label: 'Interviews',
        value: count('Interview'),
        color: const Color(0xFFD27716),
      ),
      const SizedBox(width: 9),
      _SummaryCard(
        label: 'Offers',
        value: count('Offer'),
        color: const Color(0xFF17815D),
      ),
    ],
  );
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.value,
    required this.color,
  });
  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(height: 9),
            Text(
              '$value',
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w900),
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.fade,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    ),
  );
}

class ApplicationCard extends StatelessWidget {
  const ApplicationCard({
    super.key,
    required this.application,
    required this.onEdit,
    required this.onDelete,
  });
  final JobApplication application;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => Card(
    key: Key('application-${application.id}'),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 15, 7, 15),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: const Color(0xFFE7EBFF),
            foregroundColor: const Color(0xFF3454D1),
            child: Text(
              application.company.characters.first.toUpperCase(),
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 19),
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  application.position,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                Text(
                  application.company,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.grey.shade600),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 5,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    StatusChip(status: application.status),
                    Text(
                      application.dateApplied,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (value) => value == 'edit' ? onEdit() : onDelete(),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'edit', child: Text('Edit')),
              PopupMenuItem(value: 'delete', child: Text('Delete')),
            ],
          ),
        ],
      ),
    ),
  );
}

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});
  final String status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      'Interested' => const Color(0xFF6D55B1),
      'Online Assessment' => const Color(0xFF22798F),
      'Interview' => const Color(0xFFB5680F),
      'Offer' => const Color(0xFF167653),
      'Rejected' => const Color(0xFFB44141),
      _ => const Color(0xFF3454D1),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .11),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.filtered, required this.onAdd});
  final bool filtered;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 42),
      child: Column(
        children: [
          const CircleAvatar(
            radius: 33,
            backgroundColor: Color(0xFFE7EBFF),
            child: Icon(
              Icons.work_history_outlined,
              size: 34,
              color: Color(0xFF3454D1),
            ),
          ),
          const SizedBox(height: 15),
          Text(
            filtered ? 'No applications found' : 'Track your first application',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 7),
          Text(
            filtered
                ? 'Choose another status to see more results.'
                : 'Keep every opportunity, date, and status in one place.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade600),
          ),
          if (!filtered) ...[
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Add job'),
            ),
          ],
        ],
      ),
    ),
  );
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('About'),
      centerTitle: true,
      backgroundColor: Colors.transparent,
    ),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
        children: [
          Center(
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: const BoxDecoration(
                color: Color(0xFFD6E7FF),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.work_outline_rounded,
                size: 42,
                color: Color(0xFF3454D1),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Job Application Tracker',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          Text(
            'A simple way to organize your job search and keep every opportunity in one place.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade700, height: 1.45),
          ),
          const SizedBox(height: 24),
          const _AboutCard(
            icon: Icons.add_task_rounded,
            title: 'Track every application',
            description: 'Save the company, position, date, status, and job posting link.',
          ),
          const SizedBox(height: 12),
          const _AboutCard(
            icon: Icons.filter_alt_outlined,
            title: 'Stay organized',
            description: 'Filter by Interested, Applied, Online Assessment, Interview, Offer, or Rejected.',
          ),
          const SizedBox(height: 12),
          const _AboutCard(
            icon: Icons.lock_outline_rounded,
            title: 'Private and offline',
            description: 'Your application data is stored locally on this device. No account or internet connection is required.',
          ),
          const SizedBox(height: 24),
          Text(
            'Version 1.0.0',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: Colors.grey.shade600),
          ),
        ],
      ),
    ),
  );
}

class _AboutCard extends StatelessWidget {
  const _AboutCard({
    required this.icon,
    required this.title,
    required this.description,
  });
  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFD6E7FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: const Color(0xFF3454D1)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 5),
                Text(
                  description,
                  style: TextStyle(color: Colors.grey.shade700, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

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

  Future<void> _selectDate() async {
    final result = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (result != null) setState(() => date = result);
  }

  String get formattedDate =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  void _save() {
    if (!formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      JobApplication(
        id:
            widget.application?.id ??
            DateTime.now().microsecondsSinceEpoch.toString(),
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
    appBar: AppBar(
      title: Text(
        widget.application == null ? 'Add application' : 'Edit application',
      ),
      backgroundColor: Colors.transparent,
    ),
    body: SafeArea(
      child: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
          children: [
            Text(
              'Opportunity details',
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 7),
            Text(
              'Add the information you want to remember.',
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 24),
            _AppField(
              key: const Key('company-field'),
              controller: company,
              label: 'Company name',
              icon: Icons.business_outlined,
              requiredMessage: 'Enter a company name',
            ),
            const SizedBox(height: 13),
            _AppField(
              key: const Key('position-field'),
              controller: position,
              label: 'Position',
              icon: Icons.badge_outlined,
              requiredMessage: 'Enter a position',
            ),
            const SizedBox(height: 13),
            DropdownButtonFormField<String>(
              initialValue: status,
              decoration: const InputDecoration(
                labelText: 'Status',
                prefixIcon: Icon(Icons.track_changes_outlined),
              ),
              items: applicationStatuses
                  .map(
                    (item) => DropdownMenuItem(value: item, child: Text(item)),
                  )
                  .toList(),
              onChanged: (value) => setState(() => status = value!),
            ),
            const SizedBox(height: 13),
            InkWell(
              onTap: _selectDate,
              borderRadius: BorderRadius.circular(14),
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Date applied',
                  prefixIcon: Icon(Icons.calendar_today_outlined),
                ),
                child: Text(formattedDate),
              ),
            ),
            const SizedBox(height: 13),
            _AppField(
              controller: url,
              label: 'Job URL (optional)',
              icon: Icons.link_rounded,
              keyboardType: TextInputType.url,
            ),
            const SizedBox(height: 25),
            FilledButton(
              key: const Key('save-application'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              onPressed: _save,
              child: Text(
                widget.application == null
                    ? 'Save application'
                    : 'Save changes',
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _AppField extends StatelessWidget {
  const _AppField({
    super.key,
    required this.controller,
    required this.label,
    required this.icon,
    this.requiredMessage,
    this.keyboardType,
  });
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final String? requiredMessage;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    keyboardType: keyboardType,
    textCapitalization: TextCapitalization.words,
    decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
    validator: requiredMessage == null
        ? null
        : (value) =>
              value == null || value.trim().isEmpty ? requiredMessage : null,
  );
}

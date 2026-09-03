class JobApplication {
  const JobApplication({
    required this.id,
    required this.company,
    required this.position,
    required this.dateApplied,
    required this.status,
    required this.url,
  });

  final String id;
  final String company;
  final String position;
  final String dateApplied;
  final String status;
  final String url;

  Map<String, dynamic> toMap() => {
    'id': id,
    'company': company,
    'position': position,
    'dateApplied': dateApplied,
    'status': status,
    'url': url,
  };

  factory JobApplication.fromMap(Map<dynamic, dynamic> map) => JobApplication(
    id: map['id'] as String,
    company: map['company'] as String,
    position: map['position'] as String,
    dateApplied: map['dateApplied'] as String,
    status: map['status'] as String,
    url: map['url'] as String? ?? '',
  );
}

const applicationStatuses = [
  'Interested',
  'Applied',
  'Online Assessment',
  'Interview',
  'Offer',
  'Rejected',
];

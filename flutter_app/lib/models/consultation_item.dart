class ConsultationItem {
  final String id;
  final String date;
  final String time;
  final String expertName;
  final String expertTitle;
  final String vehicleName;
  final String vin;
  final String status; // e.g. 'upcoming', 'completed', 'cancelled'
  final bool isPaid;
  final Map<String, dynamic> raw;

  const ConsultationItem({
    required this.id,
    required this.date,
    required this.time,
    required this.expertName,
    required this.expertTitle,
    required this.vehicleName,
    required this.vin,
    required this.status,
    required this.isPaid,
    this.raw = const <String, dynamic>{},
  });

  factory ConsultationItem.fromJson(Map<String, dynamic> json) {
    String s(dynamic v) => (v ?? '').toString();
    bool b(dynamic v) => v is bool ? v : (v?.toString().toLowerCase() == 'true');

    Map<String, dynamic>? m(dynamic v) => v is Map ? Map<String, dynamic>.from(v) : null;

    String firstNonEmpty(List<dynamic> values) {
      for (final v in values) {
        final vv = s(v).trim();
        if (vv.isNotEmpty) return vv;
      }
      return '';
    }

    final vehicle = m(json['vehicle']);
    final vehicleInfo = m(json['vehicleInfo'] ?? json['vehicle_info'] ?? json['vehicleDetails'] ?? json['vehicle_details']);

    return ConsultationItem(
      id: s(json['_id'] ?? json['id']),
      date: s(json['date'] ?? json['scheduledDate'] ?? json['scheduled_date'] ?? json['createdAt']),
      time: s(json['time'] ?? json['scheduledTime'] ?? json['scheduled_time']),
      expertName: s(json['expertName'] ?? json['expert_name'] ?? json['expert']?['name']),
      expertTitle: s(json['expertTitle'] ?? json['expert_title'] ?? json['expert']?['title']),
      vehicleName: s(json['vehicleName'] ?? json['vehicle_name'] ?? json['vehicle']?['name']),
      vin: firstNonEmpty([
        json['vin'],
        json['vinNumber'],
        json['vin_number'],
        json['vinNo'],
        json['vin_no'],
        vehicle?['vin'],
        vehicle?['vinNumber'],
        vehicleInfo?['vin'],
        vehicleInfo?['vinNumber'],
      ]),
      status: s(json['status']),
      isPaid: b(json['isPaid'] ?? json['paid'] ?? json['is_paid']),
      raw: json,
    );
  }
}


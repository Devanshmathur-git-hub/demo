/// All data models for the app

/// Vehicle Info Model
class VehicleInfo {
  final String year;
  final String make;
  final String model;
  final String trim;

  VehicleInfo({
    required this.year,
    required this.make,
    required this.model,
    required this.trim,
  });

  String get fullName => '$year $make $model $trim';
}

/// VIN Data Model
class VinData {
  final String vin;
  final double dealerPrice;
  final VehicleInfo vehicle;
  final double marketPrice;
  final String smartTip;

  VinData({
    required this.vin,
    required this.dealerPrice,
    required this.vehicle,
    required this.marketPrice,
    required this.smartTip,
  });
}

/// Fee Model
class Fee {
  final String name;
  final double amount;
  final String type; // 'required', 'negotiable', 'excessive'
  final bool isNegotiable;
  final String tip;

  Fee({
    required this.name,
    required this.amount,
    required this.type,
    required this.isNegotiable,
    required this.tip,
  });
}

/// Document Analysis Data Model
class AnalysisData {
  final String documentName;
  final List<Fee> fees;
  final double totalSavings;

  AnalysisData({
    required this.documentName,
    required this.fees,
    required this.totalSavings,
  });
}

/// User Profile Model
class UserProfile {
  final String name;
  final String email;
  final String phone;
  final String location;
  final String avatarUrl;

  UserProfile({
    required this.name,
    required this.email,
    this.phone = '',
    this.location = '',
    this.avatarUrl = '',
  });

  UserProfile copyWith({
    String? name,
    String? email,
    String? phone,
    String? location,
    String? avatarUrl,
  }) {
    return UserProfile(
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      location: location ?? this.location,
      avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }
}

/// Consultation Booking Model
class ConsultationBooking {
  final DateTime date;
  final String timeSlot;
  final String expertName;
  final String expertTitle;

  ConsultationBooking({
    required this.date,
    required this.timeSlot,
    required this.expertName,
    required this.expertTitle,
  });
}

/// History Item Model
class HistoryItem {
  final String id;
  final String type; // 'vin_scan', 'document', 'consultation'
  final String title;
  final String subtitle;
  final DateTime date;
  final String? result;

  HistoryItem({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.date,
    this.result,
  });
}

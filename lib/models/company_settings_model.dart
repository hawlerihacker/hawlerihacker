class CompanySettingsModel {
  CompanySettingsModel({
    required this.companyName,
    required this.appName,
    required this.logoUrl,
    required this.phone,
    required this.email,
    required this.address,
    required this.website,
    required this.primaryColor,
    required this.secondaryColor,
    required this.reportLogoUrl,
    required this.signatureLogoUrl,
  });

  final String companyName;
  final String appName;
  final String logoUrl;
  final String phone;
  final String email;
  final String address;
  final String website;
  final String primaryColor;
  final String secondaryColor;
  final String reportLogoUrl;
  final String signatureLogoUrl;

  factory CompanySettingsModel.initial() {
    return CompanySettingsModel(
      companyName: 'Buckler Pest Control',
      appName: 'Buckler Smart Inspector',
      logoUrl: '',
      phone: '+1 555 0100',
      email: 'info@bucklerpest.com',
      address: '123 Pest Control Avenue',
      website: 'https://bucklerpest.com',
      primaryColor: '#2E7D32',
      secondaryColor: '#004D40',
      reportLogoUrl: '',
      signatureLogoUrl: '',
    );
  }

  CompanySettingsModel copyWith({
    String? companyName,
    String? appName,
    String? logoUrl,
    String? phone,
    String? email,
    String? address,
    String? website,
    String? primaryColor,
    String? secondaryColor,
    String? reportLogoUrl,
    String? signatureLogoUrl,
  }) {
    return CompanySettingsModel(
      companyName: companyName ?? this.companyName,
      appName: appName ?? this.appName,
      logoUrl: logoUrl ?? this.logoUrl,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      address: address ?? this.address,
      website: website ?? this.website,
      primaryColor: primaryColor ?? this.primaryColor,
      secondaryColor: secondaryColor ?? this.secondaryColor,
      reportLogoUrl: reportLogoUrl ?? this.reportLogoUrl,
      signatureLogoUrl: signatureLogoUrl ?? this.signatureLogoUrl,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'companyName': companyName,
      'appName': appName,
      'logoUrl': logoUrl,
      'phone': phone,
      'email': email,
      'address': address,
      'website': website,
      'primaryColor': primaryColor,
      'secondaryColor': secondaryColor,
      'reportLogoUrl': reportLogoUrl,
      'signatureLogoUrl': signatureLogoUrl,
    };
  }

  factory CompanySettingsModel.fromJson(Map<String, dynamic> json) {
    return CompanySettingsModel(
      companyName: json['companyName']?.toString() ?? 'Buckler Pest Control',
      appName: json['appName']?.toString() ?? 'Buckler Smart Inspector',
      logoUrl: json['logoUrl']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '+1 555 0100',
      email: json['email']?.toString() ?? 'info@bucklerpest.com',
      address: json['address']?.toString() ?? '123 Pest Control Avenue',
      website: json['website']?.toString() ?? 'https://bucklerpest.com',
      primaryColor: json['primaryColor']?.toString() ?? '#2E7D32',
      secondaryColor: json['secondaryColor']?.toString() ?? '#004D40',
      reportLogoUrl: json['reportLogoUrl']?.toString() ?? '',
      signatureLogoUrl: json['signatureLogoUrl']?.toString() ?? '',
    );
  }
}

class UserSession {
  const UserSession({
    required this.id,
    required this.displayName,
    required this.email,
    required this.roles,
    required this.walletBalance,
    required this.isPublisher,
    required this.isAdmin,
    required this.audioSubscriptionActive,
    this.avatar = '',
  });

  final int id;
  final String displayName;
  final String email;
  final List<String> roles;
  final int walletBalance;
  final bool isPublisher;
  final bool isAdmin;
  final bool audioSubscriptionActive;
  final String avatar;

  factory UserSession.fromJson(Map<String, dynamic> json) => UserSession(
        id: (json['id'] as num?)?.toInt() ?? 0,
        displayName: json['display_name'] as String? ?? 'Reader',
        email: json['email'] as String? ?? '',
        roles: (json['roles'] as List<dynamic>? ?? const []).map((item) => item.toString()).toList(),
        walletBalance: (json['wallet_balance'] as num?)?.toInt() ?? 0,
        isPublisher: json['is_publisher'] == true,
        isAdmin: json['is_admin'] == true,
        audioSubscriptionActive: json['audio_subscription_active'] == true,
        avatar: json['avatar'] as String? ?? '',
      );
}


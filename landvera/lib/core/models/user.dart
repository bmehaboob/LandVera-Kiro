import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';

part 'user.g.dart';

/// User subscription status
@HiveType(typeId: 0)
enum SubscriptionStatus {
  @HiveField(0)
  free,
  @HiveField(1)
  premium,
  @HiveField(2)
  expired,
}

/// User role in the system
@HiveType(typeId: 1)
enum UserRole {
  @HiveField(0)
  user,
  @HiveField(1)
  admin,
}

/// Supported languages
@HiveType(typeId: 2)
enum Language {
  @HiveField(0)
  english,
  @HiveField(1)
  hindi,
  @HiveField(2)
  telugu,
}

/// Theme mode preference
@HiveType(typeId: 3)
enum ThemeMode {
  @HiveField(0)
  system,
  @HiveField(1)
  light,
  @HiveField(2)
  dark,
}

/// User preferences
@HiveType(typeId: 4)
class UserPreferences extends Equatable {
  @HiveField(0)
  final Language language;
  
  @HiveField(1)
  final bool pushNotifications;
  
  @HiveField(2)
  final bool emailNotifications;
  
  @HiveField(3)
  final ThemeMode theme;
  
  @HiveField(4)
  final String? defaultRegion;

  const UserPreferences({
    this.language = Language.english,
    this.pushNotifications = true,
    this.emailNotifications = true,
    this.theme = ThemeMode.system,
    this.defaultRegion,
  });

  UserPreferences copyWith({
    Language? language,
    bool? pushNotifications,
    bool? emailNotifications,
    ThemeMode? theme,
    String? defaultRegion,
  }) =>
      UserPreferences(
        language: language ?? this.language,
        pushNotifications: pushNotifications ?? this.pushNotifications,
        emailNotifications: emailNotifications ?? this.emailNotifications,
        theme: theme ?? this.theme,
        defaultRegion: defaultRegion ?? this.defaultRegion,
      );

  Map<String, dynamic> toJson() => {
        'language': language.name,
        'pushNotifications': pushNotifications,
        'emailNotifications': emailNotifications,
        'theme': theme.name,
        'defaultRegion': defaultRegion,
      };

  factory UserPreferences.fromJson(Map<String, dynamic> json) => UserPreferences(
        language: Language.values.firstWhere(
          (e) => e.name == json['language'],
          orElse: () => Language.english,
        ),
        pushNotifications: json['pushNotifications'] as bool? ?? true,
        emailNotifications: json['emailNotifications'] as bool? ?? true,
        theme: ThemeMode.values.firstWhere(
          (e) => e.name == json['theme'],
          orElse: () => ThemeMode.system,
        ),
        defaultRegion: json['defaultRegion'] as String?,
      );

  @override
  List<Object?> get props => [
        language,
        pushNotifications,
        emailNotifications,
        theme,
        defaultRegion,
      ];
}

/// User model
@HiveType(typeId: 5)
class User extends Equatable {
  @HiveField(0)
  final String userId;
  
  @HiveField(1)
  final String email;
  
  @HiveField(2)
  final String displayName;
  
  @HiveField(3)
  final String? phone;
  
  @HiveField(4)
  final String? photoUrl;
  
  @HiveField(5)
  final UserPreferences preferences;
  
  @HiveField(6)
  final SubscriptionStatus subscriptionStatus;
  
  @HiveField(7)
  final DateTime? subscriptionExpiry;
  
  @HiveField(8)
  final UserRole role;
  
  @HiveField(9)
  final DateTime createdAt;
  
  @HiveField(10)
  final DateTime updatedAt;

  const User({
    required this.userId,
    required this.email,
    required this.displayName,
    this.phone,
    this.photoUrl,
    required this.preferences,
    required this.subscriptionStatus,
    this.subscriptionExpiry,
    required this.role,
    required this.createdAt,
    required this.updatedAt,
  });

  User copyWith({
    String? userId,
    String? email,
    String? displayName,
    String? phone,
    String? photoUrl,
    UserPreferences? preferences,
    SubscriptionStatus? subscriptionStatus,
    DateTime? subscriptionExpiry,
    UserRole? role,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      User(
        userId: userId ?? this.userId,
        email: email ?? this.email,
        displayName: displayName ?? this.displayName,
        phone: phone ?? this.phone,
        photoUrl: photoUrl ?? this.photoUrl,
        preferences: preferences ?? this.preferences,
        subscriptionStatus: subscriptionStatus ?? this.subscriptionStatus,
        subscriptionExpiry: subscriptionExpiry ?? this.subscriptionExpiry,
        role: role ?? this.role,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'email': email,
        'displayName': displayName,
        'phone': phone,
        'photoUrl': photoUrl,
        'preferences': preferences.toJson(),
        'subscriptionStatus': subscriptionStatus.name,
        'subscriptionExpiry': subscriptionExpiry?.toIso8601String(),
        'role': role.name,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory User.fromJson(Map<String, dynamic> json) => User(
        userId: json['userId'] as String,
        email: json['email'] as String,
        displayName: json['displayName'] as String,
        phone: json['phone'] as String?,
        photoUrl: json['photoUrl'] as String?,
        preferences: UserPreferences.fromJson(
          json['preferences'] as Map<String, dynamic>,
        ),
        subscriptionStatus: SubscriptionStatus.values.firstWhere(
          (e) => e.name == json['subscriptionStatus'],
          orElse: () => SubscriptionStatus.free,
        ),
        subscriptionExpiry: json['subscriptionExpiry'] != null
            ? DateTime.parse(json['subscriptionExpiry'] as String)
            : null,
        role: UserRole.values.firstWhere(
          (e) => e.name == json['role'],
          orElse: () => UserRole.user,
        ),
        createdAt: DateTime.parse(json['createdAt'] as String),
        updatedAt: DateTime.parse(json['updatedAt'] as String),
      );

  @override
  List<Object?> get props => [
        userId,
        email,
        displayName,
        phone,
        photoUrl,
        preferences,
        subscriptionStatus,
        subscriptionExpiry,
        role,
        createdAt,
        updatedAt,
      ];
}

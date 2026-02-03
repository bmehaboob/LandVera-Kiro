// GENERATED CODE - Manually written Hive type adapters
// (hive_generator has compatibility issues with current Dart SDK)

part of 'user.dart';

// Type IDs:
// 0 - SubscriptionStatus
// 1 - UserRole
// 2 - Language
// 3 - ThemeMode
// 4 - UserPreferences
// 5 - User

class SubscriptionStatusAdapter extends TypeAdapter<SubscriptionStatus> {
  @override
  final int typeId = 0;

  @override
  SubscriptionStatus read(BinaryReader reader) {
    final index = reader.readByte();
    return SubscriptionStatus.values[index];
  }

  @override
  void write(BinaryWriter writer, SubscriptionStatus obj) {
    writer.writeByte(obj.index);
  }
}

class UserRoleAdapter extends TypeAdapter<UserRole> {
  @override
  final int typeId = 1;

  @override
  UserRole read(BinaryReader reader) {
    final index = reader.readByte();
    return UserRole.values[index];
  }

  @override
  void write(BinaryWriter writer, UserRole obj) {
    writer.writeByte(obj.index);
  }
}

class LanguageAdapter extends TypeAdapter<Language> {
  @override
  final int typeId = 2;

  @override
  Language read(BinaryReader reader) {
    final index = reader.readByte();
    return Language.values[index];
  }

  @override
  void write(BinaryWriter writer, Language obj) {
    writer.writeByte(obj.index);
  }
}

class ThemeModeAdapter extends TypeAdapter<ThemeMode> {
  @override
  final int typeId = 3;

  @override
  ThemeMode read(BinaryReader reader) {
    final index = reader.readByte();
    return ThemeMode.values[index];
  }

  @override
  void write(BinaryWriter writer, ThemeMode obj) {
    writer.writeByte(obj.index);
  }
}

class UserPreferencesAdapter extends TypeAdapter<UserPreferences> {
  @override
  final int typeId = 4;

  @override
  UserPreferences read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UserPreferences(
      language: fields[0] as Language? ?? Language.english,
      pushNotifications: fields[1] as bool? ?? true,
      emailNotifications: fields[2] as bool? ?? true,
      theme: fields[3] as ThemeMode? ?? ThemeMode.system,
      defaultRegion: fields[4] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, UserPreferences obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.language)
      ..writeByte(1)
      ..write(obj.pushNotifications)
      ..writeByte(2)
      ..write(obj.emailNotifications)
      ..writeByte(3)
      ..write(obj.theme)
      ..writeByte(4)
      ..write(obj.defaultRegion);
  }
}

class UserAdapter extends TypeAdapter<User> {
  @override
  final int typeId = 5;

  @override
  User read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return User(
      userId: fields[0] as String,
      email: fields[1] as String,
      displayName: fields[2] as String,
      phone: fields[3] as String?,
      photoUrl: fields[4] as String?,
      preferences: fields[5] as UserPreferences,
      subscriptionStatus: fields[6] as SubscriptionStatus,
      subscriptionExpiry: fields[7] as DateTime?,
      role: fields[8] as UserRole,
      createdAt: fields[9] as DateTime,
      updatedAt: fields[10] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, User obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.userId)
      ..writeByte(1)
      ..write(obj.email)
      ..writeByte(2)
      ..write(obj.displayName)
      ..writeByte(3)
      ..write(obj.phone)
      ..writeByte(4)
      ..write(obj.photoUrl)
      ..writeByte(5)
      ..write(obj.preferences)
      ..writeByte(6)
      ..write(obj.subscriptionStatus)
      ..writeByte(7)
      ..write(obj.subscriptionExpiry)
      ..writeByte(8)
      ..write(obj.role)
      ..writeByte(9)
      ..write(obj.createdAt)
      ..writeByte(10)
      ..write(obj.updatedAt);
  }
}

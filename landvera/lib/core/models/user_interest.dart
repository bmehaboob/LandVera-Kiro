import 'package:equatable/equatable.dart';

/// Interest status
enum InterestStatus {
  pending,
  viewed,
  responded,
}

/// User interest model for buyer inquiries
class UserInterest extends Equatable {
  final String interestId;
  final String userId;
  final String listingId;
  final String message;
  final InterestStatus status;
  final String? sellerResponse;
  final DateTime createdAt;
  final DateTime? respondedAt;

  const UserInterest({
    required this.interestId,
    required this.userId,
    required this.listingId,
    required this.message,
    required this.status,
    this.sellerResponse,
    required this.createdAt,
    this.respondedAt,
  });

  UserInterest copyWith({
    String? interestId,
    String? userId,
    String? listingId,
    String? message,
    InterestStatus? status,
    String? sellerResponse,
    DateTime? createdAt,
    DateTime? respondedAt,
  }) =>
      UserInterest(
        interestId: interestId ?? this.interestId,
        userId: userId ?? this.userId,
        listingId: listingId ?? this.listingId,
        message: message ?? this.message,
        status: status ?? this.status,
        sellerResponse: sellerResponse ?? this.sellerResponse,
        createdAt: createdAt ?? this.createdAt,
        respondedAt: respondedAt ?? this.respondedAt,
      );

  Map<String, dynamic> toJson() => {
        'interestId': interestId,
        'userId': userId,
        'listingId': listingId,
        'message': message,
        'status': status.name,
        'sellerResponse': sellerResponse,
        'createdAt': createdAt.toIso8601String(),
        'respondedAt': respondedAt?.toIso8601String(),
      };

  factory UserInterest.fromJson(Map<String, dynamic> json) => UserInterest(
        interestId: json['interestId'] as String,
        userId: json['userId'] as String,
        listingId: json['listingId'] as String,
        message: json['message'] as String,
        status: InterestStatus.values.firstWhere(
          (e) => e.name == json['status'],
          orElse: () => InterestStatus.pending,
        ),
        sellerResponse: json['sellerResponse'] as String?,
        createdAt: DateTime.parse(json['createdAt'] as String),
        respondedAt: json['respondedAt'] != null
            ? DateTime.parse(json['respondedAt'] as String)
            : null,
      );

  @override
  List<Object?> get props => [
        interestId,
        userId,
        listingId,
        message,
        status,
        sellerResponse,
        createdAt,
        respondedAt,
      ];
}

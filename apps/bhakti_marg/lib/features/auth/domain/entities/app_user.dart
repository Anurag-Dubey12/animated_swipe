import 'package:equatable/equatable.dart';

class AppUser extends Equatable {
  const AppUser({required this.id, this.displayName = '', this.email, this.isGuest = true, this.cloudSynced = false});
  final String id;
  final String displayName;
  final String? email;
  final bool isGuest;
  /// True when the account is backed by Firebase and data syncs to the cloud.
  final bool cloudSynced;

  @override
  List<Object?> get props => [id, displayName, email, isGuest, cloudSynced];
}

import 'app_user.dart';

enum SessionStatus {
  checking,
  unauthenticated,
  profileIncomplete,
  authenticated,
}

class AppSession {
  const AppSession({required this.status, this.user});

  const AppSession.checking() : this(status: SessionStatus.checking);

  const AppSession.unauthenticated() : this(status: SessionStatus.unauthenticated);

  final SessionStatus status;
  final AppUser? user;

  bool get isAuthenticated => status == SessionStatus.authenticated;

  factory AppSession.fromData(Map<String, dynamic> data, {AppUser? user}) {
    final raw = data['status'] as String?;
    final status = SessionStatus.values.firstWhere((e) => e.name == raw, orElse: () => SessionStatus.unauthenticated);
    // تحقق null/empty: إذا الحالة authenticated لكن user null -> profileIncomplete
    if (status == SessionStatus.authenticated && user == null) {
      return AppSession(status: SessionStatus.profileIncomplete, user: user);
    }
    return AppSession(status: status, user: user);
  }

  Map<String, dynamic> toData() => {
        'status': status.name,
        if (user != null) 'userId': user!.id,
      };
}

import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:go_router/go_router.dart';

import '../../features/auth/application/session_controller.dart';
import '../../features/auth/presentation/auth_screen.dart';
import '../../features/auth/presentation/profile_setup_screen.dart';
import '../../features/auth/presentation/splash_screen.dart';
import '../../features/auth/presentation/system_lock_screen.dart';
import '../../features/friends/presentation/friends_screen.dart';
import '../../features/games/presentation/games_screen.dart';
import '../../features/games/presentation/goalball_how_to_play_screen.dart';
import '../../features/games/presentation/ninety_nine_how_to_play_screen.dart';
import '../../features/home/presentation/home_shell_screen.dart';
import '../../features/home/presentation/online_friends_screen.dart';
import '../../features/users/presentation/find_users_screen.dart';
import '../../features/users/presentation/online_users_screen.dart';
import '../../features/messages/presentation/direct_chat_screen.dart';
import '../../features/messages/presentation/messages_inbox_screen.dart';
import '../../features/profile/presentation/edit_profile_screen.dart';
import '../../features/profile/presentation/public_profile_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/rooms/presentation/create_room_screen.dart';
import '../../features/rooms/presentation/room_detail_screen.dart';
import '../../features/rooms/presentation/room_log_screen.dart';
import '../../features/rooms/presentation/room_moderation_screen.dart';
import '../../features/rooms/presentation/rooms_screen.dart';
import '../../shared/models/app_session.dart';
import '../../shared/models/room.dart';
import '../network/app_status_client.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/support/presentation/create_ticket_screen.dart';
import '../../features/support/presentation/support_screen.dart';
import '../../features/support/presentation/support_ticket_detail_screen.dart';
import '../../features/admin/presentation/admin_center_screen.dart';
import 'last_route_memory.dart';

abstract final class AppRoutes {
  static const splash = '/splash';
  static const maintenance = '/maintenance';
  static const updateRequired = '/update-required';
  static const auth = '/auth';
  static const firebaseAuthAction = '/__/auth/action';
  static const profileSetup = '/onboarding/profile';
  static const home = '/home';
  static const profile = '/profile';
  static const profileEdit = '/profile/edit';
  static const friends = '/friends';
  static const onlineFriends = '/friends/online';
  static const onlineUsers = '/users/online';
  static const findUsers = '/users/find';
  static const messages = '/messages';
  static String messagesForRoom(String roomId) =>
      Uri(path: messages, queryParameters: {'activeRoom': roomId}).toString();
  static String directChat(String userId) => '$messages/$userId';
  static String directHistory(String userId) => '$messages/history/$userId';
  static String userProfile(String userId, {String? returnTo}) {
    final path = '/players/$userId';
    if (returnTo == null || returnTo.isEmpty) {
      return path;
    }
    return Uri(path: path, queryParameters: {'returnTo': returnTo}).toString();
  }

  static const rooms = '/rooms';
  static String roomDetail(String roomId) => '$rooms/$roomId';
  static const createRoom = '/rooms/create';

  static String createRoomFor(RoomTableType type) =>
      Uri(path: createRoom, queryParameters: {'type': type.name}).toString();
  static String voiceChatSettings(String roomId) =>
      '$rooms/$roomId/voice-chat-settings';
  static String textChatSettings(String roomId) =>
      '$rooms/$roomId/text-chat-settings';

  /// سجل الغرفة. **مساره يخصّ الغرفة** لأن السجل بيانات غرفة لا صفحة عامة،
  /// ويُفتح بـ`push` من نافذة «من في الغرفة» فتبقى خلفه ويرجع إليها الزرّ.
  static String roomLog(String roomId) => '$rooms/$roomId/log';
  static String goalballHowToPlay(String roomId) =>
      '$rooms/$roomId/goalball/how-to-play';
  static String ninetyNineHowToPlay(String roomId) =>
      '$rooms/$roomId/ninety-nine/how-to-play';
  static const games = '/games';
  static const settings = '/settings';
  static const support = '/support';
  static const createTicket = '/support/create';
  static String supportTicketDetails(String ticketId) =>
      '/support/tickets/$ticketId';
  static const adminUsers = '/admin/users';
}

final rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    navigatorKey: rootNavigatorKey,

    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        name: 'splash',
        builder: (_, _) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.maintenance,
        name: 'maintenance',
        builder: (_, state) => SystemLockScreen(
          initialAvailability: state.extra is AppAvailability
              ? state.extra! as AppAvailability
              : const AppAvailability(
                  status: AppAvailabilityStatus.maintenance,
                ),
        ),
      ),
      GoRoute(
        path: AppRoutes.updateRequired,
        name: 'updateRequired',
        builder: (_, state) => SystemLockScreen(
          initialAvailability: state.extra is AppAvailability
              ? state.extra! as AppAvailability
              : const AppAvailability(
                  status: AppAvailabilityStatus.updateRequired,
                ),
        ),
      ),
      GoRoute(
        path: AppRoutes.auth,
        name: 'auth',
        builder: (_, _) => const AuthScreen(),
      ),
      GoRoute(
        path: AppRoutes.firebaseAuthAction,
        name: 'firebaseAuthAction',
        redirect: (context, state) async {
          final mode = state.uri.queryParameters['mode'];
          final oobCode = state.uri.queryParameters['oobCode'];
          if (mode == 'verifyEmail' && oobCode != null && oobCode.isNotEmpty) {
            try {
              await FirebaseAuth.instance.applyActionCode(oobCode);
              await FirebaseAuth.instance.currentUser?.reload();
            } catch (_) {}
          }
          final user = FirebaseAuth.instance.currentUser;
          if (user != null && user.emailVerified) {
            // ── التوجيه بلا تهيئة جلسة كان يُنشئ شاشة بلا مستخدم ─────────
            //
            // `applyActionCode` تُثبت البريد في Firebase Auth وحدها. أما
            // `authControllerProvider.user` فيُبنى في `_hydrateAuthenticatedSession`
            // — ولم يكن أحد يناديها هنا. فكانت `ProfileSetupScreen` تُفتح و
            // `state.user == null`، وعند الضغط على «هيا إلى GamePlanet»
            // تخرج `completeProfile` من أول سطر (`if (currentUser == null)
            // return;`) **بصمت**، ثم تنتقل الشاشة إلى `splash` كأن الحفظ
            // تمّ. فيعيد المستخدم المحاولة، ويعيد، ولا شيء يُحفظ ولا خطأ
            // يُقال. وهذا أسوأ صنف: عطل بلا رسالة.
            try {
              await ref
                  .read(authControllerProvider.notifier)
                  .completeVerificationAndHydrate();
            } catch (_) {
              // حظر أو شبكة: نُعيده إلى الدخول بدل شاشة لا تعمل.
              return AppRoutes.auth;
            }
            final session = ref.read(authControllerProvider);
            if (session.status == SessionStatus.authenticated) {
              return AppRoutes.home;
            }
            return AppRoutes.profileSetup;
          }
          return AppRoutes.auth;
        },
      ),
      GoRoute(
        path: AppRoutes.profileSetup,
        name: 'profileSetup',
        builder: (_, _) => const ProfileSetupScreen(),
      ),
      GoRoute(
        path: AppRoutes.home,
        name: 'home',
        builder: (_, _) => const HomeShellScreen(),
      ),
      GoRoute(
        path: AppRoutes.profile,
        name: 'profile',
        builder: (_, _) => const ProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.profileEdit,
        name: 'profileEdit',
        builder: (_, _) => const EditProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.friends,
        name: 'friends',
        builder: (_, _) => const FriendsScreen(),
      ),
      GoRoute(
        path: AppRoutes.onlineFriends,
        name: 'onlineFriends',
        builder: (_, _) => const OnlineFriendsScreen(),
      ),
      GoRoute(
        path: AppRoutes.onlineUsers,
        name: 'onlineUsers',
        builder: (_, _) => const OnlineUsersScreen(),
      ),
      GoRoute(
        path: AppRoutes.findUsers,
        name: 'findUsers',
        builder: (_, _) => const FindUsersScreen(),
      ),
      GoRoute(
        path: AppRoutes.messages,
        name: 'messages',
        builder: (_, state) => MessagesInboxScreen(
          activeRoomId: state.uri.queryParameters['activeRoom'],
        ),
      ),
      GoRoute(
        path: '${AppRoutes.messages}/history/:userId',
        name: 'directHistory',
        builder: (_, state) =>
            DirectHistoryScreen(peerUserId: state.pathParameters['userId']!),
      ),
      GoRoute(
        path: '${AppRoutes.messages}/:userId',
        name: 'directChat',
        builder: (_, state) =>
            DirectChatScreen(peerUserId: state.pathParameters['userId']!),
      ),
      GoRoute(
        path: '/players/:userId',
        name: 'publicProfile',
        builder: (_, state) => PublicProfileScreen(
          userId: state.pathParameters['userId']!,
          returnTo: state.uri.queryParameters['returnTo'],
        ),
      ),
      GoRoute(
        path: AppRoutes.rooms,
        name: 'rooms',
        builder: (_, state) {
          final tableType = roomTableTypeFromName(
            state.uri.queryParameters['type'],
          );
          return RoomsScreen(tableType: tableType);
        },
      ),
      GoRoute(
        path: AppRoutes.createRoom,
        name: 'createRoom',
        builder: (_, state) {
          final tableType = roomTableTypeFromName(
            state.uri.queryParameters['type'],
          );
          return CreateRoomScreen(tableType: tableType);
        },
      ),
      GoRoute(
        path: '${AppRoutes.rooms}/:roomId/voice-chat-settings',
        name: 'voiceChatSettings',
        builder: (_, state) => RoomModerationScreen(
          roomId: state.pathParameters['roomId']!,
          mode: RoomModerationMode.voice,
        ),
      ),
      GoRoute(
        path: '${AppRoutes.rooms}/:roomId/text-chat-settings',
        name: 'textChatSettings',
        builder: (_, state) => RoomModerationScreen(
          roomId: state.pathParameters['roomId']!,
          mode: RoomModerationMode.text,
        ),
      ),
      // الترتيب مهمّ: مسار `/rooms/:roomId/log` يجب أن يُعلَن **قبل**
      // `/rooms/:roomId` وإلا طابقه مسار الغرفة أولاً فصار `/log` معرّف غرفة.
      GoRoute(
        path: '${AppRoutes.rooms}/:roomId/log',
        name: 'roomLog',
        builder: (_, state) =>
            RoomLogScreen(roomId: state.pathParameters['roomId']!),
      ),
      GoRoute(
        path: '${AppRoutes.rooms}/:roomId/goalball/how-to-play',
        name: 'goalballHowToPlay',
        builder: (_, state) =>
            GoalballHowToPlayScreen(roomId: state.pathParameters['roomId']!),
      ),
      GoRoute(
        path: '${AppRoutes.rooms}/:roomId/ninety-nine/how-to-play',
        name: 'ninetyNineHowToPlay',
        builder: (_, state) =>
            NinetyNineHowToPlayScreen(roomId: state.pathParameters['roomId']!),
      ),
      GoRoute(
        path: '${AppRoutes.rooms}/:roomId',
        name: 'roomDetail',
        builder: (_, state) =>
            RoomDetailScreen(roomId: state.pathParameters['roomId']!),
      ),
      GoRoute(
        path: AppRoutes.games,
        name: 'games',
        builder: (_, _) => const GamesScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        name: 'settings',
        builder: (_, _) => const SettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.support,
        name: 'support',
        builder: (_, _) => const SupportScreen(),
      ),
      GoRoute(
        path: AppRoutes.createTicket,
        name: 'createTicket',
        // يُفتح من شاشة الدعم فارغاً (`extra` غائب)، ومن الملف الشخصي بدليل
        // جاهز (`extra` كائن `CreateTicketPrefill`). والفحص النوعي ضروري لأن
        // `extra` نوعه `Object?` فقد يصل من مسار آخر بقيمة لا تُطابق.
        builder: (_, state) => CreateTicketScreen(
          prefill: state.extra is CreateTicketPrefill
              ? state.extra as CreateTicketPrefill
              : null,
        ),
      ),
      GoRoute(
        path: '/support/tickets/:ticketId',
        name: 'supportTicketDetails',
        builder: (_, state) => SupportTicketDetailScreen(
          ticketId: state.pathParameters['ticketId']!,
        ),
      ),
      GoRoute(
        path: AppRoutes.adminUsers,
        name: 'adminCenter',
        builder: (_, _) => const AdminCenterScreen(),
      ),
    ],
  );
  router.routeInformationProvider.addListener(() {
    final location = router.routeInformationProvider.value.uri.toString();
    unawaited(LastRouteMemory().save(location));
  });
  ref.onDispose(router.dispose);
  return router;
});

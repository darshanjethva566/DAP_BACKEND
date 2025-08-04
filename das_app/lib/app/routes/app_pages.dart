import 'package:get/get.dart';
import 'package:das_app/app/modules/home/views/home_view.dart';
import 'package:das_app/app/modules/home/bindings/home_binding.dart';
import 'package:das_app/app/modules/auth/views/login_view.dart';
import 'package:das_app/app/modules/auth/views/register_view.dart';
import 'package:das_app/app/modules/auth/bindings/auth_binding.dart';
import 'package:das_app/app/modules/appointments/views/client_appointments_view.dart';
import 'package:das_app/app/modules/appointments/views/user_appointments_view.dart';
import 'package:das_app/app/modules/appointments/views/create_appointment_view.dart';
import 'package:das_app/app/modules/appointments/bindings/appointments_binding.dart';
import 'package:das_app/app/modules/profile/views/profile_view.dart';
import 'package:das_app/app/modules/profile/views/edit_user_profile_view.dart';
import 'package:das_app/app/modules/profile/views/edit_business_profile_view.dart';
import 'package:das_app/app/modules/profile/bindings/profile_binding.dart';
import 'package:das_app/app/modules/providers/views/providers_view.dart';
import 'package:das_app/app/modules/analytics/views/analytics_view.dart';
import 'package:das_app/app/modules/client/views/client_users_view.dart';
import 'package:das_app/app/modules/client/views/user_detail_view.dart';
import 'package:das_app/app/modules/client/bindings/client_users_binding.dart';
import 'package:get_storage/get_storage.dart';

part 'app_routes.dart';

class AppPages {
  AppPages._();

  static String get initialRoute {
    final box = GetStorage();
    final token = box.read('token');
    final user = box.read('user_id');
    if (token != null && user != null) {
      return Routes.HOME;
    }
    return Routes.LOGIN;
  }

  static String get INITIAL => initialRoute;

  static final routes = [
    GetPage(
      name: Routes.HOME,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: Routes.LOGIN,
      page: () => const LoginView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: Routes.REGISTER,
      page: () => const RegisterView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: Routes.CLIENT_APPOINTMENTS,
      page: () => const ClientAppointmentsView(),
      binding: AppointmentsBinding(),
    ),
    GetPage(
      name: Routes.CLIENT_USERS,
      page: () => const ClientUsersView(),
      binding: ClientUsersBinding(),
    ),
    GetPage(
      name: Routes.USER_DETAIL,
      page: () => UserDetailView(user: Get.arguments['user']),
      binding: ClientUsersBinding(),
    ),
    GetPage(
      name: Routes.USER_APPOINTMENTS,
      page: () => UserAppointmentsView(),
      binding: AppointmentsBinding(),
    ),
    GetPage(
      name: Routes.PROFILE,
      page: () => const ProfileView(),
      binding: ProfileBinding(),
    ),
    GetPage(
      name: Routes.EDIT_USER_PROFILE,
      page: () => const EditUserProfileView(),
      binding: ProfileBinding(),
    ),
    GetPage(
      name: Routes.EDIT_BUSINESS_PROFILE,
      page: () => const EditBusinessProfileView(),
      binding: ProfileBinding(),
    ),
    GetPage(
      name: Routes.PROVIDERS,
      page: () => const ProvidersView(),
    ),
    GetPage(
      name: Routes.ANALYTICS,
      page: () => const AnalyticsView(),
    ),
    GetPage(
      name: Routes.CREATE_APPOINTMENT,
      page: () => const CreateAppointmentView(),
      binding: AppointmentsBinding(),
    ),
    GetPage(
      name: Routes.SETTINGS,
      page: () => const ProfileView(), // Temporary placeholder
      binding: ProfileBinding(),
    ),
  ];
} 
part of 'app_pages.dart';

abstract class Routes {
  Routes._();
  
  static const HOME = '/home';
  static const LOGIN = '/login';
  static const REGISTER = '/register';
  static const CLIENT_APPOINTMENTS = '/client/appointments';
  static const CLIENT_USERS = '/client/users';
  static const USER_DETAIL = '/client/users/detail';
  static const USER_APPOINTMENTS = '/user/appointments';
  static const PROFILE = '/profile';
  static const EDIT_USER_PROFILE = '/profile/edit/user';
  static const EDIT_BUSINESS_PROFILE = '/profile/edit/business';
  static const PROVIDERS = '/providers';
  static const ANALYTICS = '/analytics';
  static const CREATE_APPOINTMENT = '/appointments/create';
  static const SETTINGS = '/settings';
} 
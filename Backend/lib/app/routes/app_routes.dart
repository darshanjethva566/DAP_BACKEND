part of 'app_pages.dart';

abstract class Routes {
  Routes._();
  static const SPLASH = _Paths.SPLASH;
  static const LOGIN = _Paths.LOGIN;
  static const REGISTER = _Paths.REGISTER;
  static const HOME = _Paths.HOME;
  static const APPOINTMENTS = HOME + _Paths.APPOINTMENTS;
  static const PROFILE = HOME + _Paths.PROFILE;
  static const APPOINTMENT_DETAILS = _Paths.APPOINTMENT_DETAILS;
  static const CREATE_APPOINTMENT = _Paths.CREATE_APPOINTMENT;
  static const CLIENT_DETAILS = _Paths.CLIENT_DETAILS;
  static const SETTINGS = _Paths.SETTINGS;
}

abstract class _Paths {
  _Paths._();
  static const SPLASH = '/splash';
  static const LOGIN = '/login';
  static const REGISTER = '/register';
  static const HOME = '/home';
  static const APPOINTMENTS = '/appointments';
  static const PROFILE = '/profile';
  static const APPOINTMENT_DETAILS = '/appointment-details';
  static const CREATE_APPOINTMENT = '/create-appointment';
  static const CLIENT_DETAILS = '/client-details';
  static const SETTINGS = '/settings';
} 
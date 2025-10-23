import 'package:shared_preferences/shared_preferences.dart';

class SchoolSettingsService {
  static const String _schoolNameKey = 'school_name';
  static const String _schoolAddressKey = 'school_address';
  static const String _schoolPhoneKey = 'school_phone';
  static const String _schoolEmailKey = 'school_email';

  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // School Name
  static Future<void> setSchoolName(String name) async {
    await _prefs?.setString(_schoolNameKey, name);
  }

  static String getSchoolName() {
    return _prefs?.getString(_schoolNameKey) ?? 'Your School Name';
  }

  // School Address
  static Future<void> setSchoolAddress(String address) async {
    await _prefs?.setString(_schoolAddressKey, address);
  }

  static String getSchoolAddress() {
    return _prefs?.getString(_schoolAddressKey) ?? '';
  }

  // School Phone
  static Future<void> setSchoolPhone(String phone) async {
    await _prefs?.setString(_schoolPhoneKey, phone);
  }

  static String getSchoolPhone() {
    return _prefs?.getString(_schoolPhoneKey) ?? '';
  }

  // School Email
  static Future<void> setSchoolEmail(String email) async {
    await _prefs?.setString(_schoolEmailKey, email);
  }

  static String getSchoolEmail() {
    return _prefs?.getString(_schoolEmailKey) ?? '';
  }

  // Get all school info
  static Map<String, String> getSchoolInfo() {
    return {
      'name': getSchoolName(),
      'address': getSchoolAddress(),
      'phone': getSchoolPhone(),
      'email': getSchoolEmail(),
    };
  }

  // Check if school info is configured
  static bool isSchoolConfigured() {
    final name = getSchoolName();
    return name.isNotEmpty && name != 'Your School Name';
  }
}

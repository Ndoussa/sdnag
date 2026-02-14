import '../database/local_db_helper_web.dart';

class AuthService {
  static Future<bool> verifierCode(String code) async {
    return await LocalDBHelperWeb.verifierAuthentification(code);
  }
}

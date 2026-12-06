import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class CacheHelper {
  static final secure = FlutterSecureStorage();
  
  static  Future<void> saveToken(String value) async{
   return await secure.write(key: "token", value: value);
  }
  static  Future<String> readToken() async{
    return await secure.read(key: "token")??"";
  }
  static  Future<void> deleteToken() async{
    return await secure.delete(key: "token");
  }
}
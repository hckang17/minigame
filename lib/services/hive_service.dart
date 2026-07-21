// lib/services/hive_service.dart

import 'dart:convert';
import 'package:hive_flutter/adapters.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;
import 'package:mygame/model/user_data.dart';

class HiveService {
  static const String _boxName = "mygame"; // TODO :: box이름 변경하기.
  static const String userDataKey = "user_data"; // UserData 저장용 key

  // Hive 초기화 및 기본 박스 열기
  static Future<bool> initHive() async {
    if (kIsWeb) {
      await Hive.initFlutter(); // 웹에서는 이 방식을 사용
    } else {
      try {
        final appDocumentDir = await getApplicationDocumentsDirectory();
        Hive.init(appDocumentDir.path); // 모바일에서는 path_provider 사용
      } catch (error) {
        debugPrint('하이브 저장소 초기화 실패. 에러코드 : $error');
        return false;
      }
    }

    await Hive.openBox(_boxName); // 모든 플랫폼에서 박스 열기
    debugPrint('HIVE저장소 초기화 성공... [HiveService]');
    return true;
  }

  static bool checkHive() {
    return Hive.isBoxOpen(_boxName);
  }

  // ───────────────── 기본 유틸 (기존 코드 유지) ─────────────────

  static Future<bool> saveIntData(String key, int value) async {
    var box = Hive.box(_boxName);
    try {
      String intString = value.toString();
      await box.put(key, intString);
      debugPrint('[하이브 데이터 저장]\nKey : $key, Value : $value');
      return true;
    } catch (error) {
      debugPrint('[하이브 데이터 저장] 실패... 에러코드 : $error');
      return false;
    }
  }

  static Future<bool> saveStringData(String key, String value) async {
    var box = Hive.box(_boxName);
    try {
      await box.put(key, value);
      debugPrint('[하이브 데이터 저장]\nKey : $key, Value : $value');
      return true;
    } catch (error) {
      debugPrint('[하이브 데이터 저장] 실패... 에러코드 : $error');
      return false;
    }
  }

  // 데이터 저장 (JSON 형식, Map → String)
  static Future<bool> saveData(String key, Map<String, dynamic> value) async {
    var box = Hive.box(_boxName);
    try {
      String jsonString = jsonEncode(value);
      await box.put(key, jsonString);
      debugPrint('[하이브 데이터 저장]\nKey : $key\nValue : $value');
      return true;
    } catch (error) {
      debugPrint('[하이브 데이터 저장] 실패... 에러코드 : $error');
      return false;
    }
  }

  // 데이터 불러오기 (JSON 형식, String 그대로 반환)
  static Future<String?> retrieveData(String key) async {
    debugPrint('하이브 데이터 로드... [HiveService - retrieveData]');
    debugPrint('로드할 데이터 키 : $key');
    var box = Hive.box(_boxName);
    var jsonString = box.get(key);
    debugPrint('로그된 데이터 값 : $jsonString');
    if (jsonString != null) {
      return jsonString;
    }
    return null; // 키에 해당하는 데이터가 없을 경우 null 반환
  }

  static Future<bool> clearAllData() async {
    var box = Hive.box(_boxName);
    try {
      await box.clear(); // 박스 내 모든 키-값 쌍 삭제
      debugPrint(
        '[하이브 데이터 클리어] 모든 항목 삭제 완료! - [HiveService - clearAllData]',
      );
      return true;
    } catch (error) {
      debugPrint('[하이브 데이터 클리어] 클리어 실패... 에러코드 : $error');
      return false;
    }
  }

  static Future<void> deleteData(String key) async {
    debugPrint('하이브 저장소 $key 항목 삭제 요청... [HiveService - deleteData]');
    var box = Hive.box(_boxName);

    await box.delete(key);
    debugPrint('$key 항목 삭제완료 [HiveService - deleteData]');
  }

  // Hive 종료
  static void closeHive() {
    Hive.close();
  }

  // ───────────────── UserData 전용 헬퍼 ─────────────────

  /// 🔥 UserData 전체를 한 번에 저장
  static Future<bool> saveUserData(UserData data) async {
    final map = data.toJson();
    return await saveData(userDataKey, map);
  }

  /// 🔥 UserData 불러오기 (없거나 실패 시 기본값 반환)
  static Future<UserData> loadUserData() async {
    final jsonString = await retrieveData(userDataKey);

    if (jsonString == null) {
      debugPrint('[HiveService] 저장된 UserData 없음 → 기본값 반환');
      return UserData(); // 기본값
    }

    try {
      final Map<String, dynamic> map =
          jsonDecode(jsonString) as Map<String, dynamic>;
      final userData = UserData.fromJson(map);
      debugPrint('[HiveService] UserData 로드 성공: $userData');
      return userData;
    } catch (error) {
      debugPrint('[HiveService] UserData 파싱 실패, 기본값 반환. 에러: $error');
      return UserData();
    }
  }
}

import '../../../../core/constants/app_constants.dart';
import '../../../../core/services/local_storage_service.dart';

abstract class AuthLocalDataSource {
  Future<bool> isOnboarded();
  Future<void> setOnboarded(bool value);
  Future<void> cacheUserId(String userId);
  Future<String?> getCachedUserId();
  Future<void> clearCache();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  @override
  Future<bool> isOnboarded() async {
    return LocalStorageService.getBool(AppConstants.isOnboardedKey) ?? false;
  }

  @override
  Future<void> setOnboarded(bool value) async {
    await LocalStorageService.setBool(AppConstants.isOnboardedKey, value);
  }

  @override
  Future<void> cacheUserId(String userId) async {
    await LocalStorageService.setString(AppConstants.userIdKey, userId);
  }

  @override
  Future<String?> getCachedUserId() async {
    return LocalStorageService.getString(AppConstants.userIdKey);
  }

  @override
  Future<void> clearCache() async {
    await LocalStorageService.remove(AppConstants.userIdKey);
    await LocalStorageService.remove(AppConstants.isOnboardedKey);
  }
}

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$localNotificationServiceHash() =>
    r'de89fee4ec0940a94077976a66e6dcc4702c5b27';

/// See also [localNotificationService].
@ProviderFor(localNotificationService)
final localNotificationServiceProvider =
    AutoDisposeProvider<LocalNotificationService>.internal(
      localNotificationService,
      name: r'localNotificationServiceProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$localNotificationServiceHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef LocalNotificationServiceRef =
    AutoDisposeProviderRef<LocalNotificationService>;
String _$fcmServiceHash() => r'3f5808022502c2a7627f0bc27065e35c394add24';

/// See also [fcmService].
@ProviderFor(fcmService)
final fcmServiceProvider = AutoDisposeProvider<FCMService>.internal(
  fcmService,
  name: r'fcmServiceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$fcmServiceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef FcmServiceRef = AutoDisposeProviderRef<FCMService>;
String _$notificationSettingsNotifierHash() =>
    r'3b6500f4719b99e5c67e8687efe2dc3cb862a048';

/// See also [NotificationSettingsNotifier].
@ProviderFor(NotificationSettingsNotifier)
final notificationSettingsNotifierProvider =
    AsyncNotifierProvider<
      NotificationSettingsNotifier,
      NotificationSettings
    >.internal(
      NotificationSettingsNotifier.new,
      name: r'notificationSettingsNotifierProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$notificationSettingsNotifierHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$NotificationSettingsNotifier = AsyncNotifier<NotificationSettings>;
String _$notificationHistoryNotifierHash() =>
    r'acfaa7e896685c6f26cd4677cf6f8385938ffa85';

/// See also [NotificationHistoryNotifier].
@ProviderFor(NotificationHistoryNotifier)
final notificationHistoryNotifierProvider =
    AutoDisposeAsyncNotifierProvider<
      NotificationHistoryNotifier,
      List<NotificationModel>
    >.internal(
      NotificationHistoryNotifier.new,
      name: r'notificationHistoryNotifierProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$notificationHistoryNotifierHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$NotificationHistoryNotifier =
    AutoDisposeAsyncNotifier<List<NotificationModel>>;
String _$testNotificationNotifierHash() =>
    r'ab71885db511f44609b619719a4574436655fdfd';

/// See also [TestNotificationNotifier].
@ProviderFor(TestNotificationNotifier)
final testNotificationNotifierProvider =
    AutoDisposeNotifierProvider<TestNotificationNotifier, bool>.internal(
      TestNotificationNotifier.new,
      name: r'testNotificationNotifierProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$testNotificationNotifierHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$TestNotificationNotifier = AutoDisposeNotifier<bool>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package

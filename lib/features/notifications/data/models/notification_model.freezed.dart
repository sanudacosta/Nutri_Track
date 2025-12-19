// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notification_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

NotificationModel _$NotificationModelFromJson(Map<String, dynamic> json) {
  return _NotificationModel.fromJson(json);
}

/// @nodoc
mixin _$NotificationModel {
  String get id => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String get body => throw _privateConstructorUsedError;
  NotificationType get type => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime? get scheduledFor => throw _privateConstructorUsedError;
  NotificationPriority get priority => throw _privateConstructorUsedError;
  bool get isRead => throw _privateConstructorUsedError;
  bool get isLocal => throw _privateConstructorUsedError;
  bool get isScheduled => throw _privateConstructorUsedError;
  Map<String, dynamic>? get data => throw _privateConstructorUsedError;
  String? get imageUrl => throw _privateConstructorUsedError;
  String? get actionUrl => throw _privateConstructorUsedError;

  /// Serializes this NotificationModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of NotificationModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $NotificationModelCopyWith<NotificationModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $NotificationModelCopyWith<$Res> {
  factory $NotificationModelCopyWith(
    NotificationModel value,
    $Res Function(NotificationModel) then,
  ) = _$NotificationModelCopyWithImpl<$Res, NotificationModel>;
  @useResult
  $Res call({
    String id,
    String title,
    String body,
    NotificationType type,
    DateTime createdAt,
    DateTime? scheduledFor,
    NotificationPriority priority,
    bool isRead,
    bool isLocal,
    bool isScheduled,
    Map<String, dynamic>? data,
    String? imageUrl,
    String? actionUrl,
  });
}

/// @nodoc
class _$NotificationModelCopyWithImpl<$Res, $Val extends NotificationModel>
    implements $NotificationModelCopyWith<$Res> {
  _$NotificationModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of NotificationModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? body = null,
    Object? type = null,
    Object? createdAt = null,
    Object? scheduledFor = freezed,
    Object? priority = null,
    Object? isRead = null,
    Object? isLocal = null,
    Object? isScheduled = null,
    Object? data = freezed,
    Object? imageUrl = freezed,
    Object? actionUrl = freezed,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            title: null == title
                ? _value.title
                : title // ignore: cast_nullable_to_non_nullable
                      as String,
            body: null == body
                ? _value.body
                : body // ignore: cast_nullable_to_non_nullable
                      as String,
            type: null == type
                ? _value.type
                : type // ignore: cast_nullable_to_non_nullable
                      as NotificationType,
            createdAt: null == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            scheduledFor: freezed == scheduledFor
                ? _value.scheduledFor
                : scheduledFor // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            priority: null == priority
                ? _value.priority
                : priority // ignore: cast_nullable_to_non_nullable
                      as NotificationPriority,
            isRead: null == isRead
                ? _value.isRead
                : isRead // ignore: cast_nullable_to_non_nullable
                      as bool,
            isLocal: null == isLocal
                ? _value.isLocal
                : isLocal // ignore: cast_nullable_to_non_nullable
                      as bool,
            isScheduled: null == isScheduled
                ? _value.isScheduled
                : isScheduled // ignore: cast_nullable_to_non_nullable
                      as bool,
            data: freezed == data
                ? _value.data
                : data // ignore: cast_nullable_to_non_nullable
                      as Map<String, dynamic>?,
            imageUrl: freezed == imageUrl
                ? _value.imageUrl
                : imageUrl // ignore: cast_nullable_to_non_nullable
                      as String?,
            actionUrl: freezed == actionUrl
                ? _value.actionUrl
                : actionUrl // ignore: cast_nullable_to_non_nullable
                      as String?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$NotificationModelImplCopyWith<$Res>
    implements $NotificationModelCopyWith<$Res> {
  factory _$$NotificationModelImplCopyWith(
    _$NotificationModelImpl value,
    $Res Function(_$NotificationModelImpl) then,
  ) = __$$NotificationModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String title,
    String body,
    NotificationType type,
    DateTime createdAt,
    DateTime? scheduledFor,
    NotificationPriority priority,
    bool isRead,
    bool isLocal,
    bool isScheduled,
    Map<String, dynamic>? data,
    String? imageUrl,
    String? actionUrl,
  });
}

/// @nodoc
class __$$NotificationModelImplCopyWithImpl<$Res>
    extends _$NotificationModelCopyWithImpl<$Res, _$NotificationModelImpl>
    implements _$$NotificationModelImplCopyWith<$Res> {
  __$$NotificationModelImplCopyWithImpl(
    _$NotificationModelImpl _value,
    $Res Function(_$NotificationModelImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of NotificationModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? body = null,
    Object? type = null,
    Object? createdAt = null,
    Object? scheduledFor = freezed,
    Object? priority = null,
    Object? isRead = null,
    Object? isLocal = null,
    Object? isScheduled = null,
    Object? data = freezed,
    Object? imageUrl = freezed,
    Object? actionUrl = freezed,
  }) {
    return _then(
      _$NotificationModelImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        title: null == title
            ? _value.title
            : title // ignore: cast_nullable_to_non_nullable
                  as String,
        body: null == body
            ? _value.body
            : body // ignore: cast_nullable_to_non_nullable
                  as String,
        type: null == type
            ? _value.type
            : type // ignore: cast_nullable_to_non_nullable
                  as NotificationType,
        createdAt: null == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        scheduledFor: freezed == scheduledFor
            ? _value.scheduledFor
            : scheduledFor // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        priority: null == priority
            ? _value.priority
            : priority // ignore: cast_nullable_to_non_nullable
                  as NotificationPriority,
        isRead: null == isRead
            ? _value.isRead
            : isRead // ignore: cast_nullable_to_non_nullable
                  as bool,
        isLocal: null == isLocal
            ? _value.isLocal
            : isLocal // ignore: cast_nullable_to_non_nullable
                  as bool,
        isScheduled: null == isScheduled
            ? _value.isScheduled
            : isScheduled // ignore: cast_nullable_to_non_nullable
                  as bool,
        data: freezed == data
            ? _value._data
            : data // ignore: cast_nullable_to_non_nullable
                  as Map<String, dynamic>?,
        imageUrl: freezed == imageUrl
            ? _value.imageUrl
            : imageUrl // ignore: cast_nullable_to_non_nullable
                  as String?,
        actionUrl: freezed == actionUrl
            ? _value.actionUrl
            : actionUrl // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$NotificationModelImpl implements _NotificationModel {
  const _$NotificationModelImpl({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.createdAt,
    this.scheduledFor,
    this.priority = NotificationPriority.normal,
    this.isRead = false,
    this.isLocal = false,
    this.isScheduled = false,
    final Map<String, dynamic>? data,
    this.imageUrl,
    this.actionUrl,
  }) : _data = data;

  factory _$NotificationModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$NotificationModelImplFromJson(json);

  @override
  final String id;
  @override
  final String title;
  @override
  final String body;
  @override
  final NotificationType type;
  @override
  final DateTime createdAt;
  @override
  final DateTime? scheduledFor;
  @override
  @JsonKey()
  final NotificationPriority priority;
  @override
  @JsonKey()
  final bool isRead;
  @override
  @JsonKey()
  final bool isLocal;
  @override
  @JsonKey()
  final bool isScheduled;
  final Map<String, dynamic>? _data;
  @override
  Map<String, dynamic>? get data {
    final value = _data;
    if (value == null) return null;
    if (_data is EqualUnmodifiableMapView) return _data;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(value);
  }

  @override
  final String? imageUrl;
  @override
  final String? actionUrl;

  @override
  String toString() {
    return 'NotificationModel(id: $id, title: $title, body: $body, type: $type, createdAt: $createdAt, scheduledFor: $scheduledFor, priority: $priority, isRead: $isRead, isLocal: $isLocal, isScheduled: $isScheduled, data: $data, imageUrl: $imageUrl, actionUrl: $actionUrl)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$NotificationModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.body, body) || other.body == body) &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.scheduledFor, scheduledFor) ||
                other.scheduledFor == scheduledFor) &&
            (identical(other.priority, priority) ||
                other.priority == priority) &&
            (identical(other.isRead, isRead) || other.isRead == isRead) &&
            (identical(other.isLocal, isLocal) || other.isLocal == isLocal) &&
            (identical(other.isScheduled, isScheduled) ||
                other.isScheduled == isScheduled) &&
            const DeepCollectionEquality().equals(other._data, _data) &&
            (identical(other.imageUrl, imageUrl) ||
                other.imageUrl == imageUrl) &&
            (identical(other.actionUrl, actionUrl) ||
                other.actionUrl == actionUrl));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    title,
    body,
    type,
    createdAt,
    scheduledFor,
    priority,
    isRead,
    isLocal,
    isScheduled,
    const DeepCollectionEquality().hash(_data),
    imageUrl,
    actionUrl,
  );

  /// Create a copy of NotificationModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$NotificationModelImplCopyWith<_$NotificationModelImpl> get copyWith =>
      __$$NotificationModelImplCopyWithImpl<_$NotificationModelImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$NotificationModelImplToJson(this);
  }
}

abstract class _NotificationModel implements NotificationModel {
  const factory _NotificationModel({
    required final String id,
    required final String title,
    required final String body,
    required final NotificationType type,
    required final DateTime createdAt,
    final DateTime? scheduledFor,
    final NotificationPriority priority,
    final bool isRead,
    final bool isLocal,
    final bool isScheduled,
    final Map<String, dynamic>? data,
    final String? imageUrl,
    final String? actionUrl,
  }) = _$NotificationModelImpl;

  factory _NotificationModel.fromJson(Map<String, dynamic> json) =
      _$NotificationModelImpl.fromJson;

  @override
  String get id;
  @override
  String get title;
  @override
  String get body;
  @override
  NotificationType get type;
  @override
  DateTime get createdAt;
  @override
  DateTime? get scheduledFor;
  @override
  NotificationPriority get priority;
  @override
  bool get isRead;
  @override
  bool get isLocal;
  @override
  bool get isScheduled;
  @override
  Map<String, dynamic>? get data;
  @override
  String? get imageUrl;
  @override
  String? get actionUrl;

  /// Create a copy of NotificationModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$NotificationModelImplCopyWith<_$NotificationModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

NotificationSettings _$NotificationSettingsFromJson(Map<String, dynamic> json) {
  return _NotificationSettings.fromJson(json);
}

/// @nodoc
mixin _$NotificationSettings {
  // Meal Reminders
  bool get mealReminders => throw _privateConstructorUsedError;
  Map<String, int> get breakfastTime => throw _privateConstructorUsedError;
  Map<String, int> get lunchTime => throw _privateConstructorUsedError;
  Map<String, int> get dinnerTime =>
      throw _privateConstructorUsedError; // Hydration
  bool get waterReminders => throw _privateConstructorUsedError;
  int get waterReminderInterval => throw _privateConstructorUsedError; // hours
  // Progress & Goals
  bool get weightReminders => throw _privateConstructorUsedError;
  bool get goalAchievements =>
      throw _privateConstructorUsedError; // Reports & Content
  bool get weeklyReports => throw _privateConstructorUsedError;
  bool get tipsAndArticles => throw _privateConstructorUsedError; // System
  bool get systemNotifications => throw _privateConstructorUsedError;
  bool get adminAnnouncements =>
      throw _privateConstructorUsedError; // General Settings
  bool get soundEnabled => throw _privateConstructorUsedError;
  bool get vibrationEnabled => throw _privateConstructorUsedError;
  String get quietHoursStart => throw _privateConstructorUsedError;
  String get quietHoursEnd => throw _privateConstructorUsedError;

  /// Serializes this NotificationSettings to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of NotificationSettings
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $NotificationSettingsCopyWith<NotificationSettings> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $NotificationSettingsCopyWith<$Res> {
  factory $NotificationSettingsCopyWith(
    NotificationSettings value,
    $Res Function(NotificationSettings) then,
  ) = _$NotificationSettingsCopyWithImpl<$Res, NotificationSettings>;
  @useResult
  $Res call({
    bool mealReminders,
    Map<String, int> breakfastTime,
    Map<String, int> lunchTime,
    Map<String, int> dinnerTime,
    bool waterReminders,
    int waterReminderInterval,
    bool weightReminders,
    bool goalAchievements,
    bool weeklyReports,
    bool tipsAndArticles,
    bool systemNotifications,
    bool adminAnnouncements,
    bool soundEnabled,
    bool vibrationEnabled,
    String quietHoursStart,
    String quietHoursEnd,
  });
}

/// @nodoc
class _$NotificationSettingsCopyWithImpl<
  $Res,
  $Val extends NotificationSettings
>
    implements $NotificationSettingsCopyWith<$Res> {
  _$NotificationSettingsCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of NotificationSettings
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? mealReminders = null,
    Object? breakfastTime = null,
    Object? lunchTime = null,
    Object? dinnerTime = null,
    Object? waterReminders = null,
    Object? waterReminderInterval = null,
    Object? weightReminders = null,
    Object? goalAchievements = null,
    Object? weeklyReports = null,
    Object? tipsAndArticles = null,
    Object? systemNotifications = null,
    Object? adminAnnouncements = null,
    Object? soundEnabled = null,
    Object? vibrationEnabled = null,
    Object? quietHoursStart = null,
    Object? quietHoursEnd = null,
  }) {
    return _then(
      _value.copyWith(
            mealReminders: null == mealReminders
                ? _value.mealReminders
                : mealReminders // ignore: cast_nullable_to_non_nullable
                      as bool,
            breakfastTime: null == breakfastTime
                ? _value.breakfastTime
                : breakfastTime // ignore: cast_nullable_to_non_nullable
                      as Map<String, int>,
            lunchTime: null == lunchTime
                ? _value.lunchTime
                : lunchTime // ignore: cast_nullable_to_non_nullable
                      as Map<String, int>,
            dinnerTime: null == dinnerTime
                ? _value.dinnerTime
                : dinnerTime // ignore: cast_nullable_to_non_nullable
                      as Map<String, int>,
            waterReminders: null == waterReminders
                ? _value.waterReminders
                : waterReminders // ignore: cast_nullable_to_non_nullable
                      as bool,
            waterReminderInterval: null == waterReminderInterval
                ? _value.waterReminderInterval
                : waterReminderInterval // ignore: cast_nullable_to_non_nullable
                      as int,
            weightReminders: null == weightReminders
                ? _value.weightReminders
                : weightReminders // ignore: cast_nullable_to_non_nullable
                      as bool,
            goalAchievements: null == goalAchievements
                ? _value.goalAchievements
                : goalAchievements // ignore: cast_nullable_to_non_nullable
                      as bool,
            weeklyReports: null == weeklyReports
                ? _value.weeklyReports
                : weeklyReports // ignore: cast_nullable_to_non_nullable
                      as bool,
            tipsAndArticles: null == tipsAndArticles
                ? _value.tipsAndArticles
                : tipsAndArticles // ignore: cast_nullable_to_non_nullable
                      as bool,
            systemNotifications: null == systemNotifications
                ? _value.systemNotifications
                : systemNotifications // ignore: cast_nullable_to_non_nullable
                      as bool,
            adminAnnouncements: null == adminAnnouncements
                ? _value.adminAnnouncements
                : adminAnnouncements // ignore: cast_nullable_to_non_nullable
                      as bool,
            soundEnabled: null == soundEnabled
                ? _value.soundEnabled
                : soundEnabled // ignore: cast_nullable_to_non_nullable
                      as bool,
            vibrationEnabled: null == vibrationEnabled
                ? _value.vibrationEnabled
                : vibrationEnabled // ignore: cast_nullable_to_non_nullable
                      as bool,
            quietHoursStart: null == quietHoursStart
                ? _value.quietHoursStart
                : quietHoursStart // ignore: cast_nullable_to_non_nullable
                      as String,
            quietHoursEnd: null == quietHoursEnd
                ? _value.quietHoursEnd
                : quietHoursEnd // ignore: cast_nullable_to_non_nullable
                      as String,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$NotificationSettingsImplCopyWith<$Res>
    implements $NotificationSettingsCopyWith<$Res> {
  factory _$$NotificationSettingsImplCopyWith(
    _$NotificationSettingsImpl value,
    $Res Function(_$NotificationSettingsImpl) then,
  ) = __$$NotificationSettingsImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    bool mealReminders,
    Map<String, int> breakfastTime,
    Map<String, int> lunchTime,
    Map<String, int> dinnerTime,
    bool waterReminders,
    int waterReminderInterval,
    bool weightReminders,
    bool goalAchievements,
    bool weeklyReports,
    bool tipsAndArticles,
    bool systemNotifications,
    bool adminAnnouncements,
    bool soundEnabled,
    bool vibrationEnabled,
    String quietHoursStart,
    String quietHoursEnd,
  });
}

/// @nodoc
class __$$NotificationSettingsImplCopyWithImpl<$Res>
    extends _$NotificationSettingsCopyWithImpl<$Res, _$NotificationSettingsImpl>
    implements _$$NotificationSettingsImplCopyWith<$Res> {
  __$$NotificationSettingsImplCopyWithImpl(
    _$NotificationSettingsImpl _value,
    $Res Function(_$NotificationSettingsImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of NotificationSettings
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? mealReminders = null,
    Object? breakfastTime = null,
    Object? lunchTime = null,
    Object? dinnerTime = null,
    Object? waterReminders = null,
    Object? waterReminderInterval = null,
    Object? weightReminders = null,
    Object? goalAchievements = null,
    Object? weeklyReports = null,
    Object? tipsAndArticles = null,
    Object? systemNotifications = null,
    Object? adminAnnouncements = null,
    Object? soundEnabled = null,
    Object? vibrationEnabled = null,
    Object? quietHoursStart = null,
    Object? quietHoursEnd = null,
  }) {
    return _then(
      _$NotificationSettingsImpl(
        mealReminders: null == mealReminders
            ? _value.mealReminders
            : mealReminders // ignore: cast_nullable_to_non_nullable
                  as bool,
        breakfastTime: null == breakfastTime
            ? _value._breakfastTime
            : breakfastTime // ignore: cast_nullable_to_non_nullable
                  as Map<String, int>,
        lunchTime: null == lunchTime
            ? _value._lunchTime
            : lunchTime // ignore: cast_nullable_to_non_nullable
                  as Map<String, int>,
        dinnerTime: null == dinnerTime
            ? _value._dinnerTime
            : dinnerTime // ignore: cast_nullable_to_non_nullable
                  as Map<String, int>,
        waterReminders: null == waterReminders
            ? _value.waterReminders
            : waterReminders // ignore: cast_nullable_to_non_nullable
                  as bool,
        waterReminderInterval: null == waterReminderInterval
            ? _value.waterReminderInterval
            : waterReminderInterval // ignore: cast_nullable_to_non_nullable
                  as int,
        weightReminders: null == weightReminders
            ? _value.weightReminders
            : weightReminders // ignore: cast_nullable_to_non_nullable
                  as bool,
        goalAchievements: null == goalAchievements
            ? _value.goalAchievements
            : goalAchievements // ignore: cast_nullable_to_non_nullable
                  as bool,
        weeklyReports: null == weeklyReports
            ? _value.weeklyReports
            : weeklyReports // ignore: cast_nullable_to_non_nullable
                  as bool,
        tipsAndArticles: null == tipsAndArticles
            ? _value.tipsAndArticles
            : tipsAndArticles // ignore: cast_nullable_to_non_nullable
                  as bool,
        systemNotifications: null == systemNotifications
            ? _value.systemNotifications
            : systemNotifications // ignore: cast_nullable_to_non_nullable
                  as bool,
        adminAnnouncements: null == adminAnnouncements
            ? _value.adminAnnouncements
            : adminAnnouncements // ignore: cast_nullable_to_non_nullable
                  as bool,
        soundEnabled: null == soundEnabled
            ? _value.soundEnabled
            : soundEnabled // ignore: cast_nullable_to_non_nullable
                  as bool,
        vibrationEnabled: null == vibrationEnabled
            ? _value.vibrationEnabled
            : vibrationEnabled // ignore: cast_nullable_to_non_nullable
                  as bool,
        quietHoursStart: null == quietHoursStart
            ? _value.quietHoursStart
            : quietHoursStart // ignore: cast_nullable_to_non_nullable
                  as String,
        quietHoursEnd: null == quietHoursEnd
            ? _value.quietHoursEnd
            : quietHoursEnd // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$NotificationSettingsImpl implements _NotificationSettings {
  const _$NotificationSettingsImpl({
    this.mealReminders = true,
    final Map<String, int> breakfastTime = const {'hour': 8, 'minute': 0},
    final Map<String, int> lunchTime = const {'hour': 12, 'minute': 30},
    final Map<String, int> dinnerTime = const {'hour': 19, 'minute': 0},
    this.waterReminders = true,
    this.waterReminderInterval = 2,
    this.weightReminders = false,
    this.goalAchievements = true,
    this.weeklyReports = true,
    this.tipsAndArticles = false,
    this.systemNotifications = true,
    this.adminAnnouncements = true,
    this.soundEnabled = true,
    this.vibrationEnabled = true,
    this.quietHoursStart = '08:00',
    this.quietHoursEnd = '22:00',
  }) : _breakfastTime = breakfastTime,
       _lunchTime = lunchTime,
       _dinnerTime = dinnerTime;

  factory _$NotificationSettingsImpl.fromJson(Map<String, dynamic> json) =>
      _$$NotificationSettingsImplFromJson(json);

  // Meal Reminders
  @override
  @JsonKey()
  final bool mealReminders;
  final Map<String, int> _breakfastTime;
  @override
  @JsonKey()
  Map<String, int> get breakfastTime {
    if (_breakfastTime is EqualUnmodifiableMapView) return _breakfastTime;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_breakfastTime);
  }

  final Map<String, int> _lunchTime;
  @override
  @JsonKey()
  Map<String, int> get lunchTime {
    if (_lunchTime is EqualUnmodifiableMapView) return _lunchTime;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_lunchTime);
  }

  final Map<String, int> _dinnerTime;
  @override
  @JsonKey()
  Map<String, int> get dinnerTime {
    if (_dinnerTime is EqualUnmodifiableMapView) return _dinnerTime;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_dinnerTime);
  }

  // Hydration
  @override
  @JsonKey()
  final bool waterReminders;
  @override
  @JsonKey()
  final int waterReminderInterval;
  // hours
  // Progress & Goals
  @override
  @JsonKey()
  final bool weightReminders;
  @override
  @JsonKey()
  final bool goalAchievements;
  // Reports & Content
  @override
  @JsonKey()
  final bool weeklyReports;
  @override
  @JsonKey()
  final bool tipsAndArticles;
  // System
  @override
  @JsonKey()
  final bool systemNotifications;
  @override
  @JsonKey()
  final bool adminAnnouncements;
  // General Settings
  @override
  @JsonKey()
  final bool soundEnabled;
  @override
  @JsonKey()
  final bool vibrationEnabled;
  @override
  @JsonKey()
  final String quietHoursStart;
  @override
  @JsonKey()
  final String quietHoursEnd;

  @override
  String toString() {
    return 'NotificationSettings(mealReminders: $mealReminders, breakfastTime: $breakfastTime, lunchTime: $lunchTime, dinnerTime: $dinnerTime, waterReminders: $waterReminders, waterReminderInterval: $waterReminderInterval, weightReminders: $weightReminders, goalAchievements: $goalAchievements, weeklyReports: $weeklyReports, tipsAndArticles: $tipsAndArticles, systemNotifications: $systemNotifications, adminAnnouncements: $adminAnnouncements, soundEnabled: $soundEnabled, vibrationEnabled: $vibrationEnabled, quietHoursStart: $quietHoursStart, quietHoursEnd: $quietHoursEnd)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$NotificationSettingsImpl &&
            (identical(other.mealReminders, mealReminders) ||
                other.mealReminders == mealReminders) &&
            const DeepCollectionEquality().equals(
              other._breakfastTime,
              _breakfastTime,
            ) &&
            const DeepCollectionEquality().equals(
              other._lunchTime,
              _lunchTime,
            ) &&
            const DeepCollectionEquality().equals(
              other._dinnerTime,
              _dinnerTime,
            ) &&
            (identical(other.waterReminders, waterReminders) ||
                other.waterReminders == waterReminders) &&
            (identical(other.waterReminderInterval, waterReminderInterval) ||
                other.waterReminderInterval == waterReminderInterval) &&
            (identical(other.weightReminders, weightReminders) ||
                other.weightReminders == weightReminders) &&
            (identical(other.goalAchievements, goalAchievements) ||
                other.goalAchievements == goalAchievements) &&
            (identical(other.weeklyReports, weeklyReports) ||
                other.weeklyReports == weeklyReports) &&
            (identical(other.tipsAndArticles, tipsAndArticles) ||
                other.tipsAndArticles == tipsAndArticles) &&
            (identical(other.systemNotifications, systemNotifications) ||
                other.systemNotifications == systemNotifications) &&
            (identical(other.adminAnnouncements, adminAnnouncements) ||
                other.adminAnnouncements == adminAnnouncements) &&
            (identical(other.soundEnabled, soundEnabled) ||
                other.soundEnabled == soundEnabled) &&
            (identical(other.vibrationEnabled, vibrationEnabled) ||
                other.vibrationEnabled == vibrationEnabled) &&
            (identical(other.quietHoursStart, quietHoursStart) ||
                other.quietHoursStart == quietHoursStart) &&
            (identical(other.quietHoursEnd, quietHoursEnd) ||
                other.quietHoursEnd == quietHoursEnd));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    mealReminders,
    const DeepCollectionEquality().hash(_breakfastTime),
    const DeepCollectionEquality().hash(_lunchTime),
    const DeepCollectionEquality().hash(_dinnerTime),
    waterReminders,
    waterReminderInterval,
    weightReminders,
    goalAchievements,
    weeklyReports,
    tipsAndArticles,
    systemNotifications,
    adminAnnouncements,
    soundEnabled,
    vibrationEnabled,
    quietHoursStart,
    quietHoursEnd,
  );

  /// Create a copy of NotificationSettings
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$NotificationSettingsImplCopyWith<_$NotificationSettingsImpl>
  get copyWith =>
      __$$NotificationSettingsImplCopyWithImpl<_$NotificationSettingsImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$NotificationSettingsImplToJson(this);
  }
}

abstract class _NotificationSettings implements NotificationSettings {
  const factory _NotificationSettings({
    final bool mealReminders,
    final Map<String, int> breakfastTime,
    final Map<String, int> lunchTime,
    final Map<String, int> dinnerTime,
    final bool waterReminders,
    final int waterReminderInterval,
    final bool weightReminders,
    final bool goalAchievements,
    final bool weeklyReports,
    final bool tipsAndArticles,
    final bool systemNotifications,
    final bool adminAnnouncements,
    final bool soundEnabled,
    final bool vibrationEnabled,
    final String quietHoursStart,
    final String quietHoursEnd,
  }) = _$NotificationSettingsImpl;

  factory _NotificationSettings.fromJson(Map<String, dynamic> json) =
      _$NotificationSettingsImpl.fromJson;

  // Meal Reminders
  @override
  bool get mealReminders;
  @override
  Map<String, int> get breakfastTime;
  @override
  Map<String, int> get lunchTime;
  @override
  Map<String, int> get dinnerTime; // Hydration
  @override
  bool get waterReminders;
  @override
  int get waterReminderInterval; // hours
  // Progress & Goals
  @override
  bool get weightReminders;
  @override
  bool get goalAchievements; // Reports & Content
  @override
  bool get weeklyReports;
  @override
  bool get tipsAndArticles; // System
  @override
  bool get systemNotifications;
  @override
  bool get adminAnnouncements; // General Settings
  @override
  bool get soundEnabled;
  @override
  bool get vibrationEnabled;
  @override
  String get quietHoursStart;
  @override
  String get quietHoursEnd;

  /// Create a copy of NotificationSettings
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$NotificationSettingsImplCopyWith<_$NotificationSettingsImpl>
  get copyWith => throw _privateConstructorUsedError;
}

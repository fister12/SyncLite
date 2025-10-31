import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../models/user.dart' as model;
import '../models/video.dart' as model;
import '../models/notification.dart' as model;

// Tables
part 'app_database.g.dart';

// Users table
class Users extends Table {
  TextColumn get id => text()();
  TextColumn get email => text()();
  TextColumn get name => text()();
  TextColumn get role => text().withDefault(const Constant('user'))();
  TextColumn get avatar => text().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  BoolColumn get synced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

// Videos table
class Videos extends Table {
  TextColumn get videoId => text()();
  TextColumn get title => text()();
  TextColumn get description => text()();
  TextColumn get thumbnailUrl => text()();
  TextColumn get channelId => text()();
  TextColumn get channelTitle => text()();
  DateTimeColumn get publishedAt => dateTime()();
  IntColumn get durationSeconds => integer()();
  IntColumn get viewCount => integer().withDefault(const Constant(0))();
  IntColumn get likeCount => integer().withDefault(const Constant(0))();
  TextColumn get categoryId => text().nullable()();
  TextColumn get tags => text().withDefault(const Constant('[]'))(); // JSON array as string
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  BoolColumn get synced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {videoId};
}

// Video progress table
class VideoProgresses extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get videoId => text()();
  IntColumn get positionSeconds => integer().withDefault(const Constant(0))();
  RealColumn get completedPercent => real().withDefault(const Constant(0.0))();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  BoolColumn get synced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

// Favorites table
class Favorites extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get videoId => text()();
  DateTimeColumn get createdAt => dateTime()();
  BoolColumn get synced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

// Notifications table
class Notifications extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get title => text()();
  TextColumn get message => text()();
  TextColumn get type => text()();
  BoolColumn get isRead => boolean().withDefault(const Constant(false))();
  TextColumn get data => text().nullable()(); // JSON data as string
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  BoolColumn get synced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

// FCM Tokens table
class FcmTokens extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get token => text()();
  TextColumn get platform => text()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();
  BoolColumn get synced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [
  Users,
  Videos,
  VideoProgresses,
  Favorites,
  Notifications,
  FcmTokens,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        // Handle schema upgrades here
      },
    );
  }

  // User operations
  Future<List<User>> getAllUsers() => select(users).get();
  Future<User?> getUserById(String id) =>
      (select(users)..where((u) => u.id.equals(id))).getSingleOrNull();

  Future<void> insertUser(UsersCompanion user) => into(users).insert(user);
  Future<void> updateUser(UsersCompanion user) => update(users).replace(user);
  Future<void> deleteUser(String id) =>
      (delete(users)..where((u) => u.id.equals(id))).go();

  // Video operations
  Future<List<Video>> getAllVideos() => select(videos).get();
  Future<Video?> getVideoById(String videoId) =>
      (select(videos)..where((v) => v.videoId.equals(videoId))).getSingleOrNull();

  Future<void> insertVideo(VideosCompanion video) => into(videos).insert(video);
  Future<void> updateVideo(VideosCompanion video) => update(videos).replace(video);

  // Video progress operations
  Future<List<VideoProgress>> getUserVideoProgresses(String userId) =>
      (select(videoProgresses)..where((vp) => vp.userId.equals(userId))).get();

  Future<VideoProgress?> getVideoProgress(String userId, String videoId) =>
      (select(videoProgresses)
            ..where((vp) => vp.userId.equals(userId) & vp.videoId.equals(videoId)))
          .getSingleOrNull();

  Future<void> insertVideoProgress(VideoProgressesCompanion progress) =>
      into(videoProgresses).insert(progress);
  Future<void> updateVideoProgress(VideoProgressesCompanion progress) =>
      update(videoProgresses).replace(progress);

  // Favorites operations
  Future<List<Favorite>> getUserFavorites(String userId) =>
      (select(favorites)..where((f) => f.userId.equals(userId))).get();

  Future<bool> isVideoFavorited(String userId, String videoId) async {
    final result = await (select(favorites)
          ..where((f) => f.userId.equals(userId) & f.videoId.equals(videoId)))
        .getSingleOrNull();
    return result != null;
  }

  Future<void> addFavorite(FavoritesCompanion favorite) =>
      into(favorites).insert(favorite);
  Future<void> removeFavorite(String userId, String videoId) =>
      (delete(favorites)
            ..where((f) => f.userId.equals(userId) & f.videoId.equals(videoId)))
          .go();

  // Notification operations
  Future<List<Notification>> getUserNotifications(String userId, {int? limit}) {
    final query = select(notifications)
      ..where((n) => n.userId.equals(userId))
      ..orderBy([(n) => OrderingTerm.desc(n.createdAt)]);
    
    if (limit != null) {
      query.limit(limit);
    }
    
    return query.get();
  }

  Future<int> getUnreadNotificationCount(String userId) async {
    final count = countAll();
    final query = selectOnly(notifications)
      ..addColumns([count])
      ..where(notifications.userId.equals(userId) & notifications.isRead.equals(false));
    
    final result = await query.getSingle();
    return result.read(count) ?? 0;
  }

  Future<void> insertNotification(NotificationsCompanion notification) =>
      into(notifications).insert(notification);
  Future<void> markNotificationAsRead(String id) =>
      (update(notifications)..where((n) => n.id.equals(id)))
          .write(NotificationsCompanion(isRead: Value(true)));

  // FCM Token operations
  Future<List<FcmToken>> getUserTokens(String userId) =>
      (select(fcmTokens)..where((t) => t.userId.equals(userId) & t.isActive.equals(true))).get();

  Future<void> insertToken(FcmTokensCompanion token) => into(fcmTokens).insert(token);
  Future<void> deactivateToken(String token) =>
      (update(fcmTokens)..where((t) => t.token.equals(token)))
          .write(FcmTokensCompanion(isActive: Value(false)));

  // Sync operations
  Future<List<T>> getUnsyncedItems<T extends Table, D>(
      TableInfo<T, D> table) async {
    // This would be used to get items that need to be synced to the server
    return [];
  }

  Future<void> markAsSynced<T extends Table, D>(
      TableInfo<T, D> table, String id) async {
    // Mark items as synced after successful server sync
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'streamsync.db'));
    return NativeDatabase.createInBackground(file);
  });
}
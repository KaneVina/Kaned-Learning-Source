import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import '../config.dart';
import '../data/sample_data.dart';
import '../model/item.dart';

/// Làm việc trực tiếp với SQLite (singleton): DatabaseHelper.instance
///
/// Bảng được TẠO TỰ ĐỘNG từ kFields (config.dart): mỗi field = 1 cột,
/// kiểu cột theo FieldType (text -> TEXT, integer -> INTEGER, decimal -> REAL...).
/// KHÔNG cần sửa file này khi đổi đề.
///
/// Tên file database có chứa schemaSignature() (xem model/item.dart): đổi đề
/// hoặc tăng kDataVersion thì app tự tạo database MỚI và nạp lại dữ liệu mẫu,
/// không bị lỗi "no such table" / "no such column", không cần Clear data.
class DatabaseHelper {
  static final String _databaseName = 'app_${schemaSignature()}.db';
  static const int _databaseVersion = 1;
  static const String _tableName = kTableName;

  DatabaseHelper._privateConstructor();
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  Future<Database>? _opening;

  /// Mở DB 1 lần duy nhất, các lần sau dùng lại.
  Future<Database> get database async {
    final opening = _opening ??= _initDatabase();
    try {
      return await opening;
    } catch (_) {
      _opening = null; // lần sau cho phép thử mở lại
      rethrow;
    }
  }

  Future<Database> _initDatabase() async {
    // Chạy trên trình duyệt web: phải đổi sang factory dành cho web
    // (và chạy `dart run sqflite_common_ffi_web:setup` 1 lần, xem README.md)
    if (kIsWeb) {
      databaseFactory = databaseFactoryFfiWeb;
      return openDatabase(
        _databaseName,
        version: _databaseVersion,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      );
    }
    // Chạy trên Android / iOS / macOS
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _databaseName);
    return openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  /// Câu CREATE TABLE sinh từ kFields. Ví dụ với đề Phone:
  ///   CREATE TABLE "phones" ("id" INTEGER PRIMARY KEY AUTOINCREMENT,
  ///     "name" TEXT NOT NULL, "price" INTEGER NOT NULL, ...)
  String _createTableSql() {
    final columns = <String>['"id" INTEGER PRIMARY KEY AUTOINCREMENT'];
    for (final field in kFields) {
      columns.add(
        '"${field.key}" ${field.sqlType}${field.required ? ' NOT NULL' : ''}',
      );
    }
    return 'CREATE TABLE "$_tableName" (${columns.join(', ')})';
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute(_createTableSql());

    // ===== KHỞI TẠO DỮ LIỆU MẪU (file dataSample.txt của đề) =====
    // Dữ liệu dán ở data/sample_data.dart (KHÔNG dán ở đây). Mỗi phần tử được
    // INSERT vào bảng ngay khi bảng vừa được tạo. Giữ nguyên id trong dữ liệu;
    // id = null thì SQLite tự tăng. Trùng id thì bỏ qua dòng đó.
    // (dùng db.insert + Map nên chữ có dấu ' như Campbell's không bị lỗi)
    if (kSeedSampleData) {
      final batch = db.batch();
      for (final raw in kSampleData) {
        batch.insert(
          _tableName,
          Item.fromMap(raw).toMap(),
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
      await batch.commit(noResult: true);
    }
  }

  // Tăng _databaseVersion => xóa bảng cũ, tạo lại bảng mới (dữ liệu cũ mất)
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    await db.execute('DROP TABLE IF EXISTS "$_tableName"');
    await _onCreate(db, newVersion);
  }

  /// Map để ghi xuống DB: bỏ id (SQLite tự tăng id)
  Map<String, Object?> _valuesWithoutId(Item item) {
    final values = item.toMap();
    values.remove('id');
    return values;
  }

  // ----------------------------- CRUD -----------------------------

  /// Lấy tất cả (theo thứ tự thêm vào: id nhỏ lên trước)
  Future<List<Item>> getAll() async {
    final db = await database;
    final maps = await db.query(_tableName, orderBy: 'id ASC');
    return [for (final map in maps) Item.fromMap(map)];
  }

  /// TÌM KIẾM (backend): lấy các dòng mà BẤT KỲ field `searchable: true` nào
  /// chứa từ khóa. Dùng SQL LIKE (không phân biệt hoa/thường với chữ không dấu a-z).
  /// Không field nào searchable thì trả về tất cả.
  Future<List<Item>> search(String keyword) async {
    final searchable = [
      for (final field in kFields)
        if (field.searchable) field,
    ];
    if (searchable.isEmpty) return getAll();
    final db = await database;
    final pattern = '%${_escapeLike(keyword.trim())}%';
    const like = r" LIKE ? ESCAPE '\'";
    final maps = await db.query(
      _tableName,
      where: [
        for (final field in searchable) '"${field.key}"$like',
      ].join(' OR '),
      whereArgs: [for (final _ in searchable) pattern],
      orderBy: 'id ASC',
    );
    return [for (final map in maps) Item.fromMap(map)];
  }

  /// Các ký tự đặc biệt của LIKE (% _ \) được coi là chữ thường
  String _escapeLike(String text) {
    return text
        .replaceAll('\\', '\\\\')
        .replaceAll('%', '\\%')
        .replaceAll('_', '\\_');
  }

  /// Thêm mới, trả về id vừa tạo
  Future<int> insert(Item item) async {
    final db = await database;
    return db.insert(_tableName, _valuesWithoutId(item));
  }

  /// Cập nhật theo id, trả về số dòng bị ảnh hưởng
  Future<int> update(Item item) async {
    final db = await database;
    return db.update(
      _tableName,
      _valuesWithoutId(item),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  /// Xóa theo id, trả về số dòng bị xóa
  Future<int> delete(int id) async {
    final db = await database;
    return db.delete(_tableName, where: 'id = ?', whereArgs: [id]);
  }
}

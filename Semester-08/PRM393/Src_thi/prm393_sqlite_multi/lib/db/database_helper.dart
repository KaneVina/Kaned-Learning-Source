import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import '../config.dart';
import '../data/sample_data.dart';
import '../model/field_def.dart';
import '../model/item.dart';
import '../model/table_def.dart';
import '../providers/relations.dart';
import '../utils/tables.dart';

/// Làm việc trực tiếp với SQLite (singleton): DatabaseHelper.instance
///
/// MỖI BẢNG trong kTables (config.dart) = 1 bảng SQLite, tạo TỰ ĐỘNG:
/// mỗi field = 1 cột, kiểu cột theo FieldType (text -> TEXT, integer -> INTEGER,
/// decimal -> REAL, reference -> INTEGER lưu id dòng cha...).
/// KHÔNG cần sửa file này khi đổi đề.
///
/// Tên file database có chứa schemaSignature() (xem model/item.dart): đổi đề
/// hoặc tăng kDataVersion thì app tự tạo database MỚI và nạp lại dữ liệu mẫu,
/// không bị lỗi "no such table" / "no such column", không cần Clear data.
class DatabaseHelper implements RowStore {
  static final String _databaseName = 'app_${schemaSignature()}.db';
  static const int _databaseVersion = 1;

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

  /// Câu CREATE TABLE sinh từ fields của 1 bảng. Ví dụ bảng products:
  ///   CREATE TABLE "products" ("id" INTEGER PRIMARY KEY AUTOINCREMENT,
  ///     "name" TEXT NOT NULL, "price" REAL NOT NULL, "categoryId" INTEGER)
  /// Cột khóa ngoại để trống được (không NOT NULL); việc bắt buộc chọn nằm ở form.
  String _createTableSql(TableDef table) {
    final columns = <String>['"id" INTEGER PRIMARY KEY AUTOINCREMENT'];
    for (final field in table.fields) {
      final notNull = field.required && field.type != FieldType.reference
          ? ' NOT NULL'
          : '';
      columns.add('"${field.key}" ${field.sqlType}$notNull');
    }
    return 'CREATE TABLE "${table.name}" (${columns.join(', ')})';
  }

  Future<void> _onCreate(Database db, int version) async {
    for (final table in kTables) {
      await db.execute(_createTableSql(table));
    }

    // ===== KHỞI TẠO DỮ LIỆU MẪU (file dataSample.txt của đề) =====
    // Dữ liệu dán ở data/sample_data.dart (KHÔNG dán ở đây). Mỗi bảng được
    // nạp các dòng của nó ngay khi các bảng vừa được tạo. Giữ nguyên id trong
    // dữ liệu; id = null thì SQLite tự tăng. Trùng id thì bỏ qua dòng đó.
    // (dùng db.insert + Map nên chữ có dấu ' như Campbell's không bị lỗi)
    if (kSeedSampleData) {
      final batch = db.batch();
      for (final table in kTables) {
        for (final raw in sampleRowsFor(table)) {
          batch.insert(
            table.name,
            Item.fromMap(table, raw).toMap(),
            conflictAlgorithm: ConflictAlgorithm.ignore,
          );
        }
      }
      await batch.commit(noResult: true);
    }
  }

  // Tăng _databaseVersion => xóa các bảng cũ, tạo lại (dữ liệu cũ mất)
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    for (final table in kTables) {
      await db.execute('DROP TABLE IF EXISTS "${table.name}"');
    }
    await _onCreate(db, newVersion);
  }

  /// Map để ghi xuống DB: bỏ id (SQLite tự tăng id)
  Map<String, Object?> _valuesWithoutId(Item item) {
    final values = item.toMap();
    values.remove('id');
    return values;
  }

  // ----------------------------- CRUD -----------------------------

  /// Lấy tất cả của 1 bảng (theo thứ tự thêm vào: id nhỏ lên trước)
  Future<List<Item>> getAll(TableDef table) async {
    final db = await database;
    final maps = await db.query(table.name, orderBy: 'id ASC');
    return [for (final map in maps) Item.fromMap(table, map)];
  }

  /// TÌM KIẾM (backend): lấy các dòng mà BẤT KỲ field `searchable: true` nào
  /// chứa từ khóa. Dùng SQL LIKE (không phân biệt hoa/thường với chữ không dấu a-z).
  /// Field khóa ngoại searchable: tìm theo TÊN dòng cha (truy vấn con SELECT).
  /// Không field nào searchable thì trả về tất cả.
  Future<List<Item>> search(TableDef table, String keyword) async {
    final searchable = table.searchableFields;
    if (searchable.isEmpty) return getAll(table);
    final db = await database;
    final pattern = '%${_escapeLike(keyword.trim())}%';
    const like = r" LIKE ? ESCAPE '\'";
    final clauses = <String>[];
    for (final field in searchable) {
      final refName = field.refTable;
      if (field.type == FieldType.reference && refName != null) {
        final parent = tableByName(refName);
        clauses.add(
          '"${field.key}" IN (SELECT "id" FROM "${parent.name}" '
          'WHERE "${parent.titleKey}"$like)',
        );
      } else {
        clauses.add('"${field.key}"$like');
      }
    }
    final maps = await db.query(
      table.name,
      where: clauses.join(' OR '),
      whereArgs: [for (final _ in clauses) pattern],
      orderBy: 'id ASC',
    );
    return [for (final map in maps) Item.fromMap(table, map)];
  }

  /// Các ký tự đặc biệt của LIKE (% _ \) được coi là chữ thường
  String _escapeLike(String text) {
    return text
        .replaceAll('\\', '\\\\')
        .replaceAll('%', '\\%')
        .replaceAll('_', '\\_');
  }

  /// Các dòng con: dòng của [table] có cột [field] == [id]
  @override
  Future<List<Item>> findByRef(TableDef table, FieldDef field, int id) async {
    final db = await database;
    final maps = await db.query(
      table.name,
      where: '"${field.key}" = ?',
      whereArgs: [id],
      orderBy: 'id ASC',
    );
    return [for (final map in maps) Item.fromMap(table, map)];
  }

  /// Thêm mới, trả về id vừa tạo
  Future<int> insert(TableDef table, Item item) async {
    final db = await database;
    return db.insert(table.name, _valuesWithoutId(item));
  }

  /// Cập nhật theo id, trả về số dòng bị ảnh hưởng
  Future<int> update(TableDef table, Item item) async {
    final db = await database;
    return db.update(
      table.name,
      _valuesWithoutId(item),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  /// Xóa nhiều dòng (có thể nhiều bảng) trong 1 giao dịch: hoặc xóa hết hoặc không xóa gì
  Future<void> deleteMany(List<RowRef> rows) async {
    final db = await database;
    await db.transaction((txn) async {
      for (final row in rows) {
        await txn.delete(row.table.name, where: 'id = ?', whereArgs: [row.id]);
      }
    });
  }
}

import 'package:flutter/material.dart';

import 'field_def.dart';

/// Khi xóa 1 dòng CHA mà vẫn còn dòng CON trỏ tới nó:
///  restrict  chặn, hiện thông báo (kDeleteBlockedMessage), không xóa gì
///  cascade   xóa luôn các dòng con (và con của con...)
enum DeleteRule { restrict, cascade }

/// Khai báo 1 BẢNG của đề (1 tab trong app). Danh sách bảng nằm ở `kTables`
/// trong config.dart. KHÔNG cần sửa file này.
///
/// Chỉ 4 thứ bắt buộc: name, itemName, fields, titleKey. Mọi chữ hiển thị
/// ("Add Product", "No products found"...) tự sinh từ itemName; đề ghi khác
/// thì truyền thêm tham số cùng tên vào TableDef.
class TableDef {
  const TableDef({
    required this.name,
    required this.itemName,
    required this.fields,
    required this.titleKey,
    this.icon = Icons.list_alt_outlined,
    this.cardLines = const <String>[],
    this.cardLineMaxLines = 2,
    this.detailLines = const <String>[],
    this.showBanner = true,
    this.dataKey,
    String? itemNamePlural,
    String? tabLabel,
    String? homeTitle,
    String? addTitle,
    String? editTitle,
    String? detailTitle,
    String? formHeading,
    String? editFormHeading,
    String? saveButtonLabel,
    String? updateButtonLabel,
    String? addButtonLabel,
    String? emptyText,
    String? searchHint,
    String? noResultText,
    String? deleteTitle,
    String? deleteMessage,
    String? addedMessage,
    String? updatedMessage,
    String? deletedMessage,
    this.homeSubtitle,
    this.addSubtitle,
    this.editSubtitle,
    this.detailSubtitle,
  }) : _itemNamePlural = itemNamePlural,
       _tabLabel = tabLabel,
       _homeTitle = homeTitle,
       _addTitle = addTitle,
       _editTitle = editTitle,
       _detailTitle = detailTitle,
       _formHeading = formHeading,
       _editFormHeading = editFormHeading,
       _saveButtonLabel = saveButtonLabel,
       _updateButtonLabel = updateButtonLabel,
       _addButtonLabel = addButtonLabel,
       _emptyText = emptyText,
       _searchHint = searchHint,
       _noResultText = noResultText,
       _deleteTitle = deleteTitle,
       _deleteMessage = deleteMessage,
       _addedMessage = addedMessage,
       _updatedMessage = updatedMessage,
       _deletedMessage = deletedMessage;

  /// Tên bảng SQLite (SharedPreferences: làm tiền tố key lưu). Không trùng bảng khác.
  final String name;

  /// Tên 1 dòng dữ liệu (số ít), ví dụ 'Product'
  final String itemName;

  /// Danh sách field THEO ĐÚNG THỨ TỰ hiện trong form. Cột `id` tự có, KHÔNG khai báo.
  final List<FieldDef> fields;

  /// key của field làm TIÊU ĐỀ của dòng (card, Detail, và là "tên" khi bảng khác trỏ tới)
  final String titleKey;

  /// Icon của tab và icon đầu mỗi card
  final IconData icon;

  /// Các dòng chữ dưới tiêu đề trên card. Mỗi phần tử = 1 dòng, {key} = giá trị field.
  /// Field khóa ngoại: {categoryId} = TÊN dòng cha; {categoryId.description} = field
  /// khác của dòng cha.
  final List<String> cardLines;

  /// Mỗi dòng trên card tối đa mấy dòng chữ khi quá dài
  final int cardLineMaxLines;

  /// Các dòng trên màn Detail (viết giống cardLines). Rỗng = tự hiện mọi field.
  final List<String> detailLines;

  /// false = tab này không hiện banner
  final bool showBanner;

  /// Tên key của bảng này trong dữ liệu mẫu (data/sample_data.dart).
  /// null = dùng chính `name` (không phân biệt hoa / thường).
  final String? dataKey;

  /// Dòng chữ nhỏ dưới tiêu đề AppBar của từng màn (null = không có)
  final String? homeSubtitle;
  final String? addSubtitle;
  final String? editSubtitle;
  final String? detailSubtitle;

  final String? _itemNamePlural;
  final String? _tabLabel;
  final String? _homeTitle;
  final String? _addTitle;
  final String? _editTitle;
  final String? _detailTitle;
  final String? _formHeading;
  final String? _editFormHeading;
  final String? _saveButtonLabel;
  final String? _updateButtonLabel;
  final String? _addButtonLabel;
  final String? _emptyText;
  final String? _searchHint;
  final String? _noResultText;
  final String? _deleteTitle;
  final String? _deleteMessage;
  final String? _addedMessage;
  final String? _updatedMessage;
  final String? _deletedMessage;

  // ---------------- chữ hiển thị: tự sinh từ itemName ----------------

  /// Số nhiều mặc định: Product -> products, Category -> categories, Box -> boxes.
  /// Sai ý thì truyền itemNamePlural: '...' vào TableDef.
  String get itemNamePlural => _itemNamePlural ?? _pluralize(itemName);
  String get tabLabel {
    final plural = itemNamePlural;
    return _tabLabel ??
        (plural.isEmpty
            ? itemName
            : '${plural[0].toUpperCase()}${plural.substring(1)}');
  }

  String get homeTitle => _homeTitle ?? 'Home - $itemName List';
  String get addTitle => _addTitle ?? 'Add $itemName';
  String get editTitle => _editTitle ?? 'Edit $itemName';
  String get detailTitle => _detailTitle ?? '$itemName Detail';
  String get formHeading => _formHeading ?? 'New $itemName';
  String get editFormHeading => _editFormHeading ?? 'Edit $itemName';
  String get saveButtonLabel => _saveButtonLabel ?? 'Save $itemName';
  String get updateButtonLabel => _updateButtonLabel ?? 'Update $itemName';
  String get addButtonLabel => _addButtonLabel ?? 'Add $itemName';
  String get emptyText => _emptyText ?? 'No $itemNamePlural found';
  String get searchHint => _searchHint ?? 'Search $itemNamePlural...';
  String get noResultText =>
      _noResultText ?? 'No $itemNamePlural match your search';
  String get deleteTitle => _deleteTitle ?? 'Delete $itemName';
  String get deleteMessage =>
      _deleteMessage ?? 'Are you sure you want to delete this $itemName?';
  String get addedMessage => _addedMessage ?? '$itemName added successfully';
  String get updatedMessage =>
      _updatedMessage ?? '$itemName updated successfully';
  String get deletedMessage =>
      _deletedMessage ?? '$itemName deleted successfully';

  static String _pluralize(String word) {
    final lower = word.toLowerCase();
    if (lower.isEmpty) return lower;
    if (RegExp(r'[^aeiou]y$').hasMatch(lower)) {
      return '${lower.substring(0, lower.length - 1)}ies';
    }
    if (RegExp(r'(s|x|z|ch|sh)$').hasMatch(lower)) return '${lower}es';
    return '${lower}s';
  }

  // ------------------------------ tiện ích ------------------------------

  /// Tên key trong dữ liệu mẫu
  String get sampleKey => dataKey ?? name;

  /// Tìm field theo key (null nếu không có)
  FieldDef? field(String key) {
    for (final candidate in fields) {
      if (candidate.key == key) return candidate;
    }
    return null;
  }

  /// Field làm tiêu đề (null nếu titleKey sai: configProblems sẽ báo)
  FieldDef? get titleField => field(titleKey);

  /// Các field `searchable: true`
  List<FieldDef> get searchableFields => [
    for (final candidate in fields)
      if (candidate.searchable) candidate,
  ];

  /// Các field khóa ngoại (trỏ sang bảng cha)
  List<FieldDef> get refFields => [
    for (final candidate in fields)
      if (candidate.type == FieldType.reference && candidate.refTable != null)
        candidate,
  ];
}

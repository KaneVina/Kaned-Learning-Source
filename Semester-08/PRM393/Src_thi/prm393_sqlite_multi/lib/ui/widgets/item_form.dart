import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config.dart';
import '../../model/field_def.dart';
import '../../model/item.dart';
import '../../model/table_def.dart';
import '../../providers/item_notifier.dart';
import '../../utils/date_utils.dart';
import '../../utils/tables.dart';
import '../../utils/templates.dart';
import '../../utils/validators.dart';
import '../ref_titles.dart';

/// Form nhập liệu DÙNG CHUNG cho Add (initial = null) và Edit (initial = dòng cũ).
/// Các ô nhập TỰ SINH từ fields của bảng (TableDef trong config.dart), theo đúng thứ tự khai báo:
///   text / multiline / integer / decimal  -> ô nhập chữ hoặc số
///   date                                  -> ô bấm mở lịch chọn ngày
///   dropdown                              -> danh sách chọn
///   boolean                               -> công tắc bật / tắt
///   reference                             -> danh sách chọn 1 dòng của bảng cha
/// KHÔNG cần sửa file này khi đổi đề.
class ItemForm extends ConsumerStatefulWidget {
  const ItemForm({
    super.key,
    required this.table,
    required this.heading,
    required this.submitLabel,
    required this.onSubmit,
    this.initial,
  });

  /// Bảng đang thêm / sửa
  final TableDef table;

  /// Tiêu đề trong thẻ ("New Product")
  final String heading;

  /// Chữ trên nút lưu ("Save Product")
  final String submitLabel;

  /// Dữ liệu cũ khi Edit; null khi Add
  final Item? initial;

  /// Gọi khi bấm nút lưu và dữ liệu hợp lệ
  final Future<void> Function(Item item) onSubmit;

  @override
  ConsumerState<ItemForm> createState() => _ItemFormState();
}

class _ItemFormState extends ConsumerState<ItemForm> {
  final _formKey = GlobalKey<FormState>();

  /// Ô nhập chữ / số / ngày: mỗi field 1 controller
  final Map<String, TextEditingController> _controllers = {};

  /// Dropdown (chữ đang chọn), boolean (true / false), khóa ngoại (id dòng cha đang chọn)
  final Map<String, Object?> _choices = {};

  bool _saving = false;

  bool get _isEdit => widget.initial != null;

  bool _isDropdown(FieldDef field) =>
      field.type == FieldType.dropdown && field.options.isNotEmpty;

  bool _isLocked(FieldDef field) => _isEdit && field.lockOnEdit;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    for (final field in widget.table.fields) {
      final Object? start = initial != null
          ? initial[field.key]
          : field.defaultValue;
      if (field.type == FieldType.boolean) {
        _choices[field.key] = start == true;
      } else if (field.type == FieldType.reference) {
        _choices[field.key] = start is num ? start.toInt() : null;
      } else if (_isDropdown(field)) {
        _choices[field.key] = start is String && start.isNotEmpty
            ? start
            : field.options.first;
      } else {
        _controllers[field.key] = TextEditingController(
          text: field.plainText(start),
        );
      }
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  InputDecoration _decoration(
    String label,
    IconData icon, {
    bool multiline = false,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      alignLabelWithHint: multiline,
      filled: multiline,
      fillColor: multiline ? Colors.grey.shade200 : null,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: multiline ? BorderSide.none : const BorderSide(),
      ),
    );
  }

  bool _allowsNegative(FieldDef field) {
    final min = field.min;
    return min != null && min < 0;
  }

  /// Gom dữ liệu từ các ô nhập thành 1 Item
  Item _buildItem() {
    final initial = widget.initial;
    final values = <String, Object?>{};
    for (final field in widget.table.fields) {
      if (initial != null && _isLocked(field)) {
        values[field.key] = initial[field.key];
        continue;
      }
      final controller = _controllers[field.key];
      if (controller == null) {
        values[field.key] = field.normalize(_choices[field.key]);
      } else {
        final text = controller.text.trim();
        values[field.key] = text.isEmpty && !field.required
            ? null
            : field.normalize(text);
      }
    }
    return Item(
      table: widget.table,
      id: initial?.id,
      values: values,
    ); // Add: id null | Edit: giữ id cũ
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await widget.onSubmit(_buildItem());
    } finally {
      // Sau khi lưu xong màn hình thường đã đóng (mounted = false)
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  Future<void> _pickDate(FieldDef field) async {
    final controller = _controllers[field.key]!;
    final now = today();
    final first = field.futureOnly ? now : DateTime(1900);
    final last = field.pastOnly ? now : DateTime(2100);
    var initial = parseDate(controller.text) ?? now;
    if (initial.isBefore(first)) initial = first;
    if (initial.isAfter(last)) initial = last;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: last,
    );
    if (picked != null && mounted) {
      controller.text = formatDate(picked);
    }
  }

  // ------------------------- từng loại ô nhập -------------------------

  Widget _buildField(FieldDef field) {
    if (field.type == FieldType.boolean) return _booleanField(field);
    if (field.type == FieldType.reference) return _referenceField(field);
    if (_isDropdown(field)) return _dropdownField(field);
    if (field.type == FieldType.date) return _dateField(field);
    return _textField(field);
  }

  Widget _textField(FieldDef field) {
    final multiline = field.type == FieldType.multiline;
    final negative = _allowsNegative(field);
    TextInputType keyboard = TextInputType.text;
    List<TextInputFormatter> formatters = const <TextInputFormatter>[];
    if (multiline) {
      keyboard = TextInputType.multiline;
    } else if (field.type == FieldType.integer) {
      keyboard = TextInputType.numberWithOptions(signed: negative);
      formatters = [
        FilteringTextInputFormatter.allow(
          RegExp(negative ? r'[0-9-]' : r'[0-9]'),
        ),
      ];
    } else if (field.type == FieldType.decimal) {
      keyboard = TextInputType.numberWithOptions(
        decimal: true,
        signed: negative,
      );
      formatters = [
        FilteringTextInputFormatter.allow(
          RegExp(negative ? r'[0-9.,-]' : r'[0-9.,]'),
        ),
      ];
    }
    return TextFormField(
      controller: _controllers[field.key],
      enabled: !_isLocked(field),
      textInputAction: multiline
          ? TextInputAction.newline
          : TextInputAction.next,
      keyboardType: keyboard,
      inputFormatters: formatters,
      minLines: multiline ? 4 : 1,
      maxLines: multiline ? 6 : 1,
      decoration: _decoration(field.label, field.icon, multiline: multiline),
      validator: (value) => validateField(field, value),
    );
  }

  Widget _dateField(FieldDef field) {
    final locked = _isLocked(field);
    return TextFormField(
      controller: _controllers[field.key],
      readOnly: true,
      enabled: !locked,
      onTap: locked ? null : () => _pickDate(field),
      decoration: _decoration(field.label, field.icon).copyWith(
        suffixIcon: const Icon(Icons.calendar_month),
        hintText: kDateFormat,
      ),
      validator: (value) => validateField(field, value),
    );
  }

  Widget _dropdownField(FieldDef field) {
    final locked = _isLocked(field);
    final current = _choices[field.key] as String;
    // Giá trị cũ không nằm trong options thì vẫn thêm vào để dropdown không lỗi
    final options = [...field.options];
    if (!options.contains(current)) {
      options.add(current);
    }
    return InputDecorator(
      decoration: _decoration(field.label, field.icon),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: current,
          isExpanded: true,
          isDense: true,
          items: [
            for (final option in options)
              DropdownMenuItem<String>(value: option, child: Text(option)),
          ],
          onChanged: locked
              ? null
              : (value) {
                  if (value != null) {
                    setState(() => _choices[field.key] = value);
                  }
                },
        ),
      ),
    );
  }

  /// Khóa ngoại: dropdown các dòng của bảng cha (hiện TÊN, lưu ID).
  /// Bảng cha chưa có dòng nào thì báo cần thêm dòng cha trước.
  Widget _referenceField(FieldDef field) {
    final locked = _isLocked(field);
    final parentTable = tableByName(field.refTable!);
    final parents =
        ref.watch(itemProvider(parentTable.name)).value ?? const <Item>[];
    final current = _choices[field.key] as int?;
    final resolveParent = watchRefResolver(ref, parentTable);
    final parentTitle = parentTable.titleField;

    final items = <DropdownMenuItem<int?>>[
      // Field không bắt buộc: cho phép chọn "không chọn"
      if (!field.required)
        const DropdownMenuItem<int?>(value: null, child: Text('-')),
      for (final parent in parents)
        if (parent.id != null)
          DropdownMenuItem<int?>(
            value: parent.id,
            child: Text(
              parentTitle == null
                  ? ''
                  : itemFieldText(parent, parentTitle, resolveParent),
              overflow: TextOverflow.ellipsis,
            ),
          ),
    ];
    // Giá trị cũ trỏ tới dòng cha không còn: vẫn hiện để dropdown không lỗi
    if (current != null && !parents.any((parent) => parent.id == current)) {
      items.add(
        DropdownMenuItem<int?>(
          value: current,
          child: Text('#$current (not found)'),
        ),
      );
    }
    final hint = parents.isEmpty
        ? 'No ${parentTable.itemNamePlural} yet - add one first'
        : 'Select ${parentTable.itemName.toLowerCase()}';

    return FormField<int>(
      initialValue: current,
      enabled: !locked,
      validator: (value) => validateField(field, value?.toString()),
      builder: (state) {
        return InputDecorator(
          decoration: _decoration(
            field.label,
            field.icon,
          ).copyWith(errorText: state.errorText),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<int?>(
              value: current,
              isExpanded: true,
              isDense: true,
              hint: Text(hint),
              items: items,
              onChanged: locked
                  ? null
                  : (value) {
                      setState(() => _choices[field.key] = value);
                      state.didChange(value);
                    },
            ),
          ),
        );
      },
    );
  }

  Widget _booleanField(FieldDef field) {
    final locked = _isLocked(field);
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      secondary: Icon(field.icon),
      title: Text(field.label),
      value: _choices[field.key] == true,
      onChanged: locked
          ? null
          : (value) => setState(() => _choices[field.key] = value),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.heading,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),

              // Các ô nhập sinh tự động từ fields của bảng (config.dart)
              for (final field in widget.table.fields) ...[
                _buildField(field),
                const SizedBox(height: 12),
              ],
              const SizedBox(height: 8),

              // ----- Nút lưu -----
              FilledButton(
                onPressed: _saving ? null : _submit,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                child: _saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(widget.submitLabel),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

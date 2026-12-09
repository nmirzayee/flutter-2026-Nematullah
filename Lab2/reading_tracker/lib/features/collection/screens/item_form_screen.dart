import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/submit_button.dart';
import '../../catalogue/models/catalogue_book_model.dart';
import '../models/reading_item_model.dart';
import '../models/reading_status.dart';
import '../state/collection_notifier.dart';
import '../state/item_form_validators.dart';
import '../widgets/discard_changes_dialog.dart';

/// One screen for create (from a catalogue book) and edit (an existing item).
/// Pops with the saved item, or with null when the user backs out (R24, R25).
class ItemFormScreen extends StatefulWidget {
  const ItemFormScreen({super.key, this.catalogueBook, this.initialItem})
    : assert(catalogueBook != null || initialItem != null);

  final CatalogueBookModel? catalogueBook;
  final ReadingItemModel? initialItem;

  @override
  State<ItemFormScreen> createState() => _ItemFormScreenState();
}

class _ItemFormScreenState extends State<ItemFormScreen> {
  final _formKey = GlobalKey<FormState>();

  // Every controller lives in State and is disposed in dispose().
  late final TextEditingController _titleController;
  late final TextEditingController _authorController;
  late final TextEditingController _totalPagesController;
  late final TextEditingController _pagesReadController;
  late final TextEditingController _ratingController;
  late final TextEditingController _reviewController;
  late final TextEditingController _dateController;

  late ReadingStatus _status;
  late DateTime _dateAdded;
  bool _isDirty = false;
  bool _isSaving = false;

  bool get _isEditing => widget.initialItem != null;

  @override
  void initState() {
    super.initState();

    final item = widget.initialItem;
    final book = widget.catalogueBook;

    _titleController = TextEditingController(
      text: item?.title ?? book?.title ?? '',
    );
    _authorController = TextEditingController(
      text: item?.author ?? book?.authorDisplay ?? '',
    );
    _totalPagesController = TextEditingController(
      text: item == null ? '' : '${item.totalPages}',
    );
    _pagesReadController = TextEditingController(
      text: '${item?.pagesRead ?? 0}',
    );
    _ratingController = TextEditingController(
      text: item?.rating == null ? '' : '${item?.rating}',
    );
    _reviewController = TextEditingController(text: item?.review ?? '');

    _status = item?.status ?? ReadingStatus.wantToRead;
    _dateAdded = item?.dateAdded.toLocal() ?? DateTime.now();
    _dateController = TextEditingController(text: _formatDate(_dateAdded));

    for (final controller in [
      _totalPagesController,
      _pagesReadController,
      _ratingController,
      _reviewController,
    ]) {
      controller.addListener(_markDirty);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _totalPagesController.dispose();
    _pagesReadController.dispose();
    _ratingController.dispose();
    _reviewController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  static String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day.$month.${date.year}';
  }

  void _markDirty() {
    if (!_isDirty) setState(() => _isDirty = true);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateAdded.isAfter(now) ? now : _dateAdded,
      firstDate: DateTime(2000),
      lastDate: now,
    );

    if (picked == null || !mounted) return;

    setState(() {
      _dateAdded = picked;
      _dateController.text = _formatDate(picked);
      _isDirty = true;
    });
  }

  ReadingItemModel _buildItem() {
    final existing = widget.initialItem;
    final rating = _ratingController.text.trim();
    final review = _reviewController.text.trim();

    return ReadingItemModel(
      id: existing?.id ?? '',
      openLibraryId: existing?.openLibraryId ?? widget.catalogueBook?.id ?? '',
      title: _titleController.text.trim(),
      author: _authorController.text.trim(),
      status: _status,
      pagesRead: int.parse(_pagesReadController.text.trim()),
      totalPages: int.parse(_totalPagesController.text.trim()),
      dateAdded: _dateAdded,
      coverId: existing?.coverId ?? widget.catalogueBook?.coverId,
      rating: rating.isEmpty ? null : int.parse(rating),
      review: review.isEmpty ? null : review,
      createdAt: existing?.createdAt,
    );
  }

  Future<void> _save() async {
    final form = _formKey.currentState;
    if (_isSaving || form == null || !form.validate()) return;

    setState(() => _isSaving = true);

    final collection = context.read<CollectionNotifier>();
    final item = _buildItem();
    final saved = _isEditing
        ? await collection.updateBook(item)
        : await collection.addBook(item);

    if (!mounted) return;

    setState(() => _isSaving = false);

    if (saved != null) {
      // Navigator.pop is not blocked by PopScope, so Save never asks.
      Navigator.of(context).pop(saved);
      return;
    }

    final error = collection.actionError;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          error == null ? 'This book is already on your shelf.' : error.message,
        ),
      ),
    );
  }

  Future<void> _onPopInvoked(bool didPop, Object? result) async {
    if (didPop) return;

    final leave = await showDialog<bool>(
      context: context,
      builder: (_) => const DiscardChangesDialog(),
    );

    if (leave == true && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<Object?>(
      // A clean form pops at once; a dirty one asks first.
      canPop: !_isDirty,
      onPopInvokedWithResult: _onPopInvoked,
      child: Scaffold(
        appBar: AppBar(title: Text(_isEditing ? 'Edit book' : 'Add to shelf')),
        body: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: ListView(
            padding: const EdgeInsets.all(20),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            children: [
              _readOnlyField(_titleController, 'Title'),
              const SizedBox(height: 16),
              _readOnlyField(_authorController, 'Author'),
              const SizedBox(height: 16),
              _statusField(),
              const SizedBox(height: 16),
              _totalPagesField(),
              const SizedBox(height: 16),
              _pagesReadField(),
              const SizedBox(height: 16),
              _ratingField(),
              const SizedBox(height: 16),
              _reviewField(),
              const SizedBox(height: 16),
              _dateField(),
              const SizedBox(height: 28),
              SubmitButton(
                label: _isEditing ? 'Save changes' : 'Add to shelf',
                inFlight: _isSaving,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _unfocus(PointerDownEvent _) => FocusScope.of(context).unfocus();

  Widget _readOnlyField(TextEditingController controller, String label) {
    return TextFormField(
      controller: controller,
      readOnly: true,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      validator: ItemFormValidators.notEmpty,
    );
  }

  Widget _statusField() {
    return DropdownButtonFormField<ReadingStatus>(
      initialValue: _status,
      decoration: const InputDecoration(
        labelText: 'Status',
        border: OutlineInputBorder(),
      ),
      items: [
        for (final status in ReadingStatus.values)
          DropdownMenuItem(value: status, child: Text(status.label)),
      ],
      onChanged: (value) {
        if (value == null) return;

        setState(() {
          _status = value;
          _isDirty = true;
        });
      },
    );
  }

  Widget _totalPagesField() {
    return TextFormField(
      controller: _totalPagesController,
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.next,
      onTapOutside: _unfocus,
      decoration: const InputDecoration(
        labelText: 'Total pages',
        border: OutlineInputBorder(),
      ),
      validator: ItemFormValidators.totalPages,
    );
  }

  Widget _pagesReadField() {
    return TextFormField(
      controller: _pagesReadController,
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.next,
      onTapOutside: _unfocus,
      decoration: const InputDecoration(
        labelText: 'Pages read',
        border: OutlineInputBorder(),
      ),
      // Depends on another field: cannot be more than the total.
      validator: (value) =>
          ItemFormValidators.pagesRead(value, _totalPagesController.text),
    );
  }

  Widget _ratingField() {
    return TextFormField(
      controller: _ratingController,
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.next,
      onTapOutside: _unfocus,
      decoration: const InputDecoration(
        labelText: 'Rating 1-5 (optional)',
        border: OutlineInputBorder(),
      ),
      validator: ItemFormValidators.rating,
    );
  }

  Widget _reviewField() {
    return TextFormField(
      controller: _reviewController,
      maxLines: 3,
      maxLength: 500,
      textInputAction: TextInputAction.done,
      onTapOutside: _unfocus,
      decoration: const InputDecoration(
        labelText: 'Review (optional)',
        alignLabelWithHint: true,
        border: OutlineInputBorder(),
      ),
    );
  }

  Widget _dateField() {
    return TextFormField(
      controller: _dateController,
      readOnly: true,
      onTap: _pickDate,
      decoration: const InputDecoration(
        labelText: 'Date added',
        border: OutlineInputBorder(),
        suffixIcon: Icon(Icons.calendar_today),
      ),
    );
  }
}

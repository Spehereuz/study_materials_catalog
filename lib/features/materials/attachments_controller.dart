import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/constants/app_strings.dart';
import '../../core/utils/app_log.dart';
import '../../core/utils/file_types.dart';
import '../../data/models/study_material.dart';
import '../../data/repositories/file_storage_repository.dart';
import '../../data/services/error_reporter.dart';
import '../../data/services/file_picker_service.dart';

/// Файл, який зараз завантажується у сховище.
@immutable
class PendingUpload {
  const PendingUpload({required this.name, required this.sizeBytes});

  final String name;
  final int sizeBytes;
}

/// Стан файлів у формі матеріалу (FR-19): вибір файлів, перевірка типу,
/// розміру й кількості, завантаження у хмарне сховище та видалення.
/// Створюється формою і надається її віджетам через Provider.
///
/// Файли завантажуються одразу після вибору, а в документ матеріалу
/// потрапляють лише після збереження форми. Тому контролер пам'ятає
/// файли, завантажені в цій формі: якщо форму закрили без збереження,
/// [discard] видаляє їх зі сховища, а [commit] після збереження видаляє
/// файли, які прибрали з матеріалу.
class AttachmentsController extends ChangeNotifier {
  AttachmentsController({
    required this._storage,
    required this._picker,
    required this.userId,
    required this.materialId,
    List<Attachment> initial = const [],
    this._errors,
    DateTime Function()? clock,
  }) : _initial = initial,
       _files = [...initial],
       _clock = clock ?? DateTime.now;

  final FileStorageRepository _storage;
  final FilePickerService _picker;
  final ErrorReporter? _errors;
  final DateTime Function() _clock;
  final String userId;
  final String materialId;
  final List<Attachment> _initial;
  List<Attachment> _files;
  final _uploads = <PendingUpload>[];

  /// Шляхи файлів, завантажених у цій формі й ще не збережених.
  final _uploadedHere = <String>{};
  String? _message;
  bool _isClosed = false;
  bool _isDisposed = false;
  int _nextId = 0;

  /// Файли, які буде збережено в матеріалі.
  List<Attachment> get files => List.unmodifiable(_files);

  /// Файли, які ще завантажуються.
  List<PendingUpload> get uploads => List.unmodifiable(_uploads);

  bool get isUploading => _uploads.isNotEmpty;

  bool get canAddMore =>
      _files.length + _uploads.length < StudyMaterial.maxFiles;

  /// Повідомлення про відхилені файли або помилку завантаження.
  String? get message => _message;

  /// Відкриває вікно вибору файлів і завантажує обрані файли, які
  /// пройшли перевірку. Повертає `true`, якщо користувач щось обрав.
  Future<bool> pickAndUpload() async {
    final picked = await _picker.pickFiles(FileTypes.materialTypes.keys);
    if (picked.isEmpty) return false;

    final problems = <String>[];
    final accepted = <PickedFile>[];
    for (final file in picked) {
      final extension = FileTypes.extensionOf(file.name);
      if (!FileTypes.materialTypes.containsKey(extension)) {
        problems.add(AppStrings.fileTypeNotSupported(file.name));
      } else if (file.sizeBytes > FileTypes.maxMaterialFileBytes) {
        problems.add(
          AppStrings.fileTooLarge(file.name, FileTypes.maxMaterialFileMb),
        );
      } else if (_files.length + _uploads.length + accepted.length >=
          StudyMaterial.maxFiles) {
        problems.add(AppStrings.tooManyFiles(StudyMaterial.maxFiles));
        break;
      } else {
        accepted.add(file);
      }
    }
    _message = problems.isEmpty ? null : problems.join('\n');
    _notify();
    await Future.wait(accepted.map(_upload));
    return true;
  }

  Future<void> _upload(PickedFile file) async {
    final pending = PendingUpload(name: file.name, sizeBytes: file.sizeBytes);
    _uploads.add(pending);
    _notify();

    final id = 'f-${_clock().microsecondsSinceEpoch}-${_nextId++}';
    final extension = FileTypes.extensionOf(file.name);
    final path = StoragePaths.materialFile(userId, materialId, id, extension);
    final mimeType = FileTypes.materialTypes[extension]!;
    AppLog.d('storage', 'upload ${file.name} → $path');
    try {
      final bytes = await file.readBytes();
      final url = await _storage.upload(path, bytes, contentType: mimeType);
      if (_isClosed) {
        // Форму закрили, поки файл завантажувався.
        await _deleteQuietly([path]);
        return;
      }
      _uploadedHere.add(path);
      _files = [
        ..._files,
        Attachment(
          id: id,
          name: file.name,
          mimeType: mimeType,
          sizeBytes: file.sizeBytes,
          storagePath: path,
          url: url,
          uploadedAt: _clock(),
        ),
      ];
    } catch (error, stack) {
      AppLog.d('storage', 'upload ${file.name} failed: $error');
      _message = AppStrings.uploadFailed(file.name);
      unawaited(_errors?.recordError(error, stack, reason: 'Storage: upload'));
    } finally {
      _uploads.remove(pending);
      _notify();
    }
  }

  /// Прибирає файл із матеріалу. Щойно завантажений файл одразу
  /// видаляється зі сховища, а збережений раніше — після [commit].
  void remove(Attachment file) {
    _files = [
      for (final f in _files)
        if (!identical(f, file)) f,
    ];
    if (_uploadedHere.remove(file.storagePath)) {
      unawaited(_deleteQuietly([file.storagePath]));
    }
    _notify();
  }

  void clearMessage() {
    if (_message == null) return;
    _message = null;
    _notify();
  }

  /// Матеріал збережено: видаляє зі сховища файли, яких у ньому більше
  /// немає. Якщо тип матеріалу змінили і файлів у ньому не буде,
  /// [keepFiles] = `false` видаляє всі.
  Future<void> commit({required bool keepFiles}) {
    final kept = {
      if (keepFiles)
        for (final f in _files) f.storagePath,
    };
    final removed = {
      for (final f in [..._initial, ..._files])
        if (f.storagePath.isNotEmpty && !kept.contains(f.storagePath))
          f.storagePath,
    };
    _uploadedHere.clear();
    _isClosed = true;
    return _deleteQuietly(removed.toList());
  }

  /// Форму закрили без збереження: видаляє файли, завантажені в ній.
  Future<void> discard() {
    final paths = _uploadedHere.toList();
    _uploadedHere.clear();
    _isClosed = true;
    return _deleteQuietly(paths);
  }

  /// Невидалений файл лише займає місце, тож помилка не показується.
  Future<void> _deleteQuietly(List<String> paths) async {
    if (paths.isEmpty) return;
    AppLog.d('storage', 'delete ${paths.join(', ')}');
    try {
      await _storage.delete(paths);
    } catch (error, stack) {
      await _errors?.recordError(error, stack, reason: 'Storage: delete');
    }
  }

  void _notify() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}

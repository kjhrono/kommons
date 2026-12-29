import 'dart:convert';
import 'dart:typed_data';

import 'package:cross_file/cross_file.dart';
import 'package:file_picker_platform_interface/file_picker_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kommons/kommons.dart';

/// The default [ShellBackupFiles] over file_picker's real API, with only the
/// platform faked: what the card tests skip by injecting their own files.
final class _Picked extends PlatformFile {
  _Picked(this._bytes);
  final Uint8List? _bytes;

  @override
  String get name => 'notes-backup.json';
  @override
  Uri get uri => Uri.parse('content://documents/42');
  @override
  XFile get xFile => XFile.fromData(_bytes!, name: name);
  @override
  int? lengthSync() => _bytes?.length;
  @override
  Future<int?> length() async => _bytes?.length;
  @override
  Future<Uint8List> readAsBytes() async =>
      _bytes ?? (throw StateError('unreadable'));
  @override
  Stream<Uint8List> readAsByteStream() => Stream.value(_bytes!);
}

class _FakePicker extends FilePickerPlatform {
  PlatformFile? toPick;
  Uri? saveAnswer;
  List<String>? pickExtensions;
  (String, Uint8List, String)? saved;

  @override
  Future<PlatformFile?> pickFile({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    int compressionQuality = 0,
    AndroidOptions androidOptions = const AndroidOptions(),
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async {
    pickExtensions = allowedExtensions;
    return toPick;
  }

  @override
  Future<Uri?> saveFile({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
    String? dialogTitle,
    String? initialDirectory,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileSaving,
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async {
    saved = (fileName, bytes, mimeType);
    return saveAnswer;
  }
}

void main() {
  late _FakePicker picker;
  const files = ShellBackupFiles();
  final bytes = Uint8List.fromList(utf8.encode('{"a":1}'));

  setUp(() => FilePickerPlatform.instance = picker = _FakePicker());

  test('pick reads the file, content:// uris included', () async {
    picker.toPick = _Picked(bytes);
    expect(await files.pick(), bytes);
    expect(picker.pickExtensions, ['json']);
  });

  test('pick: cancelled is null, an unreadable file throws', () async {
    expect(await files.pick(), isNull);
    picker.toPick = _Picked(null);
    await expectLater(files.pick(), throwsStateError);
  });

  test('save: a uri means saved, null means cancelled', () async {
    picker.saveAnswer = Uri.parse('content://documents/42');
    expect(await files.save('notes.json', bytes), isTrue);
    expect(picker.saved, ('notes.json', bytes, 'application/json'));
    picker.saveAnswer = null;
    expect(await files.save('notes.json', bytes), isFalse);
  });
}

import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../models/study_task.dart';

class SubmissionDraft {
  final String text;
  final Uint8List? bytes;
  final String? name;
  final bool removeExisting;

  const SubmissionDraft({
    required this.text,
    this.bytes,
    this.name,
    this.removeExisting = false,
  });
}

class TaskSubmissionDialog extends StatefulWidget {
  final StudyTask task;
  final Future<void> Function(SubmissionDraft draft) onSubmit;
  final Future<void> Function() onDownload;

  const TaskSubmissionDialog({
    super.key,
    required this.task,
    required this.onSubmit,
    required this.onDownload,
  });

  @override
  State<TaskSubmissionDialog> createState() => _TaskSubmissionDialogState();
}

class _TaskSubmissionDialogState extends State<TaskSubmissionDialog> {
  static const _limit = 5 * 1024 * 1024;

  late final TextEditingController _answer;
  PlatformFile? _file;
  bool _removeExisting = false;
  bool _picking = false;
  bool _sending = false;
  bool _downloading = false;
  String? _error;

  bool get _hasOldFile => widget.task.attachmentName?.isNotEmpty == true;

  @override
  void initState() {
    super.initState();
    _answer = TextEditingController(text: widget.task.submissionText);
  }

  @override
  void dispose() {
    _answer.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    setState(() {
      _error = null;
      _picking = true;
    });
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'docx', 'zip'],
        withData: true,
        allowMultiple: false,
      );
      if (!mounted || result == null) return;
      final file = result.files.single;
      if (file.size < 1 || file.size > _limit || file.bytes == null) {
        setState(() => _error = 'Pilih file yang dapat dibaca, maksimal 5 MB.');
        return;
      }
      setState(() {
        _file = file;
        _removeExisting = false;
      });
    } catch (e) {
      if (mounted) setState(() => _error = 'Gagal memilih file: $e');
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  Future<void> _send() async {
    final text = _answer.text.trim();
    if (utf8.encode(text).length > 20000) {
      setState(() => _error = 'Jawaban terlalu panjang (maksimal 20.000 byte).');
      return;
    }
    if (text.isEmpty && _file == null && (!_hasOldFile || _removeExisting)) {
      setState(() => _error = 'Pilih file atau masukkan jawaban/tautan.');
      return;
    }

    setState(() {
      _error = null;
      _sending = true;
    });
    try {
      await widget.onSubmit(SubmissionDraft(
        text: text,
        bytes: _file?.bytes,
        name: _file?.name,
        removeExisting: _removeExisting,
      ));
      if (!mounted) return;
      setState(() => _sending = false);
      Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _sending = false;
          _error = e.toString().replaceFirst('Exception: ', '');
        });
      }
    }
  }

  Future<void> _download() async {
    setState(() {
      _error = null;
      _downloading = true;
    });
    try {
      await widget.onDownload();
    } catch (e) {
      if (mounted) setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _downloading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    final busy = _picking || _sending || _downloading;
    final fileName = _file?.name ??
        (_hasOldFile && !_removeExisting ? task.attachmentName : null);

    return PopScope(
      canPop: !_sending,
      child: AlertDialog(
        title: Text(task.isSubmitted ? 'Pengumpulan tugas' : 'Upload tugas'),
        content: SizedBox(
          width: 520,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(task.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(task.course),
                Text('Deadline: ${task.deadline}'),
                if (task.isSubmitted) ...[
                  const SizedBox(height: 12),
                  const Text('Sudah dikumpulkan', style: TextStyle(color: Colors.green)),
                  if (task.submittedAt != null) Text('Dikirim: ${task.submittedAt}'),
                  if (task.grade != null) Text('Nilai: ${task.grade}'),
                  if (task.feedback?.isNotEmpty == true) Text('Catatan: ${task.feedback}'),
                ],
                const SizedBox(height: 16),
                if (!task.canSubmit)
                  const Text('Deadline telah lewat. Pengumpulan ditutup.', style: TextStyle(color: Colors.orange)),
                const SizedBox(height: 8),
                TextField(
                  controller: _answer,
                  readOnly: !task.canSubmit || busy,
                  minLines: 3,
                  maxLines: 6,
                  decoration: const InputDecoration(
                    labelText: 'Jawaban / tautan (opsional jika ada file)',
                    hintText: 'Masukkan jawaban atau tautan Google Drive/GitHub',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Theme.of(context).dividerColor),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text('Lampiran file', style: TextStyle(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      if (fileName != null) Text(fileName, maxLines: 2, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 6),
                      const Text('PDF, DOCX, ZIP • maksimal 5 MB'),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (task.canSubmit)
                            OutlinedButton.icon(
                              onPressed: busy ? null : _pick,
                              icon: const Icon(Icons.upload_file),
                              label: Text(fileName == null ? 'Pilih file' : 'Ganti file'),
                            ),
                          if (_hasOldFile)
                            OutlinedButton.icon(
                              onPressed: busy ? null : _download,
                              icon: const Icon(Icons.download),
                              label: const Text('Unduh file lama'),
                            ),
                          if (task.canSubmit && fileName != null)
                            TextButton.icon(
                              onPressed: busy ? null : () => setState(() {
                                _file = null;
                                _removeExisting = true;
                              }),
                              icon: const Icon(Icons.close),
                              label: const Text('Hapus lampiran'),
                            ),
                          if (task.canSubmit && _hasOldFile && _removeExisting)
                            TextButton(
                              onPressed: busy ? null : () => setState(() => _removeExisting = false),
                              child: const Text('Pulihkan lampiran lama'),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (task.isSubmitted && task.canSubmit)
                  const Padding(
                    padding: EdgeInsets.only(top: 12),
                    child: Text('Pengumpulan ulang mengganti jawaban sebelumnya dan mengosongkan nilai lama.'),
                  ),
                if (_error != null) ...[
                  const SizedBox(height: 10),
                  Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                ],
                if (busy) ...[
                  const SizedBox(height: 10),
                  const LinearProgressIndicator(),
                ],
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: busy ? null : () => Navigator.of(context).pop(false),
            child: Text(task.canSubmit ? 'Batal' : 'Tutup'),
          ),
          if (task.canSubmit)
            FilledButton.icon(
              onPressed: busy ? null : _send,
              icon: const Icon(Icons.send),
              label: Text(task.isSubmitted ? 'Kumpulkan ulang' : 'Kumpulkan tugas'),
            ),
        ],
      ),
    );
  }
}

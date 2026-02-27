import 'package:flutter/material.dart';
import '../models/note.dart';
import '../services/note_storage_service.dart';

class NoteDetailScreen extends StatefulWidget {
  final Note? note;

  const NoteDetailScreen({super.key, this.note});

  @override
  State<NoteDetailScreen> createState() => _NoteDetailScreenState();
}

class _NoteDetailScreenState extends State<NoteDetailScreen> {
  final NoteStorageService _storageService = NoteStorageService();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();

  late Note _currentNote;

  @override
  void initState() {
    super.initState();

    // Initialize with existing note or create new one
    if (widget.note != null) {
      _currentNote = widget.note!;
      _titleController.text = _currentNote.title;
      _contentController.text = _currentNote.content;
    } else {
      _currentNote = Note.create();
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _saveNote() async {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();

    // Don't save empty notes
    if (title.isEmpty && content.isEmpty) {
      // If editing existing note and now empty, delete it
      if (widget.note != null) {
        await _storageService.deleteNote(_currentNote.id);
      }
      return;
    }

    // Update note with new values
    _currentNote = _currentNote.copyWith(
      title: title,
      content: content,
      updatedAt: DateTime.now(),
    );

    await _storageService.saveNote(_currentNote);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        await _saveNote();
        if (context.mounted) {
          Navigator.pop(
            context,
            true,
          ); // Return true to indicate refresh needed
        }
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: Icon(
              Icons.arrow_back,
              color: Theme.of(context).colorScheme.onSurface,
            ),
            onPressed: () async {
              await _saveNote();
              if (context.mounted) {
                Navigator.pop(context, true);
              }
            },
          ),
          title: Text(
            widget.note == null ? 'Ghi chú mới' : 'Chỉnh sửa ghi chú',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
              fontSize: 18,
            ),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Title TextField
              TextField(
                controller: _titleController,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
                decoration: const InputDecoration(
                  hintText: 'Tiêu đề',
                  hintStyle: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey,
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                ),
              ),

              const Divider(height: 1),

              // Content TextField
              Expanded(
                child: TextField(
                  controller: _contentController,
                  style: const TextStyle(fontSize: 16, height: 1.5),
                  decoration: const InputDecoration(
                    hintText: 'Bắt đầu viết ghi chú của bạn...',
                    hintStyle: TextStyle(fontSize: 16, color: Colors.grey),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                  ),
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top,
                  keyboardType: TextInputType.multiline,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

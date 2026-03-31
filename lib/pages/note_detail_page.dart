import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:vichaar_vani/controller/note_controller.dart';
import 'package:vichaar_vani/models/note_model.dart';
import 'package:vichaar_vani/utils/toast_message.dart';

class NoteDetailPage extends StatefulWidget {
  final Note note;

  const NoteDetailPage({Key? key, required this.note}) : super(key: key);

  @override
  State<NoteDetailPage> createState() => _NoteDetailPageState();
}

class _NoteDetailPageState extends State<NoteDetailPage> {
  final NoteController _controller = Get.find<NoteController>();
  late final TextEditingController _refinedTextController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _refinedTextController =
        TextEditingController(text: widget.note.refinedText);
  }

  @override
  void dispose() {
    _refinedTextController.dispose();
    super.dispose();
  }

  Future<void> _saveChanges() async {
    if (_refinedTextController.text.trim().isEmpty) {
      Utils().toastMessage("Note cannot be empty.");
      return;
    }

    setState(() => _isSaving = true);

    await _controller.updateNote(
      noteId: widget.note.id,
      updatedRefinedText: _refinedTextController.text.trim(),
    );

    if (mounted) {
      setState(() => _isSaving = false);
    }
    Utils().toastMessage("Note updated successfully!");
    Get.back();
  }

  void _confirmDelete() {
    Get.defaultDialog(
      title: "Delete Note",
      middleText: "Are you sure you want to permanently delete this note?",
      textConfirm: "Delete",
      textCancel: "Cancel",
      confirmTextColor: Colors.white,
      buttonColor: Colors.red,
      onConfirm: () async {
        Get.back(); // Close dialog
        await _controller.deleteNote(widget.note.id);
        Get.back();// Go back to home page
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("View & Edit Note"),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0), // Remove bottom padding
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Created on: ${DateFormat.yMMMMd().add_jm().format(widget.note.createdAt)}",
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: TextFormField(
                controller: _refinedTextController,
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                keyboardType: TextInputType.multiline,
                style: const TextStyle(fontSize: 16, height: 1.5),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  hintText: "Your refined thoughts...",
                ),
              ),
            ),
          ],
        ),
      ),
      // Use bottomNavigationBar for persistent buttons
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.delete_outline),
                label: const Text("Delete"),
                onPressed: _confirmDelete,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                  minimumSize: const Size(double.infinity, 50),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ElevatedButton.icon(
                icon: _isSaving
                    ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2))
                    : const Icon(Icons.save_alt_outlined),
                label: const Text("Save"),
                onPressed: _isSaving ? null : _saveChanges,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
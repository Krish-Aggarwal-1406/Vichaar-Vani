  import 'package:cloud_firestore/cloud_firestore.dart';
  import 'package:firebase_auth/firebase_auth.dart';
  import 'package:get/get.dart';
  import '../models/note_model.dart';
  import '../utils/toast_message.dart';

  class NoteController extends GetxController {
    final FirebaseFirestore _firestore = FirebaseFirestore.instance;
    final FirebaseAuth _auth = FirebaseAuth.instance;

    RxList<Note> noteList = <Note>[].obs;
    RxBool isLoading = false.obs;

    @override
    void onInit() {
      super.onInit();
      fetchNotes();
    }

    Future<void> fetchNotes() async {
      User? user = _auth.currentUser;
      if (user == null) return;

      try {
        isLoading.value = true;
        final snapshot = await _firestore
            .collection('notes')
            .where('userId', isEqualTo: user.uid)
            .orderBy('createdAt', descending: true)
            .get();

        noteList.value = snapshot.docs.map((doc) {
          return Note.fromMap(doc.data(), doc.id);
        }).toList();
      } catch (e) {
        Get.snackbar("Error", "Failed to fetch notes: $e");
      } finally {
        isLoading.value = false;
      }
    }

    Future<void> addNote(Note note) async {
      User? user = _auth.currentUser;
      if (user == null) {
        Get.snackbar("Error", "You must be logged in to add a note.");
        return;
      }

      try {
        final noteWithUser = note.copyWith(userId: user.uid);
        final docRef =
        await _firestore.collection('notes').add(noteWithUser.toMap());

        final newNote = noteWithUser.copyWith(id: docRef.id);
        noteList.insert(0, newNote);
      } catch (e) {
        Get.snackbar("Error", "Failed to add note: $e");
      }
    }

    Future<void> updateNote({
      required String noteId,
      required String updatedRefinedText,
    }) async {
      try {
        await _firestore.collection('notes').doc(noteId).update({
          'refinedText': updatedRefinedText,
        });

        final index = noteList.indexWhere((note) => note.id == noteId);
        if (index != -1) {
          final updatedNote =
          noteList[index].copyWith(refinedText: updatedRefinedText);
          noteList[index] = updatedNote;
        }
      } catch (e) {
        Get.snackbar("Update Failed", e.toString(),
            snackPosition: SnackPosition.BOTTOM);
      }
    }

    Future<void> deleteNote(String noteId) async {
      try {
        await _firestore.collection('notes').doc(noteId).delete();
        noteList.removeWhere((note) => note.id == noteId);
        Utils().toastMessage("Note deleted successfully.");
        Get.back();
      } catch (e) {
        Utils().toastMessage("Failed to delete note: $e");
      }
    }
  }
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:http/http.dart' as http;
import 'package:vichaar_vani/controller/note_controller.dart';
import 'package:vichaar_vani/models/note_model.dart';
import 'package:vichaar_vani/utils/toast_message.dart';

class AddNotePage extends StatefulWidget {
  const AddNotePage({Key? key}) : super(key: key);

  @override
  State<AddNotePage> createState() => _AddNotePageState();
}

class _AddNotePageState extends State<AddNotePage> {
  final NoteController _noteController = Get.find<NoteController>();
  final stt.SpeechToText _speech = stt.SpeechToText();
  final TextEditingController _refinedController = TextEditingController();
  final TextEditingController _rawTextController = TextEditingController();

  bool _isListening = false;
  bool _isRefining = false;

  @override
  void dispose() {
    _refinedController.dispose();
    _rawTextController.dispose();
    super.dispose();
  }

  Future<void> _startListening() async {
    bool available = await _speech.initialize(
      onStatus: (status) {
        if (status == 'notListening' || status == 'done') {
          setState(() => _isListening = false);
        }
      },
      onError: (errorNotification) {
        print('Speech recognition error: ${errorNotification.errorMsg}');
      },
    );

    if (available) {
      setState(() {
        _rawTextController.clear();
        _refinedController.clear();
        _isListening = true;
      });

      _speech.listen(
        onResult: (result) {
          _rawTextController.text = result.recognizedWords;
        },
        listenFor: const Duration(seconds: 60),
        pauseFor: const Duration(seconds: 10),
        partialResults: true,
      );
    } else {
      Utils().toastMessage("Microphone access denied or unavailable.");
      setState(() => _isListening = false);
    }
  }

  void _stopListening() {
    _speech.stop();
    setState(() => _isListening = false);
  }

  Future<void> _refineTextWithGemini() async {
    if (_rawTextController.text.trim().isEmpty) {
      Utils().toastMessage("Please record something first.");
      return;
    }

    setState(() => _isRefining = true);

    const apiKey = "AIzaSyBu2wWPmTrHTEFuJKgj3KZF_lGhf1ZwS-c";
    const prompt =
        "Refine the following transcription. Correct grammar, add punctuation, and structure it into clear paragraphs or bullet points without losing any information.";

    final uri = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash-latest:generateContent?key=$apiKey');

    final body = jsonEncode({
      "contents": [
        {
          "parts": [
            {"text": "$prompt\n\n${_rawTextController.text}"}
          ]
        }
      ]
    });

    try {
      final response = await http.post(
        uri,
        headers: {"Content-Type": "application/json"},
        body: body,
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        final refined =
        decoded['candidates'][0]['content']['parts'][0]['text'];
        _refinedController.text = refined;
      } else {
        final errorBody = jsonDecode(response.body);
        final errorMessage = errorBody['error']['message'];
        Utils().toastMessage("Gemini Error: $errorMessage");
      }
    } catch (e) {
      Utils().toastMessage("Error: $e");
    }

    setState(() => _isRefining = false);
  }

  Future<void> _saveNote() async {
    if (_rawTextController.text.trim().isEmpty ||
        _refinedController.text.trim().isEmpty) {
      Utils().toastMessage("Both raw and refined text are required.");
      return;
    }

    final note = Note(
      id: '',
      rawText: _rawTextController.text.trim(),
      refinedText: _refinedController.text.trim(),
      createdAt: DateTime.now(),
      userId: '',
    );

    await _noteController.addNote(note);
    Get.back();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Voice Note")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Step 1: Record Your Voice",
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              TextFormField(
                controller: _rawTextController,
                maxLines: 5,
                decoration: const InputDecoration(
                  hintText: "Your transcription will appear here...",
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _isListening ? _stopListening : _startListening,
                icon: Icon(_isListening ? Icons.stop : Icons.mic),
                label:
                Text(_isListening ? "Stop Recording" : "Start Recording"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isListening
                      ? Colors.red
                      : Theme.of(context).colorScheme.secondary,
                ),
              ),
              const SizedBox(height: 30),
              Text("Step 2: Refine with AI",
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _isRefining ? null : _refineTextWithGemini,
                child: _isRefining
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Refine with Gemini"),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _refinedController,
                maxLines: 8,
                decoration: const InputDecoration(
                  hintText: "Refined note appears here...",
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: _saveNote,
                child: const Text("Save Note"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
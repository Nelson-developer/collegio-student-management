import 'package:flutter/material.dart';

import '../main.dart';
import '../models/user_model.dart';
import '../utils/error_handler.dart';

class PatchStudentScreen extends StatefulWidget {
  final UserModel student;

  const PatchStudentScreen({super.key, required this.student});

  @override
  State<PatchStudentScreen> createState() => _PatchStudentScreenState();
}

class _PatchStudentScreenState extends State<PatchStudentScreen> {
  final valueController = TextEditingController();

  String selectedField = 'name';
  bool loading = false;

  @override
  void dispose() {
    valueController.dispose();
    super.dispose();
  }

  Future<void> save() async {
    final value = valueController.text.trim();

    if (value.isEmpty) {
      ErrorHandler.showError(context, Exception('Enter a new value'));
      return;
    }

    final id = widget.student.id;

    if (id == null) {
      ErrorHandler.showError(context, Exception('Student ID is missing'));
      return;
    }

    setState(() {
      loading = true;
    });

    try {
      await appState.api.patchUser(id, {selectedField: value});

      if (!mounted) return;

      ErrorHandler.showSuccess(context, 'Student updated successfully!');

      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;

      ErrorHandler.showError(context, error);
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Update Student Field'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [
            const Icon(Icons.edit_note, size: 85, color: Colors.indigo),

            const SizedBox(height: 25),

            DropdownButtonFormField<String>(
              initialValue: selectedField,
              decoration: const InputDecoration(
                labelText: 'Select field',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.list),
              ),

              items: const [
                DropdownMenuItem(value: 'name', child: Text('Student Name')),
                DropdownMenuItem(value: 'email', child: Text('Email Address')),
                DropdownMenuItem(value: 'course', child: Text('Course')),
              ],

              onChanged: loading
                  ? null
                  : (newValue) {
                      if (newValue != null) {
                        setState(() {
                          selectedField = newValue;
                        });
                      }
                    },
            ),

            const SizedBox(height: 20),

            TextField(
              controller: valueController,
              enabled: !loading,
              decoration: const InputDecoration(
                labelText: 'Enter new value',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.edit),
              ),
            ),

            const SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              height: 50,

              child: ElevatedButton(
                onPressed: loading ? null : save,

                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                ),

                child: loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'UPDATE FIELD',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

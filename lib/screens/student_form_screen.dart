import 'package:flutter/material.dart';

import '../main.dart';
import '../models/user_model.dart';
import '../utils/error_handler.dart';

class StudentFormScreen extends StatefulWidget {
  final UserModel? student;
  const StudentFormScreen({super.key, this.student});
  @override
  State<StudentFormScreen> createState() => _StudentFormScreenState();
}

class _StudentFormScreenState extends State<StudentFormScreen> {
  final keyForm = GlobalKey<FormState>();
  late TextEditingController name, email, course;
  bool loading = false;
  bool get editing => widget.student != null;
  @override
  void initState() {
    super.initState();
    name = TextEditingController(text: widget.student?.name ?? '');
    email = TextEditingController(text: widget.student?.email ?? '');
    course = TextEditingController(text: widget.student?.course ?? '');
  }

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    course.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (!keyForm.currentState!.validate()) return;
    setState(() => loading = true);
    try {
      final u = UserModel(
        id: widget.student?.id,
        name: name.text.trim(),
        email: email.text.trim(),
        course: course.text.trim(),
      );
      if (editing) {
        await appState.api.updateUser(u);
      } else {
        await appState.api.createUser(u);
      }
      if (!mounted) return;
      ErrorHandler.showSuccess(
        context,
        editing ? 'Student updated' : 'Student registered',
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (mounted) ErrorHandler.showError(context, e);
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(editing ? 'Update Student' : 'Register Student'),
    ),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: keyForm,
        child: Column(
          children: [
            field(name, 'Student name', Icons.person),
            const SizedBox(height: 15),
            field(
              email,
              'Email address',
              Icons.email,
              keyboard: TextInputType.emailAddress,
            ),
            const SizedBox(height: 15),
            field(course, 'Course', Icons.school),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: loading ? null : save,
                child: loading
                    ? const CircularProgressIndicator()
                    : Text(editing ? 'UPDATE STUDENT' : 'REGISTER STUDENT'),
              ),
            ),
          ],
        ),
      ),
    ),
  );
  Widget field(
    TextEditingController c,
    String label,
    IconData icon, {
    TextInputType keyboard = TextInputType.text,
  }) => TextFormField(
    controller: c,
    keyboardType: keyboard,
    decoration: InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      border: const OutlineInputBorder(),
    ),
    validator: (v) =>
        v == null || v.trim().isEmpty ? '$label is required' : null,
  );
}

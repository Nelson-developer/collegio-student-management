import 'package:flutter/material.dart';

import '../main.dart';
import '../models/user_model.dart';
import '../utils/error_handler.dart';
import 'student_form_screen.dart';
import 'patch_student_screen.dart';

class UserScreen extends StatefulWidget {
  const UserScreen({super.key});

  @override
  State<UserScreen> createState() => _UserScreenState();
}

class _UserScreenState extends State<UserScreen> {
  late Future<List<UserModel>> future;
  final TextEditingController search = TextEditingController();

  @override
  void initState() {
    super.initState();
    future = appState.api.getUsers();
  }

  void refresh() {
    setState(() {
      future = appState.api.getUsers();
    });
  }

  Future<void> openForm([UserModel? student]) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => StudentFormScreen(student: student)),
    );

    if (result == true && mounted) {
      refresh();
    }
  }

  Future<void> remove(UserModel student) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete student?'),
        content: Text('Are you sure you want to delete ${student.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true || student.id == null) return;

    try {
      await appState.api.deleteUser(student.id!);

      if (mounted) {
        ErrorHandler.showSuccess(context, 'Student deleted successfully');
        refresh();
      }
    } catch (e) {
      if (mounted) {
        ErrorHandler.showError(context, e);
      }
    }
  }

  Future<void> openPatch(UserModel student) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => PatchStudentScreen(student: student)),
    );

    if (result == true && mounted) {
      refresh();
    }
  }

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Students'),
        actions: [
          IconButton(onPressed: refresh, icon: const Icon(Icons.refresh)),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => openForm(),
        icon: const Icon(Icons.person_add),
        label: const Text('Register'),
      ),

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: search,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search students',
                border: OutlineInputBorder(),
              ),
            ),
          ),

          Expanded(
            child: FutureBuilder<List<UserModel>>(
              future: future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error, color: Colors.red, size: 48),
                        Text('Could not load students: ${snapshot.error}'),
                        ElevatedButton(
                          onPressed: refresh,
                          child: const Text('Try again'),
                        ),
                      ],
                    ),
                  );
                }

                final students = (snapshot.data ?? []).where((student) {
                  final query = search.text.toLowerCase();

                  return '${student.name} ${student.email} ${student.course}'
                      .toLowerCase()
                      .contains(query);
                }).toList();

                if (students.isEmpty) {
                  return const Center(child: Text('No students found'));
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    final newFuture = appState.api.getUsers();

                    setState(() {
                      future = newFuture;
                    });

                    await newFuture;
                  },

                  child: ListView.builder(
                    itemCount: students.length,
                    itemBuilder: (context, index) {
                      final student = students[index];

                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),

                        child: ListTile(
                          leading: CircleAvatar(
                            child: Text(
                              student.name.isEmpty
                                  ? '?'
                                  : student.name[0].toUpperCase(),
                            ),
                          ),

                          title: Text(student.name),

                          subtitle: Text(
                            '${student.email}\n'
                            '${student.course} • ID ${student.id}',
                          ),

                          isThreeLine: true,

                          onTap: () => openForm(student),

                          trailing: PopupMenuButton<String>(
                            onSelected: (value) {
                              if (value == 'edit') {
                                openForm(student);
                              } else if (value == 'patch') {
                                openPatch(student);
                              } else if (value == 'delete') {
                                remove(student);
                              }
                            },

                            itemBuilder: (context) => const [
                              PopupMenuItem(
                                value: 'edit',
                                child: Text('Edit student (PUT)'),
                              ),
                              PopupMenuItem(
                                value: 'patch',
                                child: Text('Update field (PATCH)'),
                              ),
                              PopupMenuItem(
                                value: 'delete',
                                child: Text('Delete student'),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

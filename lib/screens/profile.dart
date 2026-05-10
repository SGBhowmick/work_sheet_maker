import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:work_sheet_maker/bloc/diary_bloc.dart';
import 'package:work_sheet_maker/events/diary_events.dart';
import 'package:work_sheet_maker/models/profile.dart';

class ProfileSettingsPage extends StatefulWidget {
  const ProfileSettingsPage({super.key});

  @override
  State<ProfileSettingsPage> createState() => _ProfileSettingsPageState();
}

class _ProfileSettingsPageState extends State<ProfileSettingsPage> {
  final _name = TextEditingController();
  final _id = TextEditingController();
  final _dept = TextEditingController();
  final _sup = TextEditingController();

  @override
  void initState() {
    super.initState();
    final p = context.read<DiaryBloc>().state.profile;
    if (p != null) {
      _name.text = p.name;
      _id.text = p.empId;
      _dept.text = p.dept;
      _sup.text = p.supervisor;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _id.dispose();
    _dept.dispose();
    _sup.dispose();
    super.dispose();
  }

  void _save() {
    final p = UserProfile(
      name: _name.text,
      empId: _id.text,
      dept: _dept.text,
      supervisor: _sup.text,
    );
    context.read<DiaryBloc>().add(UpdateProfile(p));
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Profile Updated")));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("My Profile")),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const Text(
              "These details will appear on your generated work diary header.",
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _name,
              decoration: const InputDecoration(
                labelText: 'Full Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _id,
              decoration: const InputDecoration(
                labelText: 'Employee / Project ID',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _dept,
              decoration: const InputDecoration(
                labelText: 'Department / Team',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _sup,
              decoration: const InputDecoration(
                labelText: 'Supervisor Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton(
                onPressed: _save,
                child: const Text("SAVE PROFILE"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

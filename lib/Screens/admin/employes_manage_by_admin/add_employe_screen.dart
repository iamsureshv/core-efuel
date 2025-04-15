import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
class AddEmployeeScreen extends ConsumerStatefulWidget{
_AddEmployeeState createState() => _AddEmployeeState();
}
class _AddEmployeeState extends ConsumerState<AddEmployeeScreen> {


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Employee'),
        leading: const BackButton(),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 40,
              backgroundColor: Colors.grey,
              child: Icon(Icons.person, size: 40, color: Colors.white),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () {},
              child: const Text('Upload Photo'),
            ),
            const SizedBox(height: 24),

            // Employee Details
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Employee Details', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      items: ['Manager', 'Staff'].map((e) {
                        return DropdownMenuItem(value: e, child: Text(e));
                      }).toList(),
                      onChanged: (value) {},
                      decoration: const InputDecoration(labelText: 'Designation'),
                    ),
                    const SizedBox(height: 12),
                    const TextField(decoration: InputDecoration(labelText: 'Full Name')),
                    const SizedBox(height: 12),
                    const TextField(decoration: InputDecoration(labelText: 'Phone Number')),
                    const SizedBox(height: 12),
                    const TextField(decoration: InputDecoration(labelText: 'Secondary Contact')),
                    const SizedBox(height: 12),
                    const TextField(decoration: InputDecoration(labelText: 'Email Address')),
                    const SizedBox(height: 12),
                    TextField(
                      decoration: const InputDecoration(
                        labelText: 'Date of Joining',
                        suffixIcon: Icon(Icons.calendar_today),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Upload Sections
            UploadSection(title: 'Pan Card', hint: 'Upload the employee\'s PAN card file'),
            UploadSection(title: 'Aadhar Card', hint: 'Upload the employee\'s aadhar card file'),
            UploadSection(title: 'Bank Pass Book', hint: 'Upload bank passbook or info file'),
            UploadSection(title: 'Police Verification', hint: 'Upload police verification certificate'),

            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
              child: const Text('Submit'),
            ),
          ],
        ),
      ),
    );
  }
}

class UploadSection extends StatelessWidget {
  final String title;
  final String hint;

  const UploadSection({super.key, required this.title, required this.hint});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(hint, style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.upload),
              label: const Text('Upload'),
            )
          ],
        ),
      ),
    );
  }
}

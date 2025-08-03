import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../services/meeting_service.dart';

class CreateMeetingScreen extends StatefulWidget {
  @override
  _CreateMeetingScreenState createState() => _CreateMeetingScreenState();
}

class _CreateMeetingScreenState extends State<CreateMeetingScreen> {
  final _formKey = GlobalKey<FormState>();

  String? _title;
  String? _description;
  DateTime? _date;
  String? _duration;
  String? _hostId;

  final _dateController = TextEditingController();

  @override
  void dispose() {
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: DateTime(now.year + 5),
    );
    if (selectedDate != null) {
      setState(() {
        _date = selectedDate;
        _dateController.text = DateFormat('yyyy-MM-dd').format(selectedDate);
      });
    }
  }

  void _submit() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      try {
        final meeting = await MeetingService.createMeeting(
          title: _title!,
          description: _description!,
          date: _date!.toIso8601String(),
          duration: int.parse(_duration!),
          hostId: _hostId!,
        );

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Meeting Created: ${meeting['title']}')),
        );

        // Optionally navigate back or clear form here
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to create meeting: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Create New Meeting')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                decoration: InputDecoration(labelText: 'Title'),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                onSaved: (v) => _title = v,
              ),
              TextFormField(
                decoration: InputDecoration(labelText: 'Description'),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                onSaved: (v) => _description = v,
              ),
              TextFormField(
                controller: _dateController,
                decoration: InputDecoration(
                  labelText: 'Date (YYYY-MM-DD)',
                  suffixIcon: IconButton(
                    icon: Icon(Icons.calendar_today),
                    onPressed: _pickDate,
                  ),
                ),
                readOnly: true,
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              TextFormField(
                decoration: InputDecoration(labelText: 'Duration (minutes)'),
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Required';
                  if (int.tryParse(v) == null) return 'Must be a number';
                  return null;
                },
                onSaved: (v) => _duration = v,
              ),
              TextFormField(
                decoration: InputDecoration(labelText: 'Host ID'),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                onSaved: (v) => _hostId = v,
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: _submit,
                child: Text('Create Meeting'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

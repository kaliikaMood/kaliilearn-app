import 'package:flutter/material.dart';
import '../../components/kl_colors.dart';
import '../../services/meeting_service.dart';

class OngoingMeetingsSection extends StatefulWidget {
  const OngoingMeetingsSection({super.key});

  @override
  _OngoingMeetingsSectionState createState() => _OngoingMeetingsSectionState();
}

class _OngoingMeetingsSectionState extends State<OngoingMeetingsSection> {
  List<Map<String, dynamic>> _meetings = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchMeetings();
  }

  Future<void> _fetchMeetings() async {
    print('Fetching meetings...');
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final meetings = await MeetingService.getAllMeetings();
      print('Meetings fetched: ${meetings.length}');
      setState(() {
        _meetings = meetings;
        _loading = false;
      });
    } catch (e) {
      print('Error fetching meetings: $e');
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  void _onMeetingTap(String? meetingId) {
    print('Meeting tapped with ID: $meetingId');
    if (meetingId == null || meetingId.isEmpty) {
      print('No meeting ID found, not navigating.');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No meeting ID available')),
      );
      return;
    }

    print('Navigating to /join-meeting with ID: $meetingId');
    Navigator.pushNamed(
      context,
      '/join-meeting',
      arguments: {'meetingId': meetingId},
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: KLColors.background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Ongoing Meetings',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: KLColors.primary,
            ),
          ),
          const SizedBox(height: 12),
          if (_loading)
            const Center(child: CircularProgressIndicator())
          else if (_error != null)
            Center(
              child: Text(
                'Error: $_error',
                style: const TextStyle(color: Colors.red),
              ),
            )
          else if (_meetings.isEmpty)
            const Center(child: Text('No meetings available'))
          else
            ..._meetings.map((meeting) {
              final title = meeting['title'] ?? 'No Title';
              final dateStr = meeting['date'] ?? '';
              final meetingId = meeting['_id']?.toString(); 
              String formattedDate = dateStr;
              try {
                final date = DateTime.parse(dateStr);
                formattedDate =
                    '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
              } catch (_) {}

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: InkWell(
                  onTap: () => _onMeetingTap(meetingId),
                  child: Row(
                    children: [
                      const Icon(Icons.video_call, size: 20, color: Colors.green),
                      const SizedBox(width: 8),
                      Text(
                        '$title - $formattedDate',
                        style: TextStyle(fontSize: 16, color: KLColors.text),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
        ],
      ),
    );
  }
}

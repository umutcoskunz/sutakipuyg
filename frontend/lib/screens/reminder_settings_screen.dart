import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/reminder_model.dart';
import '../providers/auth_provider.dart';
import '../providers/reminder_provider.dart';

class ReminderSettingsScreen extends StatefulWidget {
  const ReminderSettingsScreen({super.key});

  @override
  State<ReminderSettingsScreen> createState() => _ReminderSettingsScreenState();
}

class _ReminderSettingsScreenState extends State<ReminderSettingsScreen> {
  bool _initialized = false;
  late bool _enabled;
  late int _interval;
  late TimeOfDay _startTime;
  late TimeOfDay _endTime;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) {
      return;
    }
    final reminder =
        context.read<ReminderProvider>().reminder ??
        context.read<AuthProvider>().reminder ??
        const ReminderModel(
          notificationsEnabled: true,
          reminderIntervalMinutes: 120,
          startTime: '08:00',
          endTime: '23:00',
        );

    _enabled = reminder.notificationsEnabled;
    _interval = reminder.reminderIntervalMinutes ?? 120;
    _startTime = _parse(reminder.startTime);
    _endTime = _parse(reminder.endTime);
    _initialized = true;
  }

  TimeOfDay _parse(String value) {
    final parts = value.split(':');
    return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
  }

  String _format(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  Future<void> _pickTime(bool start) async {
    final initial = start ? _startTime : _endTime;
    final result = await showTimePicker(context: context, initialTime: initial);
    if (result == null) {
      return;
    }
    setState(() {
      if (start) {
        _startTime = result;
      } else {
        _endTime = result;
      }
    });
  }

  Future<void> _save() async {
    final reminder = ReminderModel(
      notificationsEnabled: _enabled,
      reminderIntervalMinutes: _interval,
      startTime: _format(_startTime),
      endTime: _format(_endTime),
      customTimes: const [],
    );
    final provider = context.read<ReminderProvider>();
    final ok = await provider.saveReminder(reminder);

    if (!mounted) {
      return;
    }

    if (ok) {
      context.read<AuthProvider>().updateReminder(reminder);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Hatırlatma ayarları kaydedildi.')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.error ?? 'Kaydetme başarısız.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Hatırlatmalar',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 16),
        SwitchListTile(
          value: _enabled,
          onChanged: (value) => setState(() => _enabled = value),
          title: const Text('Bildirimleri aç'),
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<int>(
          initialValue: _interval,
          items: const [
            DropdownMenuItem(value: 60, child: Text('Her 1 saat')),
            DropdownMenuItem(value: 120, child: Text('Her 2 saat')),
            DropdownMenuItem(value: 180, child: Text('Her 3 saat')),
          ],
          onChanged: (value) => setState(() => _interval = value ?? 120),
          decoration: const InputDecoration(labelText: 'Hatırlatma sıklığı'),
        ),
        const SizedBox(height: 16),
        ListTile(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          tileColor: Colors.white,
          title: const Text('Başlangıç saati'),
          subtitle: Text(_format(_startTime)),
          trailing: const Icon(Icons.schedule),
          onTap: () => _pickTime(true),
        ),
        const SizedBox(height: 12),
        ListTile(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          tileColor: Colors.white,
          title: const Text('Bitiş saati'),
          subtitle: Text(_format(_endTime)),
          trailing: const Icon(Icons.schedule),
          onTap: () => _pickTime(false),
        ),
        const SizedBox(height: 24),
        FilledButton(onPressed: _save, child: const Text('Kaydet')),
      ],
    );
  }
}

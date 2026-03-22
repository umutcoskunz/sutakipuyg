import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/reminder_provider.dart';
import '../providers/water_provider.dart';
import '../widgets/quick_add_buttons.dart';
import '../widgets/water_progress_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _manualController = TextEditingController();
  int? _selectedQuickAmount;
  bool _manualMode = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) {
        return;
      }
      await context.read<WaterProvider>().loadDashboard();
      if (!mounted) {
        return;
      }
      await context.read<ReminderProvider>().loadReminder();
    });
  }

  @override
  void dispose() {
    _manualController.dispose();
    super.dispose();
  }

  Future<void> _addWater(int amount) async {
    final ok = await context.read<WaterProvider>().addWater(amount);
    if (!mounted) {
      return;
    }

    if (ok) {
      setState(() {
        _selectedQuickAmount = null;
        _manualMode = false;
        _manualController.clear();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$amount ml su eklendi.')),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.read<WaterProvider>().error ?? 'Su eklenemedi.'),
      ),
    );
  }

  Future<void> _submitQuickAdd() async {
    if (_selectedQuickAmount == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Önce bir hızlı su miktarı seç.')),
      );
      return;
    }
    await _addWater(_selectedQuickAmount!);
  }

  Future<void> _submitManualAdd() async {
    final value = int.tryParse(_manualController.text.trim());
    if (value == null || value <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sadece pozitif tam sayı girilebilir.')),
      );
      return;
    }
    await _addWater(value);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final waterProvider = context.watch<WaterProvider>();
    final reminder = context.watch<ReminderProvider>().reminder;

    if (user == null) {
      return const SizedBox.shrink();
    }

    final summary = waterProvider.today;
    if (waterProvider.isLoading && summary == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: waterProvider.loadDashboard,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Merhaba, ${user.firstName}',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 16),
          if (summary != null) WaterProgressCard(summary: summary, user: user),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hızlı su ekle',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  QuickAddButtons(
                    onSelect: (amount) {
                      setState(() {
                        _selectedQuickAmount = amount;
                        _manualMode = false;
                      });
                    },
                    selectedAmount: _selectedQuickAmount,
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: waterProvider.isLoading ? null : _submitQuickAdd,
                      child: Text(
                        _selectedQuickAmount == null
                            ? 'Ekle'
                            : '${_selectedQuickAmount!} ml ekle',
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: OutlinedButton(
                      onPressed: waterProvider.isLoading
                          ? null
                          : () {
                              setState(() {
                                _manualMode = !_manualMode;
                                _selectedQuickAmount = null;
                                if (!_manualMode) {
                                  _manualController.clear();
                                }
                              });
                            },
                      child: Text(
                        _manualMode ? 'Manuel eklemeyi kapat' : 'Manuel ekle',
                      ),
                    ),
                  ),
                  if (_manualMode) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _manualController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            onChanged: (_) => setState(() {}),
                            decoration: const InputDecoration(
                              labelText: 'Manuel miktar (ml)',
                              hintText: 'Örnek: 300',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        FilledButton(
                          onPressed: waterProvider.isLoading ||
                                  _manualController.text.trim().isEmpty
                              ? null
                              : _submitManualAdd,
                          child: const Text('Ekle'),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              title: const Text('Bir sonraki hatırlatma'),
              subtitle: Text(
                reminder == null
                    ? 'Hatırlatma ayarı yükleniyor'
                    : reminder.notificationsEnabled
                    ? '${reminder.startTime} - ${reminder.endTime} aralığında aktif'
                    : 'Bildirimler kapalı',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

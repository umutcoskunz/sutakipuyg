import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/utils/formatters.dart';
import '../providers/auth_provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _ageController = TextEditingController();
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  int? _recommendedGoal;
  double? _bmi;
  String? _bmiCategory;
  String _activityLevel = 'medium';

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _ageController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    super.dispose();
  }

  Future<void> _calculate() async {
    if (_weightController.text.isEmpty ||
        _heightController.text.isEmpty ||
        _ageController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Önce boy, kilo ve yaş alanlarını doldur.'),
        ),
      );
      return;
    }

    final result = await context.read<AuthProvider>().calculateWater(
      weight: double.parse(_weightController.text),
      height: double.parse(_heightController.text),
      age: int.parse(_ageController.text),
      activityLevel: _activityLevel,
    );

    if (result == null || !mounted) {
      return;
    }

    setState(() {
      _recommendedGoal = result.recommendedWaterMl;
      _bmi = result.bmi;
      _bmiCategory = mapBmiCategory(result.category);
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    final messenger = ScaffoldMessenger.of(context);
    final ok = await context.read<AuthProvider>().register({
      'firstName': _firstNameController.text.trim(),
      'lastName': _lastNameController.text.trim(),
      'email': _emailController.text.trim(),
      'password': _passwordController.text.trim(),
      'age': int.tryParse(_ageController.text),
      'weight': double.tryParse(_weightController.text),
      'heightCm': double.tryParse(_heightController.text),
      'activityLevel': _activityLevel,
      'dailyGoalMl': _recommendedGoal,
      'wakeUpTime': '08:00',
      'sleepTime': '23:00',
    });

    if (!mounted) {
      return;
    }

    if (ok) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Hesabın oluşturuldu. Şimdi giriş yapabilirsin.'),
        ),
      );
      Navigator.of(context).pop();
      return;
    }

    messenger.showSnackBar(
      SnackBar(
        content: Text(
          context.read<AuthProvider>().errorMessage ?? 'Kayıt başarısız.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loading = context.watch<AuthProvider>().isLoading;

    return Scaffold(
      appBar: AppBar(title: const Text('Kayıt ol')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _firstNameController,
                decoration: const InputDecoration(labelText: 'Ad'),
                validator: (value) =>
                    (value == null || value.isEmpty) ? 'Ad zorunlu.' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _lastNameController,
                decoration: const InputDecoration(labelText: 'Soyad'),
                validator: (value) =>
                    (value == null || value.isEmpty) ? 'Soyad zorunlu.' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'E-posta'),
                validator: (value) => (value == null || !value.contains('@'))
                    ? 'Geçerli e-posta gir.'
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Şifre'),
                validator: (value) => (value == null || value.length < 6)
                    ? 'En az 6 karakter gir.'
                    : null,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _ageController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Yaş'),
                      validator: (value) =>
                          (value == null || value.isEmpty) ? 'Yaş gir.' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _weightController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(labelText: 'Kilo (kg)'),
                      validator: (value) =>
                          (value == null || value.isEmpty) ? 'Kilo gir.' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _heightController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(labelText: 'Boy (cm)'),
                validator: (value) =>
                    (value == null || value.isEmpty) ? 'Boy gir.' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _activityLevel,
                items: const [
                  DropdownMenuItem(value: 'low', child: Text('Düşük')),
                  DropdownMenuItem(value: 'medium', child: Text('Orta')),
                  DropdownMenuItem(value: 'high', child: Text('Yüksek')),
                ],
                onChanged: (value) =>
                    setState(() => _activityLevel = value ?? 'medium'),
                decoration: const InputDecoration(
                  labelText: 'Aktivite seviyesi',
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.tonal(
                  onPressed: _calculate,
                  child: const Text('Önerilen su hedefini hesapla'),
                ),
              ),
              if (_recommendedGoal != null) ...[
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Senin için önerilen günlük su: ${formatMl(_recommendedGoal!)}',
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'BMI: ${_bmi?.toStringAsFixed(1)} ($_bmiCategory)',
                        ),
                        Text('Yaklaşık ${formatLiters(_recommendedGoal!)} su.'),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: loading ? null : _submit,
                  child: Text(
                    loading ? 'Kayıt oluşturuluyor...' : 'Hesabı oluştur',
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: loading ? null : () => Navigator.of(context).pop(),
                child: const Text('Giriş ekranına dön'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../models/chart_data.dart';
import 'home_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _nameController = TextEditingController();
  final _placeController = TextEditingController();
  DateTime? _date;
  TimeOfDay? _time;

  bool get _canContinue =>
      _nameController.text.trim().isNotEmpty &&
      _date != null &&
      _time != null &&
      _placeController.text.trim().isNotEmpty;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000, 1, 1),
      firstDate: DateTime(1930),
      lastDate: DateTime.now(),
      builder: (context, child) => Theme(data: Theme.of(context), child: child!),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 12, minute: 0),
    );
    if (picked != null) setState(() => _time = picked);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('AI · VEDIC ASTROLOGY', style: textTheme.labelSmall),
              const SizedBox(height: 14),
              Text('Let\'s build your\nkundali.', style: textTheme.displayLarge),
              const SizedBox(height: 10),
              Text(
                'Your exact birth details — date, time, and place — are what make your chart yours instead of a generic forecast.',
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: 36),

              Text('YOUR NAME', style: textTheme.labelSmall),
              const SizedBox(height: 8),
              TextField(
                controller: _nameController,
                style: textTheme.bodyLarge,
                decoration: const InputDecoration(hintText: 'e.g. Aanya Sharma'),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 22),

              Text('DATE OF BIRTH', style: textTheme.labelSmall),
              const SizedBox(height: 8),
              _PickerField(
                icon: Icons.calendar_today_outlined,
                label: _date == null ? 'Select date' : DateFormat('d MMMM yyyy').format(_date!),
                onTap: _pickDate,
              ),
              const SizedBox(height: 22),

              Text('TIME OF BIRTH', style: textTheme.labelSmall),
              const SizedBox(height: 8),
              _PickerField(
                icon: Icons.access_time,
                label: _time == null ? 'Select time' : _time!.format(context),
                onTap: _pickTime,
              ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  'Don\'t know the exact time? An approximate time still works — you can refine it later.',
                  style: textTheme.bodyMedium?.copyWith(fontSize: 12.5),
                ),
              ),
              const SizedBox(height: 22),

              Text('PLACE OF BIRTH', style: textTheme.labelSmall),
              const SizedBox(height: 8),
              TextField(
                controller: _placeController,
                style: textTheme.bodyLarge,
                decoration: const InputDecoration(hintText: 'City, State, Country'),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 40),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _canContinue
                      ? () {
                          final profile = BirthProfile(
                            name: _nameController.text.trim(),
                            date: _date!,
                            time: _time!,
                            place: _placeController.text.trim(),
                          );
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => HomeScreen(profile: profile)),
                          );
                        }
                      : null,
                  child: const Text('Generate my kundali →'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PickerField extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _PickerField({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.midnight2,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.line),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.goldSoft, size: 20),
            const SizedBox(width: 12),
            Text(label, style: Theme.of(context).textTheme.bodyLarge),
          ],
        ),
      ),
    );
  }
}

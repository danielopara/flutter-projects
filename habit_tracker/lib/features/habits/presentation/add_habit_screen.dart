import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:habit_tracker/core/day.dart';
import 'package:habit_tracker/data/providers.dart';
import 'package:habit_tracker/features/habits/domain/habit.dart';
import 'package:habit_tracker/features/habits/domain/habit_frequency.dart';
import 'package:material_ui/material_ui.dart';

enum _Kind { daily, weekdays, timesPerWeek }

const _dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

class AddHabitScreen extends ConsumerStatefulWidget {
  const AddHabitScreen({super.key});

  @override
  ConsumerState<AddHabitScreen> createState() => _AddHabitScreenState();
}

class _AddHabitScreenState extends ConsumerState<AddHabitScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();

  _Kind _kind = _Kind.daily;
  final Set<int> _days = {1, 3, 5};
  int _times = 3;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  String _describeSchedule() => switch (_kind) {
    _Kind.daily => 'every day',
    _Kind.weekdays =>
      'on ${(_days.toList()..sort()).map((d) => _dayNames[d - 1]).join(', ')}',
    _Kind.timesPerWeek => '$_times times a week',
  };

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    if (_kind == _Kind.weekdays && _days.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Pick at least a day')));
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm schedule'),
        content: Text(
          '"${_name.text.trim()}" ${_describeSchedule()}. Is that right?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Change'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _saving = true);

    final frequency = switch (_kind) {
      _Kind.daily => const Daily(),
      _Kind.weekdays => OnWeekdays({..._days}),
      _Kind.timesPerWeek => TimesPerWeek(_times),
    };

    await ref
        .read(habitRepositoryProvider)
        .addHabit(
          Habit(
            id: DateTime.now().microsecondsSinceEpoch.toString(),
            name: _name.text.trim(),
            frequency: frequency,
            createdAt: dateOnly(DateTime.now()),
          ),
        );

    if (!mounted) return;
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Habit')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const .all(16),
          children: [
            TextFormField(
              controller: _name,
              textCapitalization: .sentences,
              decoration: const InputDecoration(
                labelText: 'Habit name',
                hintText: 'e.g Drink water',
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Give it a name' : null,
            ),
            const SizedBox(height: 24),

            Text('How often?', style: Theme.of(context).textTheme.titleMedium),

            const SizedBox(height: 8),
            SegmentedButton<_Kind>(
              segments: const [
                ButtonSegment(value: _Kind.daily, label: Text('Daily')),
                ButtonSegment(value: _Kind.weekdays, label: Text('Days')),
                ButtonSegment(
                  value: _Kind.timesPerWeek,
                  label: Text('X / week'),
                ),
              ],
              selected: {_kind},
              onSelectionChanged: (s) => setState(() => _kind = s.first),
            ),

            const SizedBox(height: 16),

            if (_kind == _Kind.weekdays)
              Wrap(
                spacing: 8,
                children: [
                  for (var d = 1; d <= 7; d++)
                    FilterChip(
                      label: Text(_dayNames[d - 1]),
                      selected: _days.contains(d),
                      onSelected: (on) => setState(() {
                        if (on) {
                          _days.add(d);
                        } else {
                          _days.remove(d);
                        }
                      }),
                    ),
                ],
              ),

            if (_kind == _Kind.timesPerWeek) ...[
              Text('$_times times a week'),
              Slider(
                value: _times.toDouble(),
                min: 1,
                max: 7,
                divisions: 6,
                label: '$_times',
                onChanged: (v) => setState(() {
                  _times = v.round();
                }),
              ),
            ],
            const SizedBox(height: 32),

            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(_saving ? 'Saving...' : 'Save habit'),
            ),
          ],
        ),
      ),
    );
  }
}

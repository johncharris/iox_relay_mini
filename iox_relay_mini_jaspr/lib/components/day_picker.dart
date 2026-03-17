import 'package:jaspr/jaspr.dart';
import 'package:jaspr/dom.dart';

class DayPicker extends StatelessComponent {
  final Set<int> selectedDays;
  final Function(Set<int> days) onSelectionChanged;

  DayPicker({required this.selectedDays, required this.onSelectionChanged});

  @override
  Component build(BuildContext context) {
    // List of days to display (Sunday to Saturday).
    final days = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

    return div(
      classes: ['flex', 'flex-wrap', 'gap-2'].join(' '),
      [
        for (var i = 0; i < 7; i++)
          button(
            classes: [
              'px-2',
              'py-1',
              'rounded',
              selectedDays.contains(i) ? 'bg-blue-500' : 'bg-gray-200',
              selectedDays.contains(i) ? 'text-white' : 'text-gray-800',
            ].join(' '),
            events: {'click': (_) => _toggleDay(i)},
            [
             .text(// isSmallScreen ? days[i].substring(0, 2) :
                  days[i])
            ],
          ),
      ],
    );
  }

  void _toggleDay(int day) {
    final newSelectedDays = Set<int>.from(selectedDays);
    if (newSelectedDays.contains(day)) {
      newSelectedDays.remove(day);
    } else {
      newSelectedDays.add(day);
    }
    onSelectionChanged(newSelectedDays);
  }
}

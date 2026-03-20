import 'package:jaspr/jaspr.dart';
import 'package:jaspr/dom.dart';

class Toast extends StatefulComponent {
  final String message;
  final Duration duration;
  final Function() onClose;

  Toast({
    required this.message,
    this.duration = const Duration(seconds: 3),
    required this.onClose,
  });

  @override
  State<Toast> createState() => _ToastState();
}

class _ToastState extends State<Toast> {
  bool _isVisible = true;

  @override
  void initState() {
    super.initState();
    Future.delayed(component.duration, () {
      if (mounted) {
        setState(() {
          _isVisible = false;
        });
        // Trigger the onClose callback after the toast fades out
        Future.delayed(Duration(milliseconds: 300), () {
          component.onClose();
        });
      }
    });
  }

  @override
  Component build(BuildContext context) {
    if (!_isVisible) {
      return div([]);
    }

    return div(
      classes: [
        'fixed',
        'bottom-4',
        'left-1/2',
        'transform',
        '-translate-x-1/2',
        'bg-gray-800',
        'text-white',
        'px-4',
        'py-2',
        'rounded',
        'shadow-md',
        'transition-opacity',
        'duration-300',
        _isVisible ? 'opacity-100' : 'opacity-0'
      ].join(' '),
      [
       .text(component.message),
        button(
          classes: ['ml-2', 'bg-red-500', 'text-white', 'rounded-full', 'px-2', 'py-1'].join(' '),
          events: {
            'click': (_) => setState(() {
                  _isVisible = false;
                  component.onClose();
                })
          },
          [.text('✕')],
        ),
      ],
    );
  }
}

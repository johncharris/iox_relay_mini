import 'package:iox_relay_mini_client/iox_relay_mini_client.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr/jaspr.dart' as jaspr;
import 'package:jaspr/dom.dart';

class DeleteDialog extends StatelessComponent {
  final RelayRule rule;
  final jaspr.VoidCallback onDelete;
  final jaspr.VoidCallback onCancel;

  DeleteDialog({
    required this.rule,
    required this.onDelete,
    required this.onCancel,
  });

  @override
  Component build(BuildContext context) {
    return div(
      classes: ['fixed', 'inset-0', 'bg-gray-900', 'bg-opacity-50', 'flex', 'justify-center', 'items-center', 'z-50']
          .join(' '),
      [
        div(
          classes: ['bg-white', 'p-6', 'rounded', 'shadow-lg', 'max-w-sm', 'w-full'].join(' '),
          [
            h2(classes: ['text-xl', 'font-bold', 'mb-4'].join(' '), [.text('Delete ${rule.action} ${rule.trigger}?')]),
            p(classes: ['mb-6', 'text-gray-600'].join(' '), [.text('Are you sure you want to delete this rule?')]),
            div(
              classes: ['flex', 'justify-end', 'space-x-2'].join(' '),
              [
                button(
                  classes: ['bg-gray-300', 'text-gray-700', 'px-4', 'py-2', 'rounded'].join(' '),
                  events: {'click': (_) => onCancel()},
                  [.text("Don't Delete")],
                ),
                button(
                  classes: ['bg-red-500', 'text-white', 'px-4', 'py-2', 'rounded'].join(' '),
                  events: {'click': (_) => onDelete()},
                  [.text('Delete')],
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

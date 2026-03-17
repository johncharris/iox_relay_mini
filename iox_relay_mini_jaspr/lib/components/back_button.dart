import 'package:jaspr/jaspr.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr_router/jaspr_router.dart';

class BackButton extends StatelessComponent {
  @override
  Component build(BuildContext context) {
    return button(
        classes: 'text-2xl',
        events: {'click': (_) => Router.of(context).back()},
        [img(src: '/images/back.svg', alt: "Back")]);
  }
}

import 'package:jaspr/jaspr.dart';
import 'package:jaspr/dom.dart';

class Footer extends StatelessComponent {
  @override
  Component build(BuildContext context) {
    return footer(classes: 'bg-white rounded-lg shadow-sm m-4 dark:bg-gray-800', [
      div(
          classes:
              "w-full mx-auto max-w-screen-xl p-4 md:items-center ",
          [
           .text("A Product of "),
            a(
                styles: Styles(color: Color("#017fbd")),
                href: "https://ziatech.net",
                [
                  em(
                    [.text("ZiaTech")],
                  )
                ]),
            br(),
           .text("IOX Relay Mini - Version 2025.03.8"),
            br(),
           .text("Copyright ${DateTime.now().year} ZiaTech"),
          ])
    ]);
  }
}

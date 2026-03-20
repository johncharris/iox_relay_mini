import 'package:jaspr/jaspr.dart';
import 'package:jaspr/dom.dart';

/// A reusable component for displaying relay contact diagrams
/// Shows NC (Normally Closed), C (Common), and NO (Normally Open) contacts
class RelayContactDiagram extends StatelessComponent {
  final bool isEnergized;
  final double? width;
  final double? height;
  final String strokeColor;

  const RelayContactDiagram({
    required this.isEnergized,
    this.width = 80,  // Increased default width from ~58
    this.height = 88, // Increased default height from ~64
    this.strokeColor = '#333333',
    super.key,
  });

  @override
  Component build(BuildContext context) {
    if (isEnergized) {
      // NO State (energized) - NO contact is connected to C
      return RawText('''<svg width="$width" height="$height" viewBox="0 0 57.874374 63.743591">
        <g transform="translate(-78.594835,-190.24438)">
          <rect style="fill:#01589B;stroke:#1e293b;stroke-width:0.5" width="32.900204" height="63.479" x="78.727135" y="190.37668" />
          <path style="fill:none;stroke:$strokeColor;stroke-width:3" d="M 99.956127,200.76826 H 120.96544" />
          <path style="fill:#ef4444;stroke:$strokeColor;stroke-width:3" d="M 99.956127,222.11618 H 120.96544" />
          <path style="fill:#ef4444;stroke:$strokeColor;stroke-width:3" d="M 99.956127,243.46832 H 120.96544" />
          <path style="fill:none;stroke:$strokeColor;stroke-width:3" d="m 99.966743,243.40625 a 10.644684,10.644684 0 0 1 -9.218566,-5.32234 10.644684,10.644684 0 0 1 0,-10.64469 10.644684,10.644684 0 0 1 9.218566,-5.32234" />
          <text style="font-size:12px;fill:#000000;font-family:sans-serif;font-weight:bold" x="123" y="205">NC</text>
          <text style="font-size:12px;fill:#000000;font-family:sans-serif;font-weight:bold" x="125" y="226">C</text>
          <text style="font-size:12px;fill:#000000;font-family:sans-serif;font-weight:bold" x="122" y="247">NO</text>
        </g>
      </svg>''');
    } else {
      // NC State (de-energized) - NC contact is connected to C
      return RawText('''<svg width="$width" height="$height" viewBox="0 0 57.87439 63.743576">
        <g transform="translate(-77.50139,-112.90825)">
          <rect style="fill:#01589B;stroke:#1e293b;stroke-width:0.5" width="32.900204" height="63.479" x="77.633682" y="113.04054" />
          <path style="fill:none;stroke:$strokeColor;stroke-width:3" d="M 98.862669,123.43214 H 119.87199" />
          <path style="fill:none;stroke:$strokeColor;stroke-width:3" d="M 98.862669,144.78005 H 119.87199" />
          <path style="fill:none;stroke:$strokeColor;stroke-width:3" d="M 98.862669,166.13219 H 119.87199" />
          <path style="fill:none;stroke:$strokeColor;stroke-width:3" d="m 99.497169,144.7784 a 10.644684,10.644684 0 0 1 -9.218566,-5.32235 10.644684,10.644684 0 0 1 0,-10.64468 10.644684,10.644684 0 0 1 9.218566,-5.32234" />
          <text style="font-size:12px;fill:#000000;font-family:sans-serif;font-weight:bold" x="122" y="127">NC</text>
          <text style="font-size:12px;fill:#000000;font-family:sans-serif;font-weight:bold" x="125" y="149">C</text>
          <text style="font-size:12px;fill:#000000;font-family:sans-serif;font-weight:bold" x="121" y="170">NO</text>
        </g>
      </svg>''');
    }
  }
}

/// A static version that shows both states side by side for demonstration
class RelayContactDiagramDemo extends StatelessComponent {
  final double? width;
  final double? height;

  const RelayContactDiagramDemo({
    this.width = 80,
    this.height = 88,
    super.key,
  });

  @override
  Component build(BuildContext context) {
    return div(classes: 'flex items-center justify-center space-x-4', [
      // NC State
      div(classes: 'text-center', [
        RelayContactDiagram(
          isEnergized: false,
          width: width,
          height: height,
          strokeColor: '#333333',  // Dark gray for visibility
        ),
        p(classes: 'text-xs text-gray-500 mt-2', [
         .text('NC (Disconnected)')
        ]),
      ]),
      // Arrow
      div(classes: 'text-2xl text-gray-400', [
       .text('→')
      ]),
      // NO State - slightly faded
      div(classes: 'text-center opacity-30', [
        RelayContactDiagram(
          isEnergized: true,
          width: width,
          height: height,
          strokeColor: '#333333',  // Dark gray for visibility
        ),
        p(classes: 'text-xs text-gray-500 mt-2', [
         .text('NO (Connected)')
        ]),
      ]),
    ]);
  }
}

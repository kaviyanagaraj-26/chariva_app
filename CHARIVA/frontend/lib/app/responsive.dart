import 'package:material_ui/material_ui.dart';

enum CharivaBreakpoint { compact, medium, expanded }

extension ResponsiveContext on BuildContext {
  CharivaBreakpoint get breakpoint {
    final width = MediaQuery.sizeOf(this).width;
    if (width >= 900) return CharivaBreakpoint.expanded;
    if (width >= 600) return CharivaBreakpoint.medium;
    return CharivaBreakpoint.compact;
  }

  int get characterGridColumns {
    switch (breakpoint) {
      case CharivaBreakpoint.expanded:
        return 4;
      case CharivaBreakpoint.medium:
        return 3;
      case CharivaBreakpoint.compact:
        return 2;
    }
  }

  double get contentMaxWidth {
    switch (breakpoint) {
      case CharivaBreakpoint.expanded:
        return 1200;
      case CharivaBreakpoint.medium:
        return 900;
      case CharivaBreakpoint.compact:
        return double.infinity;
    }
  }
}

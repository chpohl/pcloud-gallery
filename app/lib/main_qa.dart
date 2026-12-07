import 'package:flutter/widgets.dart';

import 'app.dart';

/// The start file of the test build. Whatever only the test build may hold is
/// reached from here and nowhere else, and has its marker in
/// tool/test-only-markers.txt. The key below is the first such marker:
/// tool/check-release-build must fail on it when run on the test build's app
/// file, which shows that the check finds Dart text of the test build.
void main() => runApp(
  const KeyedSubtree(key: ValueKey('cumuvue-test-build'), child: CumuvueApp()),
);

import 'package:flutter/widgets.dart';

import 'app.dart';

/// The start file of the test build. Whatever only the test build may hold is
/// reached from here and nowhere else, and has its marker in
/// tool/test-only-markers.txt. The key below is the first such marker: it
/// proves that tool/check-release-build sees Dart code of the test build.
void main() => runApp(
  const KeyedSubtree(key: ValueKey('cumuvue-test-build'), child: CumuvueApp()),
);

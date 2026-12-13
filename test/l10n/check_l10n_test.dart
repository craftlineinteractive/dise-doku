import 'package:flutter_test/flutter_test.dart';

import '../../tool/check_l10n.dart';

void main() {
  test('no hard-coded user-visible English and matching ARB files', () {
    final problems = checkL10n();

    expect(problems, isEmpty, reason: problems.join('\n'));
  });
}

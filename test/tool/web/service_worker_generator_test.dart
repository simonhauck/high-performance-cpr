// Flutter compiles every file under test/ for `--platform chrome`, but its
// web runner only serves files under test/, so it cannot load the generator
// from tool/. The tests therefore live in a library that only the VM imports.
@TestOn('vm')
library;

import 'package:flutter_test/flutter_test.dart';

import 'service_worker_generator_cases.dart'
    if (dart.library.js_interop) '../../support/no_tests.dart';

void main() => defineTests();

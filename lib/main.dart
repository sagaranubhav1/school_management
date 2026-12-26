import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/router/url_strategy_stub.dart'
    if (dart.library.html) 'core/router/url_strategy_web.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  configureUrlStrategy();
  runApp(const ProviderScope(child: AtriumApp()));
}

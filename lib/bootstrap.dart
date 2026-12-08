import 'package:flutter/widgets.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqlite3_flutter_libs/sqlite3_flutter_libs.dart';

Future<SharedPreferences> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Required on some older Android versions for Drift/sqlite3.
  await applyWorkaroundToOpenSqlite3OnOldAndroidVersions();
  await initializeDateFormatting('id');

  return SharedPreferences.getInstance();
}

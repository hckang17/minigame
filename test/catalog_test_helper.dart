import 'package:flutter_test/flutter_test.dart';
import 'package:mygame/services/catalog_service.dart';

Future<void> loadTestCatalogs() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await CatalogService.initialize(force: true);
}

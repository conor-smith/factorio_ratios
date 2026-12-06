import 'dart:convert';
import 'dart:io';

import 'package:factorio_ratios/factorio/data_dump/data_dump.dart';
import 'package:factorio_ratios/factorio/prototypes/prototypes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logging/logging.dart';

Logger _logger = Logger('PrototypeTest');

void main() {
  Logger.root.onRecord.listen(
    (event) => print(
      '${event.level.name}: ${event.time}: ${event.loggerName}: ${event.message}',
    ),
  );

  test(
    'Test prototype database successfully builds all items and relationships',
    () async {
      File jsonFile = File('test_resources/data-raw-dump.json');
      String jsonString = await jsonFile.readAsString();
      Map rawJson = jsonDecode(jsonString);

      var dataDump = DataDump.fromJson(rawJson);
      var database = Database(dataDump);

      expect(database, anything);
    },
  );
}

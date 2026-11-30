import 'dart:convert';
import 'dart:io';

import 'package:factorio_ratios/factorio/data_dump/data_dump.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logging/logging.dart';

Logger _logger = Logger('DataDumpTest');

void main() {
  Logger.root.onRecord.listen(
    (event) => print(
      '${event.level.name}: ${event.time}: ${event.loggerName}: ${event.message}',
    ),
  );

  test('Test JSON decoding against space age 2.1 raw data', () async {
    File jsonFile = File('test_resources/data-raw-dump.json');
    String jsonString = await jsonFile.readAsString();
    Map rawJson = jsonDecode(jsonString);

    var dataDump = DataDump.fromJson(rawJson);

    expect(dataDump, isNotNull);

    expect(dataDump.craftingMachines, isNotEmpty);
    expect(dataDump.belts, isNotEmpty);
    expect(dataDump.fluids, isNotEmpty);
    expect(dataDump.groups, isNotEmpty);
    expect(dataDump.items, isNotEmpty);
    expect(dataDump.miningDrills, isNotEmpty);
    expect(dataDump.offshorePumps, isNotEmpty);
    expect(dataDump.pumps, isNotEmpty);
    expect(dataDump.qualities, isNotEmpty);
    expect(dataDump.recipes, isNotEmpty);
    expect(dataDump.resources, isNotEmpty);
    expect(dataDump.subgroups, isNotEmpty);
    expect(dataDump.surfaces, isNotEmpty);
    expect(dataDump.cargoWagons, isNotEmpty);
    expect(dataDump.fluidWagons, isNotEmpty);
  });
}

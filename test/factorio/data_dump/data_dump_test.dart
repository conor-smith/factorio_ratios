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

    var dataDumpJsonWithNulls = dataDump.toJsonWithNulls();
    var allJsonObjects = dataDump.allJsonObjects;

    Map<String, Map<String, PrototypeJson>> nonJsonMap = {};

    for (var jsonObject in allJsonObjects) {
      nonJsonMap.update(
        jsonObject.type,
        (typeMap) => typeMap..[jsonObject.name] = jsonObject,
        ifAbsent: () => {jsonObject.name: jsonObject},
      );
    }

    nonJsonMap.forEach((typeName, typeMap) {
      var jsonTypeMap = dataDumpJsonWithNulls[typeName];

      expect(
        jsonTypeMap,
        isNotNull,
        reason: 'datadump json is missing type $typeName',
      );
      expect(
        jsonTypeMap,
        isA<Map>(),
        reason: 'datadump json type $typeName is not a map',
      );
      expect(
        jsonTypeMap,
        hasLength(typeMap.length),
        reason: 'datadump json type $typeName has mismatched size',
      );
    });

    matchJson(const [], dataDumpJsonWithNulls, rawJson);
  });
}

void matchJson(List<String> path, dynamic newJson, dynamic oldJson) {
  String pathString = 'Mismatch occurred at ${path.join('.')}';

  if (newJson == null) {
    if (oldJson is Map || oldJson is List) {
      expect(oldJson, isEmpty, reason: pathString);
    } else {
      expect(oldJson, isNull, reason: pathString);
    }
  } else {
    expect(oldJson, isNotNull, reason: pathString);
  }

  if (newJson is Map) {
    // Specific exceptions made for colour and vector
    oldJson = switch (path.lastOrNull) {
      'tint' => {
        'r': newJson['r'],
        'g': newJson['g'],
        'b': newJson['b'],
        'a': newJson['a'],
      },
      'shift' => {'x': newJson['x'], 'y': newJson['y']},
      _ => oldJson,
    };

    expect(oldJson, isA<Map>(), reason: pathString);

    newJson.forEach((key, value) {
      matchJson([...path, key.toString()], value, oldJson[key]);
    });
  } else if (newJson is List) {
    // The factorio API sometimes accepts single values in place of lists containing a single item
    if (newJson.length == 1 && oldJson is! List) {
      oldJson = [oldJson];
    }

    expect(oldJson, isA<List>(), reason: pathString);

    for (var i = 0; i < newJson.length; i++) {
      matchJson([...path, i.toString()], newJson[i], oldJson[i]);
    }
  } else if (newJson is String || newJson is num) {
    expect(oldJson, equals(newJson), reason: pathString);
  }
}

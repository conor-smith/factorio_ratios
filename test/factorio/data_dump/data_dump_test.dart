import 'dart:convert';
import 'dart:io';

import 'package:factorio_ratios/factorio/data_dump/data_dump.dart';
import 'package:factorio_ratios/factorio/factorio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logging/logging.dart';

Logger _logger = Logger('Test');

void main() {
  Logger.root.onRecord.listen(
    (event) => print(
      '${event.level.name}: ${event.time}: ${event.loggerName}: ${event.message}',
    ),
  );

  test('Test JSON decoding against space age raw data', () async {
    File jsonFile = File('test_resources/data-raw-dump.json');
    String rawJson = await jsonFile.readAsString();
    Map json = jsonDecode(rawJson);

    var dataDump = Database.fromJson(json);

    expect(dataDump, anything);

    dataDump.solidItems.forEach((name, item) {
      try {
        item
          ..subgroup
          ..placeAsCraftingMachine
          ..burntResult
          ..spoilResult
          ..spoilQualityMin
          ..spoilQualityMax
          ..rocketLaunchProducts
          ..producedByBurning
          ..producedBySpoiling
          ..consumedByCrafting
          ..producedByCrafting;
      } catch (e, st) {
        throw FactorioException.withCause(
          'Encountered error when determining relationships for item $name',
          e,
          st,
        );
      }
    });

    dataDump.fluids.forEach((name, fluid) {
      try {
        fluid
          ..subgroup
          ..producedByFueling
          ..producedBySpending
          ..producedByCrafting
          ..consumedByCrafting
          ..spentFluid;
      } catch (e, st) {
        throw FactorioException.withCause(
          'Encountered error when determining relationships for fluid $name',
          e,
          st,
        );
      }
    });

    dataDump.recipes.forEach((name, recipe) {
      try {
        recipe
          ..subgroup
          ..ingredients
          ..results
          ..craftingMachines
          ..mainProduct;
      } catch (e, st) {
        throw FactorioException.withCause(
          'Encountered error when determining relationships for recipe $name',
          e,
          st,
        );
      }
    });

    dataDump.craftingMachines.forEach((name, machine) {
      try {
        machine
          ..subgroup
          ..placeableItem
          ..recipes
          ..craftingSpeedQualityMultiplier
          ..moduleSlotsQualityBonus
          ..energyUsageQualityMultiplier
          ..burnerEnergySourceFuels
          ..fluidEnergySourceFilter
          ..fluidEnergySourceSpentFluid;
      } catch (e, st) {
        throw FactorioException.withCause(
          'Encountered error when determining relationships for machine $name',
          e,
          st,
        );
      }
    });

    dataDump.groups.forEach((name, group) {
      try {
        group.subgroups;
      } catch (e, st) {
        throw FactorioException.withCause(
          'Encountered error when determining relationships for group $name',
          e,
          st,
        );
      }
    });

    dataDump.subgroups.forEach((name, subgroup) {
      try {
        subgroup
          ..items
          ..group
          ..recipes
          ..craftingMachines;
      } catch (e, st) {
        throw FactorioException.withCause(
          'Encountered error when determining relationships for subgroup $name',
          e,
          st,
        );
      }
    });

    dataDump.qualities.forEach((name, qualities) {
      try {
        qualities
          ..next
          ..previous;
      } catch (e, st) {
        throw FactorioException.withCause(
          'Encountered error when determining relationships for quality $name',
          e,
          st,
        );
      }
    });
  });
}

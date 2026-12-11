import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:study_materials_catalog/core/config/app_config.dart';

Map<String, dynamic> _read(String name) =>
    jsonDecode(File('config/$name.json').readAsStringSync())
        as Map<String, dynamic>;

void _expectMatches(Map<String, dynamic> json, AppConfig config) {
  expect(json['APP_ENV'], config.environment.name);
  expect(json['APP_NAME'], config.appName);
  expect(json['VERBOSE_LOGGING'], config.verboseLogging);
  expect(json['ANALYTICS_ENABLED'], config.analyticsEnabled);
}

void main() {
  test('config files describe the dev and prod environments', () {
    _expectMatches(_read('dev'), AppConfig.dev);
    _expectMatches(_read('prod'), AppConfig.prod);
    expect(_read('dev').keys, _read('prod').keys);
  });

  test('environments differ in name, logging and analytics', () {
    expect(AppConfig.dev.isDev, isTrue);
    expect(AppConfig.prod.isDev, isFalse);
    expect(AppConfig.dev.appName, isNot(AppConfig.prod.appName));
    expect(AppConfig.dev.analyticsEnabled, isFalse);
    expect(AppConfig.prod.analyticsEnabled, isTrue);
  });

  test('without a config file the app runs as dev', () {
    final config = AppConfig.fromEnvironment();
    expect(config.environment, AppEnvironment.dev);
    expect(config.appName, AppConfig.dev.appName);
    expect(config.verboseLogging, isTrue);
    expect(config.analyticsEnabled, isFalse);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playz/app/playz_app.dart';

void main() {
  runApp(const ProviderScope(child: PlayZApp()));
}

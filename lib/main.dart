import 'package:flutter/material.dart';

import 'package:recipie_explorer_app/screens/main_tabs.dart';
import 'package:recipie_explorer_app/utilities/constants.dart';

void main() {
  runApp(const RecipeExplorerApp());
}

/// Starts the app with its shared name and colour theme.
class RecipeExplorerApp extends StatelessWidget {
  const RecipeExplorerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: kAppName,
      theme: ThemeData(colorSchemeSeed: kAppColor, useMaterial3: true),
      home: const MainTabs(),
    );
  }
}

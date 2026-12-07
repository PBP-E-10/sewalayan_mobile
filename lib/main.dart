import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/api_client.dart';
import 'core/config.dart';
import 'core/theme.dart';

void main() {
  runApp(SewalayanApp(apiClient: ApiClient()));
}

class SewalayanApp extends StatelessWidget {
  const SewalayanApp({
    required this.apiClient,
    super.key,
  });

  final ApiClient apiClient;

  @override
  Widget build(BuildContext context) {
    return Provider<ApiClient>.value(
      value: apiClient,
      child: MaterialApp(
        title: appName,
        debugShowCheckedModeBanner: false,
        theme: buildSewalayanTheme(),
        home: const Scaffold(
          body: Center(
            child: Text(appName),
          ),
        ),
      ),
    );
  }
}
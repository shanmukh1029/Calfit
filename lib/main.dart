import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:calfit/core/deep_link_handler.dart';
import 'package:calfit/core/mongodb_config.dart';
import 'package:calfit/app/app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize MongoDB connection
  await MongoDBConfig.initialize();
  
  // Initialize deep link handling
  await DeepLinkHandler.initialize();
  
  runApp(const ProviderScope(child: CalFitApp()));
}

// Full-featured CalFit app is now imported from app/app.dart
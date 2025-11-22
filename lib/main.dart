import 'package:flutter/material.dart';
import 'package:scan_camera/repository/album_repository.dart';
import 'package:scan_camera/screens/album_screen.dart';
import 'package:scan_camera/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AlbumRepository.instance.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Camera Scan',
      debugShowCheckedModeBanner: false,
      theme: appTheme(),
      home: const HomeScreen(title: 'Camera Scan'),
    );
  }
}

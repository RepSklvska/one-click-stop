import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:installed_apps/app_info.dart';
import 'package:installed_apps/installed_apps.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        useMaterial3: false,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue, brightness: Brightness.light),
      ),
      home: const MyHomePage(title: 'One Click Stop'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  @override
  void initState() {
    super.initState();
    _getAppList();
  }

  List<AppInfo> _apps = [];

  void _getAppList() async {
    List<AppInfo> apps = await InstalledApps.getInstalledApps(excludeSystemApps: true, excludeNonLaunchableApps: true, withIcon: false);
    setState(() {
      _apps = apps;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: Theme.of(context).colorScheme.inversePrimary, title: Text(widget.title)),
      body: Center(
        child: ListView(
          children: _apps
              .map(
                (app) => Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(width: 1, color: Colors.black12)),
                  ),
                  child: Row(
                    children: [
                      Padding(
                        padding: EdgeInsetsGeometry.directional(end: 8),
                        child: true ? Icon(Icons.flag_circle) : Image.memory(Uint8List.fromList(app.icon!)),
                      ),
                      Expanded(
                        child: Text(app.name, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.normal)),
                      ),
                      InkWell(
                        onTap: () async {
                          final Uri uri = Uri.parse('package:${app.packageName}');
                          if (await canLaunchUrl(uri)) {
                            await launchUrl(uri);
                          }
                        },
                        child: Icon(Icons.check_box_outlined),
                      ),
                    ],
                  ),
                ),
              )
              .toList(),
        ),
      ),
      floatingActionButton: FloatingActionButton(onPressed: _getAppList, tooltip: 'Increment', child: const Icon(Icons.add)),
    );
  }
}

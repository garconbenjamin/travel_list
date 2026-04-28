import 'package:flutter/material.dart';
import 'package:travel_list/src/core/network/dio_client.dart';

import 'src/app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  DioClient.instance.initialize(lang: 'zh-tw');

  runApp(const MyApp());
}

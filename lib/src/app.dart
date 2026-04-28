import 'package:flutter/material.dart';

import 'feature/item_details_view.dart';
import 'feature/item_list_view.dart';

/// The Widget that configures your application.
class MyApp extends StatelessWidget {
  const MyApp({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
        // Providing a restorationScopeId allows the Navigator built by the
        // MaterialApp to restore the navigation stack when a user leaves and
        // returns to the app after it has been killed while running in the
        // background.
        restorationScopeId: 'app',
        theme: ThemeData(),
        darkTheme: ThemeData.dark(),
        onGenerateRoute: (RouteSettings routeSettings) {
          return MaterialPageRoute<void>(
            settings: routeSettings,
            builder: (BuildContext context) {
              switch (routeSettings.name) {
                case SampleItemDetailsView.routeName:
                  return SampleItemDetailsView(
                    args: routeSettings.arguments as MediaPlayerArgs,
                  );
                case SampleItemListView.routeName:
                default:
                  return const SampleItemListView();
              }
            },
          );
        });
  }
}

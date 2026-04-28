import 'package:flutter/material.dart';

import 'feature/player_view.dart';
import 'feature/item_list_view.dart';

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
                case PlayerView.routeName:
                  return PlayerView(
                    args: routeSettings.arguments as MediaPlayerArgs,
                  );
                case MediaItemListView.routeName:
                default:
                  return const MediaItemListView();
              }
            },
          );
        });
  }
}

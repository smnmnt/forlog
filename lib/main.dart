import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      themeMode: ThemeMode.dark,
      theme: ThemeData(
        useMaterial3: true,
        textTheme: TextTheme(
          headlineLarge: TextStyle(
            fontFamily: "Raleway",
            fontStyle: FontStyle.italic
          ),
          headlineMedium: TextStyle(
            fontFamily: "Raleway"
          )
        ),
      ),
      darkTheme: ThemeData.dark(useMaterial3: true),
      debugShowCheckedModeBanner: false,
      home: MyWidget(),
    );
  }
}

class MyWidget extends StatelessWidget {
  const MyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text("Орхолог",style: theme.textTheme.headlineLarge),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsetsGeometry.directional(bottom: 20, start: 10, end: 10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    'Content begins here!',
                    style: theme.textTheme.headlineMedium,
                  ),
                ],
              ),
              OverflowBar(
                alignment: MainAxisAlignment.spaceAround,
                children: [
                  IconButton(
                    onPressed: (){},
                    icon: Icon(Icons.list_alt_rounded, size: 40,),
                  ),
                  IconButton(
                    onPressed: (){},
                    icon: Icon(Icons.home_rounded, size: 40,),
                  ),
                  IconButton(
                    onPressed: (){},
                    icon: Icon(Icons.add_box_rounded, size: 40,),
                  ),
                  IconButton(
                    onPressed: (){},
                    icon: Icon(Icons.water_drop_rounded, size: 40,),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}
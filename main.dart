import 'package:flutter/material.dart';
import 'routes_data.dart';
import 'location_input_field.dart';

void main() {
  runApp(RehlaApp());
}

class RehlaApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'REHLA',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: Color(0xFF16A34A),
        scaffoldBackgroundColor: Colors.transparent,
      ),
      home: LoadingScreen(),
    );
  }
}

// ------------------ Loading Screen ------------------
class LoadingScreen extends StatefulWidget {
  @override
  _LoadingScreenState createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen> {
  @override
  void initState() {
    super.initState();
    // Simulate loading for 3 seconds
    Future.delayed(Duration(seconds: 3), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => RehlaHome()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF16A34A), Color(0xFF011F4B)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Image.asset('assets/logo.png', width: 600, height: 600),
        ),
      ),
    );
  }
}

//------------------------------------------------------
// ------------------ Main App Screen ------------------
class RehlaHome extends StatefulWidget {
  @override
  _RehlaHomeState createState() => _RehlaHomeState();
}

class _RehlaHomeState extends State<RehlaHome> {
  final TextEditingController startController = TextEditingController();
  final TextEditingController destController = TextEditingController();

  //--------------------------------------------------
  // ------------------ Route logic ------------------

  Widget buildSuggestionsBox(
    List<String> suggestions,
    Function(String) onTapSuggestion,
  ) {
    if (suggestions.isEmpty) return SizedBox.shrink();

    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(top: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white, width: 1.5),
      ),
      child: Column(
        children: suggestions.map((suggestion) {
          return Column(
            children: [
              ListTile(
                leading: Icon(Icons.location_on_outlined, color: Colors.white),
                title: Text(
                  suggestion,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                onTap: () => onTapSuggestion(suggestion),
              ),
              if (suggestion != suggestions.last)
                Divider(color: Colors.white.withOpacity(0.2), height: 1),
            ],
          );
        }).toList(),
      ),
    );
  }

  void updateStartSuggestions(String value) {
    setState(() {
      if (value.trim().isEmpty) {
        startSuggestions = [];
      } else {
        startSuggestions = allLocations
            .where(
              (location) =>
                  location.toLowerCase().contains(value.toLowerCase()),
            )
            .toList();
      }
    });
  }

  void updateDestSuggestions(String value) {
    setState(() {
      if (value.trim().isEmpty) {
        destSuggestions = [];
      } else {
        destSuggestions = allLocations
            .where(
              (location) =>
                  location.toLowerCase().contains(value.toLowerCase()),
            )
            .toList();
      }
    });
  }

  void selectStartSuggestion(String value) {
    setState(() {
      startController.text = value;
      startSuggestions = [];
    });
  }

  void selectDestSuggestion(String value) {
    setState(() {
      destController.text = value;
      destSuggestions = [];
    });
  }

  @override
  void initState() {
    super.initState();
    loadLocations();
  }

  String resultText = '';
  String priceText = '';
  List<String> allLocations = [];
  List<String> startSuggestions = [];
  List<String> destSuggestions = [];

  void loadLocations() {
    final Set<String> locations = {};

    for (final key in routes.keys) {
      final parts = key.split('-');
      if (parts.length == 2) {
        locations.add(parts[0]);
        locations.add(parts[1]);
      }
    }

    allLocations = locations.toList()..sort();
  }

  void findRoute() {
    String start = startController.text.trim().toLowerCase();
    String dest = destController.text.trim().toLowerCase();

    if (start.isEmpty && dest.isEmpty) {
      setState(() {
        resultText = 'Please enter both start location and destination.';
      });
      return;
    }

    if (start.isEmpty) {
      setState(() {
        resultText = 'Please enter the start location.';
      });
      return;
    }

    if (dest.isEmpty) {
      setState(() {
        resultText = 'Please enter the destination.';
      });
      return;
    }

    String routeKey = '$start-$dest';

    setState(() {
      if (routes.containsKey(routeKey)) {
        resultText = routes[routeKey]!['route']!;
        priceText = routes[routeKey]!['price']!;
      } else {
        resultText = 'Route not available yet.';
        priceText = '';
      }
    });
  }

  //-----------------------------------------
  // ------------------ UI ------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 40),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF16A34A), Color(0xFF011F4B)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            SizedBox(height: 10),
            Text(
              'REHLA',
              style: TextStyle(
                fontSize: 36,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),

            SizedBox(height: 20),

            LocationInputField(
              label: 'From',
              hintText: 'Enter start location',
              icon: Icons.location_on_outlined,
              controller: startController,
              onChanged: updateStartSuggestions,
            ),
            buildSuggestionsBox(startSuggestions, selectStartSuggestion),
            SizedBox(height: 20),
            LocationInputField(
              label: 'To',
              hintText: 'Enter destination',
              icon: Icons.flag_outlined,
              controller: destController,
              onChanged: updateDestSuggestions,
            ),
            buildSuggestionsBox(destSuggestions, selectDestSuggestion),

            SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: findRoute,
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 18),
                  backgroundColor: Colors.white.withOpacity(0.12),
                  shadowColor: Colors.transparent,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: Colors.white, width: 1.5),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.directions, color: Colors.white, size: 22),
                    SizedBox(width: 10),
                    Text(
                      'Find Route',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 40),

            if (resultText.isNotEmpty)
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Route',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 12),
                            Divider(
                              color: Colors.white.withOpacity(0.5),
                              thickness: 1,
                            ),
                            SizedBox(height: 12),
                            Text(
                              resultText,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 20),
                      if (priceText.isNotEmpty)
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Expected Price',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 12),
                              Divider(
                                color: Colors.white.withOpacity(0.5),
                                thickness: 1,
                              ),
                              SizedBox(height: 12),
                              Text(
                                priceText,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

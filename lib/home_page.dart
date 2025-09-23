import 'package:flutter/material.dart';
import 'package:pamana_quezon/monitoring_page.dart';
import 'package:pamana_quezon/recents_page.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: MainPage(),
    );
  }
}

/// ✅ Main Page with Bottom Navigation
class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _selectedIndex = 0;

  final List<Widget> _pages = const [HomePage(), RecentsPage()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        selectedItemColor: const Color.fromARGB(255, 110, 7, 7),
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: "Recents"),
        ],
      ),
    );
  }
}

/// ✅ Your HomePage (unchanged except no Scaffold wrapping needed in MainPage)
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // Lists
  final List<String> galleryList = [
    "NATIONAL ETHNOGRAPHIC",
    "ARCHAELOGICAL COLLECTION",
    "BOTANICAL COLLECTION",
    "ZOOLOGICAL COLLECTION",
    "GEOLOGICAL COLLECTION",
    "EXHIBTION SYSTEMS",
    "EXHIBTION COLLATERALS",
    "EQUIPMENT UNITS AND FIXTURES",
  ];

  final List<String> repositoryList = [
    "REPOSITORY MONITORING CHECKLIST",
    "ARCHEOLOGICAL SPECIMEN INVENTORY RECORD",
  ];

  // Monitoring data
  final Map<String, List<String>> monitoringData = {
    "NATIONAL ETHNOGRAPHIC": [
      "Inspections",
      "Inventoried",
      "Assessed condition",
      "Brushed-off surface dust",
      "Cotton swabbed molds",
      "Pulled-out for conservation",
      "Transferred to another gallery or repository",
      "Placed / replaced support such as mylar sheet, bolster, acrylic, etc.",
    ],
    "ARCHAELOGICAL COLLECTION": [
      "Inspections",
      "Brushed-off surface dust",
      "Inventoried",
      "Assessed condition",
      "Pulled-out for conservation",
      "Transferred to another gallery or repository",
    ],
    "BOTANICAL COLLECTION": [
      "Inspections",
      "Brushed-off surface dust",
      "Inventoried",
      "Assessed condition",
      "Pulled-out for conservation",
      "Transferred to another gallery or repository",
    ],
    "ZOOLOGICAL COLLECTION": [
      "Inspections",
      "Brushed-off surface dust",
      "Inventoried",
      "Assessed condition",
      "Pulled-out for conservation",
      "Transferred to another gallery or repository",
    ],
    "GEOLOGICAL COLLECTION": [
      "Inspections",
      "Brushed-off surface dust",
      "Inventoried",
      "Assessed condition",
      "Pulled-out for conservation",
      "Transferred to another gallery or repository",
    ],
    "EXHIBTION SYSTEMS": [
      "Inspections",
      "Brushed-off surface dust",
      "Vacuumed accumulated dust and insects inside the cases and diffusers",
      "Wiped glass panels with glass cleaner and microfiber cloth",
      "Placed / replaced silica gel",
      "Repainted vitrine / pedestal / panel",
      "Replaced damaged glass panel",
    ],
    "EXHIBTION COLLATERALS": [
      "Inspections",
      "Pulled-out for reprinting",
      "Reprinted text, map, photo, caption, reminder",
      "Mounted text, map, photo, caption, reminder on sintra or foam board",
      "Installed mounted text, map, photo, caption, reminder",
    ],
    "EQUIPMENT UNITS AND FIXTURES": ["Inspections"],
    "REPOSITORY MONITORING CHECKLIST": [
      "Entry and exit (doors and windows) are secured",
      "Lighting adequate and operational",
      "Walkways/floor areas are clean and clear of mess, obstructions and trip hazards",
      "Wall surfaces are clean and in good condition – no leaks",
      "Ventilation is adequate and temperature is comfortable",
      "Area is free from odors",
      "Cabinets, drawers, racks, crates, etc. are clean",
      "Tables are clean and organized",
      "No pest/s found (e.g., termite, cockroaches)",
      "Vaults are in good condition (w/batteries)",
      "Equipment in place and functional",
    ],
    "ARCHEOLOGICAL SPECIMEN INVENTORY RECORD": [],
  };

  final Color galleryColor = const Color.fromARGB(255, 110, 7, 7);

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: Row(
          children: [
            CircleAvatar(
              backgroundImage: const AssetImage('assets/icons/logo.jpg'),
              radius: 20,
            ),
            const SizedBox(width: 10),
            const Text(
              "PAMANA-Tabon",
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),

          // Sliding Cards
          SizedBox(
            height: 180,
            child: PageView(
              controller: _pageController,
              onPageChanged: (index) {
                setState(() {
                  _currentPage = index;
                });
              },
              children: [
                _buildCard(
                  title: "Gallery",
                  imagePath: "assets/icons/gallery_icon.png",
                  backgroundColor: galleryColor,
                ),
                _buildCard(
                  title: "Repository",
                  imagePath: "assets/icons/repository_icon.png",
                  backgroundColor: galleryColor,
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Smooth Page Indicator
          SmoothPageIndicator(
            controller: _pageController,
            count: 2,
            effect: const WormEffect(
              dotHeight: 10,
              dotWidth: 10,
              activeDotColor: Colors.black,
            ),
          ),

          const SizedBox(height: 20),

          // Grid List
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, // 2 items per row
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.2,
              ),
              itemCount: _currentPage == 0
                  ? galleryList.length
                  : repositoryList.length,
              itemBuilder: (context, index) {
                final title = _currentPage == 0
                    ? galleryList[index]
                    : repositoryList[index];
                return GestureDetector(
                  onTap: () {
                    final data = monitoringData[title] ?? [];
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            MonitoringPage(title: title, items: data),
                      ),
                    );
                  },
                  child: _buildGridItem(title),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard({
    required String title,
    required String imagePath,
    required Color backgroundColor,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 4)),
        ],
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(imagePath, height: 70, width: 70, color: Colors.white),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGridItem(String title) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color.fromARGB(255, 110, 7, 7),
          width: 1.5,
        ),
        // boxShadow: const [
        //   BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
        // ],
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

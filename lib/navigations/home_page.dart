import 'package:flutter/material.dart';
import 'package:pamana_quezon/monitoring_page.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final Map<String, bool> _completedCategories = {};
  final List<Map<String, String>> galleryItems = [
    {
      "title": "NATIONAL ETHNOGRAPHIC",
      "icon": "assets/icons/gallery_icons/ethnographic.png",
      "desc": "Preserves cultural and heritage artifacts.",
    },
    {
      "title": "ARCHAEOLOGICAL COLLECTION",
      "icon": "assets/icons/gallery_icons/archaeology.png",
      "desc": "Ancient objects and excavation finds.",
    },
    {
      "title": "BOTANICAL COLLECTION",
      "icon": "assets/icons/gallery_icons/botanical.png",
      "desc": "Ancient objects and excavation finds.",
    },
    {
      "title": "ZOOLOGICAL COLLECTION",
      "icon": "assets/icons/gallery_icons/zoological.png",
      "desc": "Ancient objects and excavation finds.",
    },
    {
      "title": "GEOLOGICAL COLLECTION",
      "icon": "assets/icons/gallery_icons/geology.png",
      "desc": "Ancient objects and excavation finds.",
    },
    {
      "title": "EXHIBITION SYSTEMS",
      "icon": "assets/icons/gallery_icons/exhibition sys.png",
      "desc": "Ancient objects and excavation finds.",
    },
    {
      "title": "EXHIBITION COLLATERALS",
      "icon": "assets/icons/gallery_icons/exhibition colla.png",
      "desc": "Ancient objects and excavation finds.",
    },
    {
      "title": "EQUIPMENT UNITS AND FIXTURES",
      "icon": "assets/icons/gallery_icons/equipment.png",
      "desc": "Ancient objects and excavation finds.",
    },
  ];
  final List<Map<String, String>> repositoryList = [
    {
      "title": "REPOSITORY MONITORING CHECKLIST",
      "icon": "assets/icons/repository_icons/checklist.png",
      "desc": "Checklist for secure storage.",
    },
    {
      "title": "ARCHEOLOGICAL SPECIMEN INVENTORY RECORD",
      "icon": "assets/icons/repository_icons/record.png",
      "desc": "Inventory of specimen",
    },
    {
      "title": "REPOSITORY DATA LOGGER",
      "icon": "assets/icons/repository_icons/logger.png",
      "desc": "Logging data temperatures",
    },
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
    "ARCHAEOLOGICAL COLLECTION": [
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
    "EXHIBITION SYSTEMS": [
      "Inspections",
      "Brushed-off surface dust",
      "Vacuumed accumulated dust and insects inside the cases and diffusers",
      "Wiped glass panels with glass cleaner and microfiber cloth",
      "Placed / replaced silica gel",
      "Repainted vitrine / pedestal / panel",
      "Replaced damaged glass panel",
    ],
    "EXHIBITION COLLATERALS": [
      "Inspections",
      "Pulled-out for reprinting",
      "Reprinted text, map, photo, caption, reminder",
      "Mounted text, map, photo, caption, reminder on sintra or foam board",
      "Installed mounted text, map, photo, caption, reminder",
    ],
    "EQUIPMENT UNITS AND FIXTURES": [
      "Dehumidifier (9) ",
      "Data Logger (4) ",
      "Sharp TV AQUOS, 45 (1)",
      "USB 16gb (1)",
      "Cooler (2)  ",
      "Ceiling Fan (10)",
      "Tube Lights (16)",
      "Emergency Lights (4)",
      "Track Lights (106)",
    ],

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
    "REPOSITORY DATA LOGGER": [
      "Gallery 1",
      "Gallery 2",
      "Gallery 3",
      "Gallery 4",
    ],
  };

  final Color galleryColor = const Color.fromARGB(255, 110, 7, 7);
  @override
  void initState() {
    super.initState();
    _initializeCompletedCategories();
  }

  void _initializeCompletedCategories() {
    // Initialize gallery categories
    for (var item in galleryItems) {
      _completedCategories[item["title"]!] = false;
    }
    // Initialize repository categories
    for (var item in repositoryList) {
      _completedCategories[item["title"]!] = false;
    }
  }

  void _updateCategoryCompletion(String categoryTitle, bool isCompleted) {
    setState(() {
      _completedCategories[categoryTitle] = isCompleted;
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade300,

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
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, // 2 items per row
                crossAxisSpacing: 6,
                mainAxisSpacing: 6,
                childAspectRatio: 1.2,
              ),
              itemCount: _currentPage == 0
                  ? galleryItems.length
                  : repositoryList.length,
              itemBuilder: (context, index) {
                if (_currentPage == 0) {
                  final item = galleryItems[index];
                  return GestureDetector(
                    onTap: () {
                      final data = monitoringData[item["title"]] ?? [];
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => MonitoringPage(
                            title: item["title"]!,
                            items: data,
                            onCompletionStatusChanged:
                                _updateCategoryCompletion,
                          ),
                        ),
                      );
                    },
                    child: _buildGridItem(
                      item["title"]!,
                      item["icon"]!,
                      item["desc"]!,
                      isCompleted: _completedCategories[item["title"]] ?? false,
                    ),
                  );
                } else {
                  final item = repositoryList[index];
                  return GestureDetector(
                    onTap: () {
                      final data = monitoringData[item["title"]] ?? [];
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => MonitoringPage(
                            title: item["title"]!,
                            items: data,
                            onCompletionStatusChanged:
                                _updateCategoryCompletion,
                          ),
                        ),
                      );
                    },

                    child: _buildGridItem(
                      item["title"]!,
                      item["icon"]!,
                      item["desc"]!,
                      isCompleted: _completedCategories[item["title"]] ?? false,
                    ),
                  );
                }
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

  Widget _buildGridItem(
    String title,
    String iconPath,
    String description, {
    bool isCompleted = false,
  }) {
    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: const Color.fromARGB(255, 110, 7, 7),
              width: 1.5,
            ),
          ),
          padding: const EdgeInsets.all(6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Image.asset(iconPath, height: 30, width: 30),
              const SizedBox(height: 4),

              // Title below icon
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),

              const SizedBox(height: 2),

              // Description below title
              Text(
                description,
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
            ],
          ),
        ),

        // Floating check icon on top of card
        if (isCompleted)
          Positioned(
            top: 4, // Position outside the card slightly
            right: 2, // Position outside the card slightly
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color.fromARGB(255, 110, 7, 7),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: [
                  BoxShadow(
                    // ignore: deprecated_member_use
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(Icons.check, color: Colors.white, size: 16),
            ),
          ),
      ],
    );
  }
}

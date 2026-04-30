/// Home Screen - Customer
///
/// Main screen for customers with:
/// - Header with greeting
/// - Advertisement slider (auto-play)
/// - Service categories grid
/// - Bottom navigation (4 tabs)

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller.dart';
import '../../theme/app_theme.dart';
import '../../constants/service_categories.dart';
import '../../widgets/service_category_card.dart';
import 'my_bookings_screen.dart';
import 'profile_screen.dart';
import 'all_services_screen.dart';

// Advertisement data
class Advertisement {
  final int id;
  final String title;
  final String description;
  final String subtitle;
  final Color color;
  final IconData icon;

  Advertisement({
    required this.id,
    required this.title,
    required this.description,
    required this.subtitle,
    required this.color,
    required this.icon,
  });
}

final List<Advertisement> advertisements = [
  Advertisement(
    id: 1,
    title: 'First Booking Discount',
    description: 'Get 20% off your first service booking',
    subtitle: 'Limited Time Offer',
    color: Colors.blue,
    icon: Icons.local_offer,
  ),
  Advertisement(
    id: 2,
    title: 'AC Repair Services',
    description: 'Professional cooling system maintenance',
    subtitle: 'Available 24/7',
    color: Colors.cyan,
    icon: Icons.ac_unit,
  ),
  Advertisement(
    id: 3,
    title: 'Emergency Services',
    description: 'Instant response for urgent repairs',
    subtitle: 'Always On Call',
    color: Colors.orange,
    icon: Icons.access_time,
  ),
];

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final authController = Get.find<AuthController>();
  int selectedTab = 0;
  String serviceTabFilter = 'All';
  int currentAdIndex = 0;
  Timer? adTimer;
  final PageController adPageController = PageController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      adTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
        if (!mounted || !adPageController.hasClients) return;

        if (currentAdIndex < advertisements.length - 1) {
          currentAdIndex++;
        } else {
          currentAdIndex = 0;
        }
        adPageController.animateToPage(
          currentAdIndex,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      });
    });
  }

  @override
  void dispose() {
    adTimer?.cancel();
    adPageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: selectedTab == 0
          ? _buildHomeTab()
          : selectedTab == 1
              ? AllServicesScreen(
                  initialCategory: serviceTabFilter,
                  onFilterChange: (newFilter) {
                    setState(() {
                      serviceTabFilter = newFilter;
                    });
                  },
                )
              : selectedTab == 2
                  ? const MyBookingsScreen()
                  : const ProfileScreen(),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildHomeTab() {
    return Column(
      children: [
        // Header with gradient background
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blue, Colors.blue[700]!],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
                  const SizedBox(height: 1),
                  Obx(() => Text(
                        '${authController.userName}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      )),
                ],
              ),
            ),
          ),
        ),

        // Scrollable Content
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 24),

                // Advertisement Slider
                _buildAdSlider(),

                const SizedBox(height: 24),

                // Service Categories
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Services',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 16),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 0.85,
                        ),
                        itemCount: serviceCategories.length,
                        itemBuilder: (context, index) {
                          return ServiceCategoryCard(
                            category: serviceCategories[index],
                            onTap: () {
                              setState(() {
                                serviceTabFilter = serviceCategories[index].name;
                                selectedTab = 1;
                              });
                            },
                          );
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAdSlider() {
    final screenHeight = MediaQuery.of(context).size.height;
    final adHeight = (screenHeight * 0.22).clamp(160.0, 220.0);

    return Column(
      children: [
        SizedBox(
          height: adHeight,
          child: PageView.builder(
            controller: adPageController,
            onPageChanged: (index) {
              setState(() {
                currentAdIndex = index;
              });
            },
            itemCount: advertisements.length,
            itemBuilder: (context, index) {
              final ad = advertisements[index];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Container(
                  decoration: BoxDecoration(
                    color: ad.color,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: AppTheme.shadowMd,
                  ),
                  child: Stack(
                    children: [
                      // Background decorations
                      Positioned(
                        top: -50,
                        right: -50,
                        child: Container(
                          width: 150,
                          height: 150,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: -30,
                        left: -30,
                        child: Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),

                      // Content
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          children: [
                            // Left Side - Icon
                            Expanded(
                              flex: 2,
                              child: Center(
                                child: Container(
                                  width: 72,
                                  height: 72,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Icon(
                                    ad.icon,
                                    color: Colors.white,
                                    size: 40,
                                  ),
                                ),
                              ),
                            ),

                            // Divider
                            Container(
                              width: 1,
                              height: adHeight * 0.6,
                              margin: const EdgeInsets.symmetric(horizontal: 16),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.white.withValues(alpha: 0),
                                    Colors.white.withValues(alpha: 0.3),
                                    Colors.white.withValues(alpha: 0),
                                  ],
                                ),
                              ),
                            ),

                            // Right Side - Text Content
                            Expanded(
                              flex: 3,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.25),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      ad.subtitle,
                                      style: const TextStyle(
                                        fontSize: 10,
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),

                                  Text(
                                    ad.title,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                      height: 1.2,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),

                                  Text(
                                    ad.description,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.white.withValues(alpha: 0.9),
                                      height: 1.3,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),

        // Dots indicator
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            advertisements.length,
            (index) => AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: currentAdIndex == index ? 32 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: currentAdIndex == index
                    ? Colors.blue
                    : Colors.grey[400],
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(Icons.home, 'Home', 0),
              _buildNavItem(Icons.work, 'Services', 1),
              _buildNavItem(Icons.calendar_today, 'Bookings', 2),
              _buildNavItem(Icons.person, 'Profile', 3),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    final isSelected = selectedTab == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedTab = index;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.blue : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
              size: 22,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                color: isSelected ? Colors.blue : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ],
        ),
      ),
    );
  }
}

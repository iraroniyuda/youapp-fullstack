// lib/modules/shell/main_shell.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/services/realtime.dart';
import '../auth/auth_controller.dart';
import '../home/home_page.dart';
import '../messages/messages_page.dart' show MessagesPage, MessagesController;
import '../profile/profile_page.dart';
import 'shell_controller.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.put(ShellController(), permanent: true);
    final auth = Get.find<AuthController>();

    if (!Get.isRegistered<RealtimeService>()) {
      Get.put(RealtimeService(), permanent: true).connect();
    }

    c.refreshUnread();

    Widget _navIcon(IconData icon, {int count = 0}) {
      final label = count > 99 ? '99+' : '$count';
      return Stack(
        clipBehavior: Clip.none,
        children: [
          Icon(icon),
          if (count > 0)
            Positioned(
              right: -6,
              top: -6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(10),
                ),
                constraints: const BoxConstraints(minWidth: 18, minHeight: 16),
                child: Text(
                  label,
                  style: const TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.w700),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ],
      );
    }

    final tabs = const [HomePage(), MessagesPage(), ProfilePage()];

    return Obx(() {
      final i = c.index.value;
      final threadCount = c.unreadThreads.value;   

      return Scaffold(
        appBar: (i == 2)
            ? null
            : AppBar(
                elevation: 0,
                backgroundColor: Colors.transparent,
                title: Text(i == 0 ? 'Home' : 'Messages', style: const TextStyle(fontWeight: FontWeight.w800)),
                centerTitle: true,
                actions: [
                  PopupMenuButton(
                    tooltip: 'More',
                    position: PopupMenuPosition.under,
                    onSelected: (v) async {
                      if (v == 'logout') await auth.logout();
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: 'logout',
                        child: Row(
                          children: [
                            Icon(Icons.logout, size: 18, color: Colors.redAccent),
                            SizedBox(width: 8),
                            Text('Logout', style: TextStyle(color: Colors.redAccent)),
                          ],
                        ),
                      ),
                    ],
                    icon: const Icon(Icons.more_horiz_rounded),
                  ),
                ],
              ),
        body: IndexedStack(index: i, children: tabs),
        bottomNavigationBar: NavigationBar(
          backgroundColor: const Color(0xFF0F141A),
          selectedIndex: i,
          onDestinationSelected: (idx) async {
            c.setIndex(idx);
            if (idx == 1) {
              if (Get.isRegistered<MessagesController>()) {
                await Get.find<MessagesController>().load();  
              }
              await c.refreshUnread();                         
            }
          },
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home',
            ),
            NavigationDestination(
              icon: _navIcon(Icons.chat_bubble_outline, count: threadCount),
              selectedIcon: _navIcon(Icons.chat_bubble, count: threadCount),
              label: 'Messages',
            ),
            const NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      );
    });
  }
}

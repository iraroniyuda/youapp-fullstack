import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_material_design_icons/flutter_material_design_icons.dart';
import 'package:get/get.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/profile.dart';
import '../messages/chat_page.dart';
import 'home_controller.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.put(HomeController());

    return Obx(() {
      final list = c.items;

      return RefreshIndicator(
        onRefresh: c.refreshFeed,
        child: NotificationListener<ScrollNotification>(
          onNotification: (n) {
            if (n.metrics.pixels >= n.metrics.maxScrollExtent - 300) {
              c.loadMore();
            }
            return false;
          },
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate(
                    (context, i) => _ProfileCard(p: list[i]),
                    childCount: list.length,
                  ),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.70,
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: (c.isLoading.value)
                    ? const Padding(
                        padding: EdgeInsets.only(bottom: 24),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    : const SizedBox(height: 24),
              ),
            ],
          ),
        ),
      );
    });
  }
}

class _ProfileCard extends StatelessWidget {
  final Profile p;
  const _ProfileCard({required this.p});

  ImageProvider<Object>? _imageProviderFrom(String? url) {
    if (url == null || url.isEmpty) return null;
    if (url.startsWith('data:image')) {
      try {
        final idx = url.indexOf('base64,');
        if (idx != -1) {
          final b64 = url.substring(idx + 'base64,'.length);
          final bytes = base64Decode(b64);
          return MemoryImage(bytes);
        }
      } catch (_) {
        return null;
      }
      return null;
    }
    return NetworkImage(url);
  }

  int? _age(DateTime? b) {
    if (b == null) return null;
    final now = DateTime.now();
    var a = now.year - b.year;
    if (now.month < b.month || (now.month == b.month && now.day < b.day)) a--;
    return a;
  }

  @override
  Widget build(BuildContext context) {
    final img = _imageProviderFrom(p.avatarUrl);
    final age = _age(p.birthday);

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _showActions(context),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              Positioned.fill(
                child: Container(
                  color: AppTheme.surface2,
                  child: img == null ? const SizedBox() : Image(image: img, fit: BoxFit.cover),
                ),
              ),
              Positioned.fill(
                child: const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.center,
                      colors: [Color(0xAA000000), Colors.transparent],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 10,
                right: 10,
                bottom: 10,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _displayNameWithAge(p, age),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        if ((p.horoscope ?? '').isNotEmpty)
                          _IconChip(icon: _horoscopeIcon(p.horoscope), text: p.horoscope!),
                        if ((p.zodiac ?? '').isNotEmpty)
                          _GlyphChip(glyph: _chineseZodiacGlyph(p.zodiac), text: p.zodiac!),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showActions(BuildContext context) {
    if ((p.id ?? '').isEmpty) {
      Get.snackbar('Oops', 'User ID tidak ditemukan untuk chat');
      return;
    }
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0F141A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.chat_bubble_outline),
              title: const Text('Message'),
              onTap: () {
                Navigator.pop(context);
                final name = (p.displayName?.isNotEmpty ?? false)
                    ? p.displayName!
                    : (p.username ?? 'User');
                Get.to(() => ChatPage(
                      peerId: p.id!,
                      peerName: name,
                      peerAvatar: p.avatarUrl,
                    ));
              },
            ),
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: const Text('View profile'),
              onTap: () {
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  
  String _displayNameWithAge(Profile p, int? age) {
    final name = (p.displayName?.trim().isNotEmpty ?? false)
        ? p.displayName!.trim()
        : (p.username?.trim().isNotEmpty ?? false)
            ? p.username!.trim()
            : 'User';
    return age == null ? name : '$name, $age';
  }
}

class _IconChip extends StatelessWidget {
  final IconData icon;
  final String text;
  const _IconChip({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF1B2730),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF2A3540)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 6),
          Text(text, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _GlyphChip extends StatelessWidget {
  final String glyph;
  final String text;
  const _GlyphChip({required this.glyph, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF1B2730),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF2A3540)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(glyph, style: const TextStyle(fontSize: 14, height: 1)),
          const SizedBox(width: 6),
          Text(text, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

IconData _horoscopeIcon(String? h) {
  switch ((h ?? '').toLowerCase()) {
    case 'aries':       return MdiIcons.zodiacAries;
    case 'taurus':      return MdiIcons.zodiacTaurus;
    case 'gemini':      return MdiIcons.zodiacGemini;
    case 'cancer':      return MdiIcons.zodiacCancer;
    case 'leo':         return MdiIcons.zodiacLeo;
    case 'virgo':       return MdiIcons.zodiacVirgo;
    case 'libra':       return MdiIcons.zodiacLibra;
    case 'scorpio':     return MdiIcons.zodiacScorpio;
    case 'sagittarius': return MdiIcons.zodiacSagittarius;
    case 'capricorn':   return MdiIcons.zodiacCapricorn;
    case 'aquarius':    return MdiIcons.zodiacAquarius;
    case 'pisces':      return MdiIcons.zodiacPisces;
    default:            return MdiIcons.starFourPointsOutline;
  }
}

String _chineseZodiacGlyph(String? z) {
  switch ((z ?? '').toLowerCase()) {
    case 'rat': return '🐀';
    case 'ox': return '🐂';
    case 'tiger': return '🐅';
    case 'rabbit': return '🐇';
    case 'dragon': return '🐉';
    case 'snake': return '🐍';
    case 'horse': return '🐎';
    case 'goat':
    case 'sheep': return '🐐';
    case 'monkey': return '🐒';
    case 'rooster': return '🐓';
    case 'dog': return '🐕';
    case 'pig': return '🐖';
    default: return '🀄';
  }
}

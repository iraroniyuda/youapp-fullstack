import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_material_design_icons/flutter_material_design_icons.dart';
import 'package:get/get.dart';

import '../../app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/zodiac.dart';
import '../../core/widgets/pill_chip.dart';
import '../../core/widgets/section_card.dart';
import '../../data/models/profile.dart';
import '../auth/auth_controller.dart';
import '../shell/shell_controller.dart';
import 'profile_controller.dart';
import 'widgets/about_form_card.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final c = Get.find<ProfileController>();
  final _aboutFormCtl = AboutFormController();

  @override
  void initState() {
    super.initState();
    c.ensureLoaded();
  }

  @override
  void reassemble() {
    super.reassemble();
    c.load(silent: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() {
        final p = c.profile.value;
        if (p == null) return const Center(child: CircularProgressIndicator());

        return RefreshIndicator(
          onRefresh: () async => c.load(),
          child: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                _TopBar(username: p.username ?? ''),
                const SizedBox(height: 12),

                _CoverCard(p: p),
                const SizedBox(height: 12),

                SectionCard(
                  title: 'About',
                  trailing: Obx(() {
                    final editing = c.isAboutEditing.value;
                    return editing
                        ? _HeaderGhostText(
                            label: 'Save & Update',
                            color: AppTheme.golden,
                          ).onTap(() async {
                            final next = _aboutFormCtl.collect();
                            if (next == null) return;

                            final saved = (next.birthday != null)
                                ? next.copyWith(
                                    horoscope: westernZodiac(next.birthday!),
                                    zodiac: chineseZodiac(next.birthday!),
                                  )
                                : next;

                            await c.save(saved);
                            c.isAboutEditing.value = false;
                          })
                        : _HeaderGhostIconUnderlined(
                            icon: Icons.edit_outlined,
                            lineLift: 3,
                            underlineWidthFactor: 1,
                          ).onTap(c.toggleAboutEdit);
                  }),
                  child: Obx(() {
                    final editing = c.isAboutEditing.value;
                    return AnimatedCrossFade(
                      duration: const Duration(milliseconds: 200),
                      crossFadeState:
                          editing ? CrossFadeState.showFirst : CrossFadeState.showSecond,
                      firstChild: AboutFormCard(initial: p, controller: _aboutFormCtl),
                      secondChild: _AboutSection(p: p),
                    );
                  }),
                ),
                const SizedBox(height: 12),

                SectionCard(
                  title: 'Interest',
                  trailing: _HeaderGhostIconUnderlined(
                    icon: Icons.edit_outlined,
                    lineLift: 3,
                    underlineWidthFactor: 1,
                  ).onTap(() async {
                    await Get.toNamed('/interests');
                    await c.load(silent: true);
                  }),
                  child: Obx(() {
                    // Membaca RxList => dependency terdaftar
                    final items = c.interests.toList(growable: false);
                    return _InterestSection(interests: items);
                  }),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}

class _TopBar extends StatelessWidget {
  final String username;
  const _TopBar({required this.username});

  @override
  Widget build(BuildContext context) {
    String handle = username.trim();
    if (handle.isNotEmpty && !handle.startsWith('@')) handle = '@$handle';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Center(
          child: Text('Profile', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 40,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () {
                    if (Get.isRegistered<ShellController>()) {
                      Get.find<ShellController>().setIndex(0);
                    } else {
                      Get.offAllNamed(AppRoutes.home);
                    }
                  },
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 16),
                  label: const Text('Back'),
                  style: TextButton.styleFrom(foregroundColor: AppTheme.subtext),
                ),
              ),
              Center(
                child: Text(
                  handle.isEmpty ? '@username' : handle,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: PopupMenuButton<_MoreAction>(
                  tooltip: 'More',
                  position: PopupMenuPosition.under,
                  onSelected: (v) async {
                    if (v == _MoreAction.logout) {
                      final ok = await showDialog<bool>(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: const Text('Logout'),
                          content: const Text('Are you sure you want to log out?'),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                            TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Logout')),
                          ],
                        ),
                      );
                      if (ok == true) Get.find<AuthController>().logout();
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: _MoreAction.logout,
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
              ),
            ],
          ),
        ),
      ],
    );
  }
}

enum _MoreAction { logout }

class _CoverCard extends StatelessWidget {
  final Profile p;
  const _CoverCard({required this.p});

  bool get _hasData =>
      (p.avatarUrl != null && p.avatarUrl!.isNotEmpty) ||
      (p.gender?.isNotEmpty ?? false) ||
      (p.horoscope?.isNotEmpty ?? false) ||
      (p.zodiac?.isNotEmpty ?? false);

  int? get _age {
    final b = p.birthday;
    if (b == null) return null;
    final now = DateTime.now();
    var a = now.year - b.year;
    if (now.month < b.month || (now.month == b.month && now.day < b.day)) a--;
    return a;
  }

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

  @override
  Widget build(BuildContext context) {
    if (!_hasData) {
      return Container(
        height: 220,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.border),
        ),
        child: Align(
          alignment: Alignment.bottomLeft,
          child: (p.username ?? '').isNotEmpty
              ? Text('@${p.username},', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16))
              : const SizedBox.shrink(),
        ),
      );
    }

    final provider = _imageProviderFrom(p.avatarUrl);
    final img = provider != null ? DecorationImage(image: provider, fit: BoxFit.cover) : null;

    return Container(
      height: 220,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
        image: img,
        color: AppTheme.surface2,
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: const LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.center,
                  colors: [Color(0xAA000000), Colors.transparent],
                ),
              ),
            ),
          ),
          Positioned(
            left: 12,
            right: 12,
            bottom: 12,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if ((p.username ?? '').isNotEmpty)
                  Text(
                    '@${p.username}${_age != null ? ', $_age' : ''}',
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                const SizedBox(height: 6),

                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if ((p.gender ?? '').isNotEmpty)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [PillChip(label: p.gender!)],
                      ),

                    if ((p.gender ?? '').isNotEmpty &&
                        (((p.horoscope ?? '').isNotEmpty) || ((p.zodiac ?? '').isNotEmpty)))
                      const SizedBox(height: 8),

                    if (((p.horoscope ?? '').isNotEmpty) || ((p.zodiac ?? '').isNotEmpty))
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if ((p.horoscope ?? '').isNotEmpty)
                            _IconPill(icon: _horoscopeIcon(p.horoscope), text: p.horoscope!),

                          if ((p.horoscope ?? '').isNotEmpty && (p.zodiac ?? '').isNotEmpty)
                            const SizedBox(width: 8),

                          if ((p.zodiac ?? '').isNotEmpty)
                            _GlyphPill(glyph: _chineseZodiacGlyph(p.zodiac), text: p.zodiac!),
                        ],
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AboutSection extends StatelessWidget {
  final Profile p;
  const _AboutSection({required this.p});

  String _fmtDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')} / ${d.month.toString().padLeft(2, '0')} / ${d.year}';

  int? _age(DateTime? b) {
    if (b == null) return null;
    final now = DateTime.now();
    var a = now.year - b.year;
    if (now.month < b.month || (now.month == b.month && now.day < b.day)) a--;
    return a;
  }

  @override
  Widget build(BuildContext context) {
    final empty = p.birthday == null &&
        (p.horoscope == null || p.horoscope!.isEmpty) &&
        (p.zodiac == null || p.zodiac!.isEmpty) &&
        p.heightCm == null &&
        p.weightKg == null;

    if (empty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 6),
        child: Text(
          'Add in your info to help others know you better',
          style: TextStyle(color: AppTheme.subtext),
        ),
      );
    }

    final age = _age(p.birthday);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _AboutRow(
          label: 'Birthday',
          value: p.birthday != null ? '${_fmtDate(p.birthday!)}${age != null ? ' (Age $age)' : ''}' : '-',
        ),
        _AboutRow(label: 'Horoscope', value: p.horoscope ?? '-'),
        _AboutRow(label: 'Zodiac', value: p.zodiac ?? '-'),
        _AboutRow(label: 'Height', value: p.heightCm != null ? '${p.heightCm} cm' : '-'),
        _AboutRow(label: 'Weight', value: p.weightKg != null ? '${p.weightKg} kg' : '-'),
      ],
    );
  }
}

class _AboutRow extends StatelessWidget {
  final String label;
  final String value;
  const _AboutRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: RichText(
        text: TextSpan(
          style: DefaultTextStyle.of(context).style.copyWith(fontSize: 14),
          children: [
            TextSpan(text: '$label: ', style: const TextStyle(color: AppTheme.subtext)),
            TextSpan(text: value, style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

class _InterestSection extends StatelessWidget {
  final List<String> interests;
  const _InterestSection({required this.interests});

  @override
  Widget build(BuildContext context) {
    if (interests.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 6),
        child: Text(
          'Add in your interest to find a better match',
          style: TextStyle(color: AppTheme.subtext),
        ),
      );
    }

    final Color bg = Colors.white.withOpacity(0.06);
    final Color bd = Colors.white.withOpacity(0.08);

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: interests.map((e) {
        return PillChip(
          label: e,
          backgroundColor: bg,
          borderColor: bd,
        );
      }).toList(),
    );
  }
}

class _HeaderGhostIconUnderlined extends StatelessWidget {
  final IconData icon;
  final double size;
  final Color? color;
  final EdgeInsets padding;

  final double lineLift;
  final double underlineWidthFactor;

  const _HeaderGhostIconUnderlined({
    required this.icon,
    this.size = 20,
    this.color,
    this.padding = const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
    this.lineLift = 2,
    this.underlineWidthFactor = 0.9,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppTheme.subtext;
    final underlineW = size * underlineWidthFactor;

    return Padding(
      padding: padding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: size, color: c),
          Transform.translate(
            offset: Offset(0, -lineLift),
            child: Container(
              height: 1,
              width: underlineW,
              color: c.withOpacity(0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget onTap(VoidCallback? onTap) => _InkWrapper(child: this, onTap: onTap);
}

class _HeaderGhostText extends StatelessWidget {
  final String label;
  final EdgeInsets padding;
  final Color? color;

  const _HeaderGhostText({
    required this.label,
    this.padding = const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppTheme.subtext;
    return Padding(
      padding: padding,
      child: Text(
        label,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: c,
        ),
      ),
    );
  }

  Widget onTap(VoidCallback? onTap) => _InkWrapper(child: this, onTap: onTap);
}

class _InkWrapper extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  const _InkWrapper({required this.child, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(borderRadius: BorderRadius.circular(6), onTap: onTap, child: child),
    );
  }
}

class _IconPill extends StatelessWidget {
  final IconData icon;
  final String text;
  const _IconPill({required this.icon, required this.text});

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

class _GlyphPill extends StatelessWidget {
  final String glyph;
  final String text;
  const _GlyphPill({required this.glyph, required this.text});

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
    case 'goat': return '🐐';
    case 'sheep': return '🐐';
    case 'monkey': return '🐒';
    case 'rooster': return '🐓';
    case 'dog': return '🐕';
    case 'pig': return '🐖';
    default: return '🀄';
  }
}

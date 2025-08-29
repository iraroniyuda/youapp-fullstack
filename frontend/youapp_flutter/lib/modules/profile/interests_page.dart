import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/pill_chip.dart';
import '../../data/models/profile.dart';
import 'profile_controller.dart';

class InterestsPage extends StatefulWidget {
  const InterestsPage({super.key});
  @override
  State<InterestsPage> createState() => _InterestsPageState();
}

class _InterestsPageState extends State<InterestsPage> {
  final c = Get.find<ProfileController>();
  final textCtl = TextEditingController();

  final suggestions = const [
    'Music','Travel','Art','Gaming','Tech','Fitness','Cooking','Movies','Books','Pets'
  ];

  @override
  void dispose() {
    textCtl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color chipBg = Colors.white.withOpacity(0.06);
    final Color chipBorder = Colors.white.withOpacity(0.08);



    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          leadingWidth: 96,
          leading: TextButton.icon(
            onPressed: Get.back,
            style: TextButton.styleFrom(foregroundColor: Colors.white),
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
            label: const Text('Back'),
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(),
              child: const Text('Save'),
            ),
          ],
        ),
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF0F2A2E), Color(0xFF0C1B1E)],
            ),
          ),
          child: SafeArea(
            child: Obx(() {
              final p = c.profile.value ?? Profile(interests: const []);
              final list = p.interests;

              void addInterest(String raw) {
                final v = raw.replaceAll(',', '').trim();
                if (v.isEmpty) return;
                final exists =
                    list.any((e) => e.toLowerCase() == v.toLowerCase());
                if (exists) {
                  textCtl.clear();
                  return;
                }
                final next = {...list, v}.toList();
                c.save(p.copyWith(interests: next));
                textCtl.clear();
              }

              void removeInterest(String value) {
                final next = [...list]..remove(value);
                c.save(p.copyWith(interests: next));
              }

              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  Text(
                    'Tell everyone about yourself',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: AppTheme.golden,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'What interest you?',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 20),

                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    decoration: BoxDecoration(
                      color: chipBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: chipBorder),
                    ),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ...list.map((e) => PillChip(
                              label: e,
                              onDeleted: () => removeInterest(e),
                              backgroundColor: chipBg,
                              borderColor: chipBorder,
                            )),
                        ConstrainedBox(
                          constraints:
                              const BoxConstraints(minWidth: 120, maxWidth: 220),
                          child: SizedBox(
                            height: 36,
                            child: TextField(
                              controller: textCtl,
                              style: const TextStyle(color: Colors.white),
                              decoration: const InputDecoration(
                                hintText: '',
                                isDense: true,
                                border: InputBorder.none,
                              ),
                              textInputAction: TextInputAction.done,
                              onSubmitted: addInterest,
                              onChanged: (s) {
                                if (s.endsWith(' ') ||
                                    s.endsWith(',') ||
                                    s.contains('\n')) {
                                  addInterest(s);
                                }
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  Text(
                    'Suggestions',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: suggestions
                        .map(
                          (s) => ActionChip(
                            label: Text(s),
                            onPressed: () => addInterest(s),
                            backgroundColor: chipBg,
                            shape: StadiumBorder(
                              side: BorderSide(color: chipBorder),
                            ),
                            labelStyle: const TextStyle(color: Colors.white),
                          ),
                        )
                        .toList(),
                  ),
                ],
              );
            }),
          ),
        ),
      ),
    );
  }
}

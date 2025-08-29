// widgets/about_form_card.dart
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/zodiac.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../data/models/profile.dart';

class AboutFormController {
  Profile Function()? _collect;
  Profile? collect() => _collect?.call();
}

class AboutFormCard extends StatefulWidget {
  final Profile initial;
  final AboutFormController? controller;

  const AboutFormCard({
    super.key,
    required this.initial,
    this.controller,
  });

  @override
  State<AboutFormCard> createState() => AboutFormCardState();
}

class AboutFormCardState extends State<AboutFormCard> {
  final nameCtl = TextEditingController();
  final birthdayCtl = TextEditingController();
  final heightCtl = TextEditingController();
  final weightCtl = TextEditingController();
  final horCtl = TextEditingController();
  final zodCtl = TextEditingController();

  static const _genders = ['Male', 'Female', 'Other'];
  String? gender;        
  DateTime? birth;

  Uint8List? avatarBytes;

  static const double _labelW = 96;

  @override
  void initState() {
    super.initState();
    final p = widget.initial;

    nameCtl.text = p.displayName ?? '';
    final g0 = p.gender?.trim();
    gender = _genders.contains(g0) ? g0 : null;

    birth = p.birthday;
    if (birth != null) {
      birthdayCtl.text = _fmtDateDMY(birth!);
      horCtl.text = westernZodiac(birth!);
      zodCtl.text = chineseZodiac(birth!);
    }
    heightCtl.text = p.heightCm?.toString() ?? '';
    weightCtl.text = p.weightKg?.toString() ?? '';

    widget.controller?._collect = _compose;
  }

  @override
  void didUpdateWidget(covariant AboutFormCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    widget.controller?._collect = _compose;
  }

  @override
  void dispose() {
    nameCtl.dispose();
    birthdayCtl.dispose();
    heightCtl.dispose();
    weightCtl.dispose();
    horCtl.dispose();
    zodCtl.dispose();
    super.dispose();
  }

  String _fmtDateDMY(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')} ${d.month.toString().padLeft(2, '0')} ${d.year.toString().padLeft(4, '0')}';

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final res = await showDatePicker(
      context: context,
      initialDate: birth ?? DateTime(now.year - 20, 1, 1),
      firstDate: DateTime(1940),
      lastDate: DateTime(now.year, now.month, now.day),
    );
    if (res != null) {
      setState(() {
        birth = res;
        birthdayCtl.text = _fmtDateDMY(res);
        horCtl.text = westernZodiac(res);
        zodCtl.text = chineseZodiac(res);
      });
    }
  }

  Future<void> _pickImage() async {
    final x = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 1024);
    if (x != null) {
      final bytes = await x.readAsBytes();
      setState(() => avatarBytes = bytes);
    }
  }

  Profile _compose() {
    final p0 = widget.initial;

    final avatarDataUri = avatarBytes != null
        ? 'data:image/png;base64,${base64Encode(avatarBytes!)}'
        : p0.avatarUrl;

    return Profile(
      username: p0.username,
      displayName: nameCtl.text.trim().isEmpty ? null : nameCtl.text.trim(),
      gender: gender,
      birthday: birth,
      heightCm: int.tryParse(heightCtl.text.trim()),
      weightKg: int.tryParse(weightCtl.text.trim()),
      interests: p0.interests,
      avatarUrl: avatarDataUri,
      horoscope: horCtl.text.trim().isEmpty ? null : horCtl.text.trim(),
      zodiac: zodCtl.text.trim().isEmpty ? null : zodCtl.text.trim(),
    );
  }

  Widget _buildAvatarThumb() {
    if (avatarBytes != null) {
      return Image.memory(avatarBytes!, fit: BoxFit.cover);
    }

    final url = widget.initial.avatarUrl;
    if (url != null && url.isNotEmpty) {
      if (url.startsWith('data:image')) {
        try {
          final idx = url.indexOf('base64,');
          if (idx != -1) {
            final b64 = url.substring(idx + 'base64,'.length);
            final bytes = base64Decode(b64);
            return Image.memory(bytes, fit: BoxFit.cover);
          }
        } catch (_) {
        }
      } else {
        return Image.network(url, fit: BoxFit.cover);
      }
    }

    return const Icon(Icons.add, size: 22, color: AppTheme.golden);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Tooltip(
              message: 'Add image',
              child: InkWell(
                onTap: _pickImage,
                borderRadius: BorderRadius.circular(12),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 48,
                    height: 48,
                    color: AppTheme.white08,
                    child: _buildAvatarThumb(),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            TextButton(
              onPressed: _pickImage,
              child: const Text('Add image'),
            ),
          ],
        ),
        const SizedBox(height: 16),

        _RowField(
          label: 'Display name:',
          labelWidth: _labelW,
          child: AppTextField(controller: nameCtl, hint: 'Enter name'),
        ),
        _RowField(
          label: 'Gender:',
          labelWidth: _labelW,
          child: DropdownButtonFormField<String>(
            isExpanded: true,
            value: gender,
            items: _genders
                .map((g) => DropdownMenuItem<String>(
                      value: g,
                      child: Text(g, overflow: TextOverflow.ellipsis),
                    ))
                .toList(),
            onChanged: (v) => setState(() => gender = v),
            decoration: const InputDecoration(
              hintText: 'Select Gender',
              isDense: true,
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
          ),
        ),
        _RowField(
          label: 'Birthday:',
          labelWidth: _labelW,
          child: GestureDetector(
            onTap: _pickDate,
            child: AbsorbPointer(
              child: TextField(
                controller: birthdayCtl,
                readOnly: true,
                decoration: const InputDecoration(
                  hintText: 'DD MM YYYY',
                  suffixIcon: Icon(Icons.calendar_today_rounded, size: 18),
                ),
              ),
            ),
          ),
        ),
        _RowField(
          label: 'Horoscope:',
          labelWidth: _labelW,
          child: TextField(
            controller: horCtl,
            readOnly: true,
            decoration: const InputDecoration(hintText: '--'),
          ),
        ),
        _RowField(
          label: 'Zodiac:',
          labelWidth: _labelW,
          child: TextField(
            controller: zodCtl,
            readOnly: true,
            decoration: const InputDecoration(hintText: '--'),
          ),
        ),
        _RowField(
          label: 'Height:',
          labelWidth: _labelW,
          child: AppTextField(
            controller: heightCtl,
            hint: 'Add height',
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          ),
        ),
        _RowField(
          label: 'Weight:',
          labelWidth: _labelW,
          child: AppTextField(
            controller: weightCtl,
            hint: 'Add weight',
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          ),
        ),
      ],
    );
  }
}

class _RowField extends StatelessWidget {
  final String label;
  final double labelWidth;
  final Widget child;
  const _RowField({
    required this.label,
    required this.labelWidth,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: labelWidth,
            child: Text(
              label,
              style: const TextStyle(color: AppTheme.subtext),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: child),
        ],
      ),
    );
  }
}

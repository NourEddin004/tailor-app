import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/brand.dart';
import '../../core/strings.dart';
import '../../widgets/contact.dart';
import '../../widgets/order_photo.dart';
import '../../widgets/ui.dart';
import '../auth/auth_cubit.dart';
import '../auth/tailor.dart';
import 'app_settings_cubit.dart';
import 'workshop_location_page.dart';
import 'workshop_photos_page.dart';

/// Settings, grouped the way people expect: account, shop, app, help,
/// and sign out on its own in red at the end.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final tailor = context.select((AuthCubit c) => c.state.tailor);
    final app = context.watch<AppSettingsCubit>().state;
    if (tailor == null) return const SizedBox.shrink();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            const Text(S.tabSettings, style: TextStyle(fontSize: 32, fontWeight: FontWeight.w700, height: 1.2)),
            const SizedBox(height: 20),
            _ProfileHeader(tailor),
            const SizedBox(height: 28),
            Section(
              title: S.account,
              children: [
                SettingsRow(
                  icon: Icons.person_outline_rounded,
                  label: S.ownerName,
                  value: tailor.ownerName.isEmpty ? S.notSet : tailor.ownerName,
                  onTap: () => _editText(context, S.ownerName, tailor.ownerName,
                      (v) => tailor.copyWith(ownerName: v)),
                ),
                SettingsRow(
                  icon: Icons.phone_outlined,
                  label: S.phone,
                  value: '${tailor.phone}  ·  ${S.phoneLocked}',
                  trailing: const Icon(Icons.lock_outline_rounded, color: Brand.faint, size: 22),
                ),
              ],
            ),
            const SizedBox(height: 28),
            Section(
              title: S.workshop,
              hint: S.workshopHint,
              children: [
                SettingsRow(
                  icon: Icons.storefront_outlined,
                  label: S.shopName,
                  value: tailor.shopName,
                  onTap: () => _editText(context, S.shopName, tailor.shopName,
                      (v) => v.isEmpty ? tailor : tailor.copyWith(shopName: v)),
                ),
                SettingsRow(
                  icon: Icons.location_on_outlined,
                  label: S.location,
                  value: tailor.hasLocation
                      ? (tailor.address.isEmpty ? S.locationPinned : tailor.address)
                      : S.locationMissing,
                  valueColor: tailor.hasLocation ? null : Brand.danger,
                  onTap: () => _push(context, const WorkshopLocationPage()),
                ),
                SettingsRow(
                  icon: Icons.photo_library_outlined,
                  label: S.photos,
                  value: S.photoCount(tailor.workshopPhotos.length),
                  onTap: () => _push(context, const WorkshopPhotosPage()),
                ),
                SettingsRow(
                  icon: Icons.schedule_rounded,
                  label: S.hours,
                  value: tailor.opens.isEmpty || tailor.closes.isEmpty
                      ? S.notSet
                      : '${S.opens} ${_fmt(tailor.opens)}  ·  ${S.closes} ${_fmt(tailor.closes)}',
                  onTap: () => _editHours(context, tailor),
                ),
                SettingsRow(
                  icon: Icons.notes_rounded,
                  label: S.about,
                  value: tailor.about.isEmpty ? S.notSet : tailor.about,
                  onTap: () => _editText(context, S.about, tailor.about,
                      (v) => tailor.copyWith(about: v), hint: S.aboutHint, lines: 4),
                ),
              ],
            ),
            const SizedBox(height: 28),
            Section(
              title: S.app,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          _RowIcon(Icons.text_fields_rounded),
                          SizedBox(width: 12),
                          Text(S.textSize, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _TextSizePicker(
                        value: app.textSize,
                        onChanged: context.read<AppSettingsCubit>().setTextSize,
                      ),
                    ],
                  ),
                ),
                SettingsRow(
                  icon: Icons.notifications_none_rounded,
                  label: S.notifications,
                  value: S.notificationsHint,
                  onTap: () => context.read<AppSettingsCubit>().setNotifications(!app.notifications),
                  trailing: Switch(
                    value: app.notifications,
                    onChanged: context.read<AppSettingsCubit>().setNotifications,
                  ),
                ),
                const SettingsRow(
                  icon: Icons.language_rounded,
                  label: S.language,
                  value: S.arabic,
                ),
              ],
            ),
            const SizedBox(height: 28),
            Section(
              title: S.help,
              children: [
                SettingsRow(
                  icon: Icons.support_agent_rounded,
                  label: S.callSupport,
                  value: S.supportHint,
                  onTap: () => callPhone(Brand.supportPhone),
                ),
                const SettingsRow(
                  icon: Icons.info_outline_rounded,
                  label: S.aboutApp,
                  value: '${Brand.appName}  ·  ${S.version}',
                ),
              ],
            ),
            const SizedBox(height: 36),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: Brand.dangerSoft,
                foregroundColor: Brand.danger,
                elevation: 0,
              ),
              onPressed: () async {
                final yes = await confirm(
                  context,
                  title: S.logoutAsk,
                  body: S.logoutBody,
                  yes: S.logout,
                  no: S.cancel,
                  danger: true,
                );
                if (yes && context.mounted) context.read<AuthCubit>().signOut();
              },
              icon: const Icon(Icons.logout_rounded),
              label: const Text(S.logout),
            ),
          ],
        ),
      ),
    );
  }
}

String _fmt(String hhmm) {
  final parts = hhmm.split(':');
  if (parts.length != 2) return hhmm;
  final h = int.tryParse(parts[0]) ?? 0;
  final m = parts[1];
  final h12 = h % 12 == 0 ? 12 : h % 12;
  return '$h12:$m ${h < 12 ? 'ص' : 'م'}';
}

void _push(BuildContext context, Widget page) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

Future<void> _save(BuildContext context, Tailor updated) async {
  final ok = await context.read<AuthCubit>().saveProfile(updated);
  if (context.mounted) toast(context, ok ? S.saved : S.saveFailed);
}

/// One field, edited in a bottom sheet so the tailor never loses their place.
Future<void> _editText(
  BuildContext context,
  String title,
  String current,
  Tailor Function(String) apply, {
  String? hint,
  int lines = 1,
}) async {
  final controller = TextEditingController(text: current);
  final result = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (c) => Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(c).bottom + MediaQuery.paddingOf(c).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          TextField(
            controller: controller,
            autofocus: true,
            minLines: lines,
            maxLines: lines == 1 ? 1 : lines + 2,
            textInputAction: lines == 1 ? TextInputAction.done : TextInputAction.newline,
            onSubmitted: (v) => Navigator.pop(c, v),
            decoration: InputDecoration(hintText: hint),
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: () => Navigator.pop(c, controller.text), child: const Text(S.save)),
        ],
      ),
    ),
  );
  controller.dispose();
  if (result == null || result.trim() == current || !context.mounted) return;
  await _save(context, apply(result.trim()));
}

Future<void> _editHours(BuildContext context, Tailor tailor) async {
  TimeOfDay parse(String s, int fallback) {
    final p = s.split(':');
    return p.length == 2
        ? TimeOfDay(hour: int.tryParse(p[0]) ?? fallback, minute: int.tryParse(p[1]) ?? 0)
        : TimeOfDay(hour: fallback, minute: 0);
  }

  String str(TimeOfDay t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  final opens = await showTimePicker(context: context, initialTime: parse(tailor.opens, 9), helpText: S.opens);
  if (opens == null || !context.mounted) return;
  final closes = await showTimePicker(context: context, initialTime: parse(tailor.closes, 21), helpText: S.closes);
  if (closes == null || !context.mounted) return;
  await _save(context, tailor.copyWith(opens: str(opens), closes: str(closes)));
}

class _RowIcon extends StatelessWidget {
  const _RowIcon(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(color: Brand.subtle, borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, size: 21, color: Brand.ink),
      );
}

/// Three big options with a preview letter in each size, so the choice
/// is visible before it is made.
class _TextSizePicker extends StatelessWidget {
  const _TextSizePicker({required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: Brand.subtle, borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          for (var i = 0; i < 3; i++)
            Expanded(
              child: GestureDetector(
                onTap: () => onChanged(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  height: 64,
                  decoration: BoxDecoration(
                    color: i == value ? Brand.surface : Colors.transparent,
                    borderRadius: BorderRadius.circular(11),
                    border: Border.all(color: i == value ? Brand.ink : Colors.transparent, width: 1.5),
                  ),
                  alignment: Alignment.center,
                  child: MediaQuery.withNoTextScaling(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('أ', style: TextStyle(fontSize: 16.0 + i * 4, fontWeight: FontWeight.w700, height: 1.1)),
                        Text(
                          S.textSizes[i],
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: i == value ? FontWeight.w600 : FontWeight.w400,
                            color: i == value ? Brand.ink : Brand.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader(this.tailor);

  final Tailor tailor;

  @override
  Widget build(BuildContext context) {
    final photo = tailor.workshopPhotos.isEmpty ? null : tailor.workshopPhotos.first;
    return Panel(
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          SizedBox(
            width: 68,
            height: 68,
            child: photo != null
                ? OrderPhoto(url: photo, size: 68, radius: 18)
                : Container(
                    decoration: BoxDecoration(color: Brand.ink, borderRadius: BorderRadius.circular(18)),
                    alignment: Alignment.center,
                    child: Text(
                      tailor.shopName.characters.firstOrNull ?? '',
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: Brand.accent),
                    ),
                  ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tailor.shopName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w700, height: 1.25),
                ),
                const SizedBox(height: 4),
                Text(tailor.phone, textDirection: TextDirection.ltr,
                    style: const TextStyle(fontSize: 16, color: Brand.muted)),
                const SizedBox(height: 8),
                tailor.rating == null
                    ? const Text(S.noRatings, style: TextStyle(fontSize: 15, color: Brand.muted))
                    : Row(
                        children: [
                          const Icon(Icons.star_rounded, color: Brand.accent, size: 22),
                          const SizedBox(width: 4),
                          Text(tailor.rating!.toStringAsFixed(1),
                              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                          const SizedBox(width: 6),
                          Text('(${tailor.ratingCount} ${S.reviews})',
                              style: const TextStyle(fontSize: 15, color: Brand.muted)),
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

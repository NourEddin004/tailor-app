import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/brand.dart';
import '../../core/strings.dart';
import '../../widgets/ui.dart';
import '../auth/auth_cubit.dart';

/// Where the shop is: written directions (how people in Jordan give
/// addresses) plus a GPS pin the rider app opens in maps.
class WorkshopLocationPage extends StatefulWidget {
  const WorkshopLocationPage({super.key});

  @override
  State<WorkshopLocationPage> createState() => _WorkshopLocationPageState();
}

class _WorkshopLocationPageState extends State<WorkshopLocationPage> {
  late final _address = TextEditingController(text: context.read<AuthCubit>().state.tailor!.address);
  late double? _lat = context.read<AuthCubit>().state.tailor!.lat;
  late double? _lng = context.read<AuthCubit>().state.tailor!.lng;
  var _locating = false;
  var _saving = false;

  @override
  void dispose() {
    _address.dispose();
    super.dispose();
  }

  Future<void> _locate() async {
    setState(() => _locating = true);
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
        throw Exception('denied');
      }
      final p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 15)),
      );
      setState(() {
        _lat = p.latitude;
        _lng = p.longitude;
      });
    } catch (_) {
      if (mounted) toast(context, S.locationFailed);
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<void> _save() async {
    final auth = context.read<AuthCubit>();
    setState(() => _saving = true);
    final ok = await auth.saveProfile(
      auth.state.tailor!.copyWith(address: _address.text.trim(), lat: _lat, lng: _lng),
    );
    if (!mounted) return;
    setState(() => _saving = false);
    toast(context, ok ? S.locationSaved : S.saveFailed);
    if (ok) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final pinned = _lat != null && _lng != null;
    return Scaffold(
      appBar: AppBar(leading: const BackSquare(), leadingWidth: 72, title: const Text(S.location)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          const Text(S.workshopHint, style: TextStyle(fontSize: 17, color: Brand.muted)),
          const SizedBox(height: 20),
          Panel(
            color: pinned ? Brand.surface : Brand.accentSoft,
            borderColor: pinned ? Brand.line : Brand.accent,
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: pinned ? Brand.ink : Brand.surface,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    pinned ? Icons.location_on_rounded : Icons.location_off_outlined,
                    color: pinned ? Brand.accent : Brand.ink,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pinned ? S.locationPinned : S.locationMissing,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                      ),
                      if (pinned)
                        Text(
                          '${_lat!.toStringAsFixed(5)}, ${_lng!.toStringAsFixed(5)}',
                          textDirection: TextDirection.ltr,
                          style: const TextStyle(fontSize: 15, color: Brand.muted),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _locating ? null : _locate,
            icon: _locating
                ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
                : const Icon(Icons.my_location_rounded),
            label: const Text(S.useMyLocation),
          ),
          const SizedBox(height: 28),
          const Text(S.addressLabel, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          TextField(
            controller: _address,
            minLines: 3,
            maxLines: 5,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(hintText: S.addressHint),
          ),
        ],
      ),
      bottomNavigationBar: ActionBar(
        child: FilledButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
              : const Text(S.save),
        ),
      ),
    );
  }
}

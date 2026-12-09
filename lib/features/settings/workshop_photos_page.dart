import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/brand.dart';
import '../../core/strings.dart';
import '../../widgets/order_photo.dart';
import '../../widgets/ui.dart';
import '../auth/auth_cubit.dart';
import '../orders/data/photo_uploader.dart';

/// Photos of the shop front and inside. Riders use the front photo to find
/// the shop; customers see them on the shop's profile.
class WorkshopPhotosPage extends StatefulWidget {
  const WorkshopPhotosPage({super.key});

  static const max = 6;

  @override
  State<WorkshopPhotosPage> createState() => _WorkshopPhotosPageState();
}

class _WorkshopPhotosPageState extends State<WorkshopPhotosPage> {
  var _busy = false;

  Future<void> _add(ImageSource source) async {
    final auth = context.read<AuthCubit>();
    final uploader = context.read<PhotoUploader>();
    final file = await ImagePicker().pickImage(source: source, maxWidth: 1600, maxHeight: 1600, imageQuality: 75);
    if (file == null || !mounted) return;
    setState(() => _busy = true);
    try {
      final url = await uploader.upload(await file.readAsBytes());
      final t = auth.state.tailor!;
      final ok = await auth.saveProfile(t.copyWith(workshopPhotos: [...t.workshopPhotos, url]));
      if (mounted && !ok) toast(context, S.saveFailed);
    } catch (_) {
      if (mounted) toast(context, S.saveFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _remove(String url) async {
    final yes = await confirm(context, title: S.removePhoto, yes: S.removePhoto, no: S.cancel, danger: true);
    if (!yes || !mounted) return;
    final auth = context.read<AuthCubit>();
    final t = auth.state.tailor!;
    await auth.saveProfile(t.copyWith(workshopPhotos: t.workshopPhotos.where((p) => p != url).toList()));
  }

  void _chooseSource() => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (c) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FilledButton.icon(
                  onPressed: () {
                    Navigator.pop(c);
                    _add(ImageSource.camera);
                  },
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: const Text(S.takePhoto),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(c);
                    _add(ImageSource.gallery);
                  },
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text(S.fromGallery),
                ),
              ],
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final photos = context.select((AuthCubit c) => c.state.tailor?.workshopPhotos ?? const <String>[]);
    final full = photos.length >= WorkshopPhotosPage.max;
    return Scaffold(
      appBar: AppBar(leading: const BackSquare(), leadingWidth: 72, title: const Text(S.photos)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          const Text(S.photosHint, style: TextStyle(fontSize: 17, color: Brand.muted)),
          const SizedBox(height: 4),
          const Text(S.maxPhotos, style: TextStyle(fontSize: 15, color: Brand.faint)),
          const SizedBox(height: 20),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            children: [
              for (final p in photos)
                Stack(
                  fit: StackFit.expand,
                  children: [
                    OrderPhoto(url: p, radius: Brand.radius),
                    PositionedDirectional(
                      top: 8,
                      end: 8,
                      child: IconButton.filled(
                        tooltip: S.removePhoto,
                        style: IconButton.styleFrom(backgroundColor: Colors.black54, minimumSize: const Size(44, 44)),
                        onPressed: () => _remove(p),
                        icon: const Icon(Icons.delete_outline_rounded, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              if (!full)
                Material(
                  color: Brand.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(Brand.radius),
                    side: const BorderSide(color: Brand.line, width: 1.5),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(Brand.radius),
                    onTap: _busy ? null : _chooseSource,
                    child: Center(
                      child: _busy
                          ? const CircularProgressIndicator()
                          : const Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CircleAvatar(
                                  radius: 26,
                                  backgroundColor: Brand.ink,
                                  child: Icon(Icons.add_a_photo_outlined, color: Brand.accent),
                                ),
                                SizedBox(height: 10),
                                Text(S.addPhoto, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                              ],
                            ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/brand.dart';
import '../../../core/jordan_phone.dart';
import '../../../core/strings.dart';
import '../../auth/auth_cubit.dart';
import '../data/orders_repository.dart';
import '../logic/new_order_cubit.dart';
import 'order_done_page.dart';

/// New order, one question per screen: name, phone, photo, notes.
class NewOrderPage extends StatelessWidget {
  const NewOrderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (c) => NewOrderCubit(
        c.read<OrdersRepository>(),
        c.read<AuthCubit>().state.tailor!,
      ),
      child: BlocConsumer<NewOrderCubit, NewOrderState>(
        listenWhen: (a, b) => a.saved == null && b.saved != null,
        listener: (context, state) => Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => OrderDonePage(order: state.saved!),
          ),
        ),
        builder: (context, state) {
          final cubit = context.read<NewOrderCubit>();
          final total = NewOrderStep.values.length;
          return PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, _) async {
              if (didPop || state.sending) return;
              if (cubit.back()) return;
              if (await _confirmLeave(context) && context.mounted) {
                Navigator.of(context).pop();
              }
            },
            child: Scaffold(
              appBar: AppBar(
                title: Text(S.stepOf(state.step.index + 1, total)),
                leading: IconButton(
                  tooltip: S.back,
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
                bottom: PreferredSize(
                  preferredSize: const Size.fromHeight(8),
                  child: LinearProgressIndicator(
                    value: (state.step.index + 1) / total,
                    minHeight: 8,
                    color: Brand.accent,
                    backgroundColor: Brand.primaryDark,
                  ),
                ),
              ),
              body: SafeArea(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: switch (state.step) {
                    NewOrderStep.name => _NameStep(
                      key: const ValueKey('name'),
                      initial: state.name,
                    ),
                    NewOrderStep.phone => _PhoneStep(
                      key: const ValueKey('phone'),
                      initial: state.phone,
                    ),
                    NewOrderStep.photo => const _PhotoStep(
                      key: ValueKey('photo'),
                    ),
                    NewOrderStep.notes => const _NotesStep(
                      key: ValueKey('notes'),
                    ),
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<bool> _confirmLeave(BuildContext context) async =>
      await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text(S.leaveAsk),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text(S.no),
            ),
            TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text(S.yes),
            ),
          ],
        ),
      ) ??
      false;
}

/// Shared layout for a step: question on top, content, one big button at the bottom.
class _StepLayout extends StatelessWidget {
  const _StepLayout({
    required this.question,
    required this.child,
    required this.button,
  });

  final String question;
  final Widget child;
  final Widget button;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  question,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 20),
                child,
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: button,
        ),
      ],
    );
  }
}

class _NameStep extends StatefulWidget {
  const _NameStep({super.key, required this.initial});
  final String initial;

  @override
  State<_NameStep> createState() => _NameStepState();
}

class _NameStepState extends State<_NameStep> {
  late final _name = TextEditingController(text: widget.initial);

  void _next() {
    if (_name.text.trim().isEmpty) return;
    context.read<NewOrderCubit>().setName(_name.text);
  }

  @override
  Widget build(BuildContext context) {
    return _StepLayout(
      question: S.askName,
      button: ListenableBuilder(
        listenable: _name,
        builder: (_, _) => FilledButton.icon(
          onPressed: _name.text.trim().isEmpty ? null : _next,
          icon: const Icon(Icons.arrow_forward),
          label: const Text(S.next),
        ),
      ),
      child: TextField(
        controller: _name,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        style: const TextStyle(fontSize: 28),
        decoration: const InputDecoration(
          hintText: S.nameHint,
          prefixIcon: Icon(Icons.person, size: 32),
        ),
        onSubmitted: (_) => _next(),
      ),
    );
  }
}

class _PhoneStep extends StatefulWidget {
  const _PhoneStep({super.key, required this.initial});
  final String? initial;

  @override
  State<_PhoneStep> createState() => _PhoneStepState();
}

class _PhoneStepState extends State<_PhoneStep> {
  late final _phone = TextEditingController(text: widget.initial);
  String? _error;

  void _next() {
    final phone = JordanPhone.normalize(_phone.text);
    if (phone == null) {
      setState(() => _error = S.badPhone);
      return;
    }
    context.read<NewOrderCubit>().setPhone(phone);
  }

  @override
  Widget build(BuildContext context) {
    return _StepLayout(
      question: S.askPhone,
      button: FilledButton.icon(
        onPressed: _next,
        icon: const Icon(Icons.arrow_forward),
        label: const Text(S.next),
      ),
      child: TextField(
        controller: _phone,
        autofocus: true,
        keyboardType: TextInputType.phone,
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center,
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[0-9٠-٩+ ]')),
        ],
        style: const TextStyle(fontSize: 34, letterSpacing: 3),
        decoration: InputDecoration(hintText: S.phoneHint, errorText: _error),
        onChanged: (_) => _error == null ? null : setState(() => _error = null),
        onSubmitted: (_) => _next(),
      ),
    );
  }
}

class _PhotoStep extends StatelessWidget {
  const _PhotoStep({super.key});

  Future<void> _pick(BuildContext context, ImageSource source) async {
    final cubit = context.read<NewOrderCubit>();
    final file = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1280,
      maxHeight: 1280,
      imageQuality: 70,
    );
    if (file != null) cubit.setPhoto(await file.readAsBytes());
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<NewOrderCubit>().state;
    final photo = state.photo;
    return _StepLayout(
      question: S.askPhoto,
      button: FilledButton.icon(
        onPressed: photo == null
            ? null
            : context.read<NewOrderCubit>().photoDone,
        icon: const Icon(Icons.arrow_forward),
        label: const Text(S.next),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (photo == null)
            SizedBox(
              height: 260,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: Brand.primary.withValues(alpha: 0.08),
                  foregroundColor: Brand.primary,
                  side: const BorderSide(color: Brand.primary, width: 3),
                ),
                onPressed: () => _pick(context, ImageSource.camera),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.photo_camera, size: 96),
                    SizedBox(height: 12),
                    Text(S.takePhoto, style: TextStyle(fontSize: 28)),
                  ],
                ),
              ),
            )
          else ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Image.memory(photo, height: 320, fit: BoxFit.cover),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => _pick(context, ImageSource.camera),
              icon: const Icon(Icons.photo_camera),
              label: const Text(S.retakePhoto),
            ),
          ],
          const SizedBox(height: 16),
          TextButton.icon(
            onPressed: () => _pick(context, ImageSource.gallery),
            icon: const Icon(Icons.photo_library, size: 28),
            label: const Text(S.fromGallery),
          ),
        ],
      ),
    );
  }
}

class _NotesStep extends StatelessWidget {
  const _NotesStep({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<NewOrderCubit>();
    final state = context.watch<NewOrderCubit>().state;
    final canSend = state.notes.isNotEmpty && !state.sending;
    return _StepLayout(
      question: S.askNotes,
      button: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (state.failed)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                S.sendFailed,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 19, color: Colors.red.shade800),
              ),
            ),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: Brand.success),
            onPressed: canSend ? cubit.submit : null,
            icon: state.sending
                ? const SizedBox.square(
                    dimension: 28,
                    child: CircularProgressIndicator(),
                  )
                : const Icon(Icons.check_circle),
            label: Text(state.sending ? S.sending : S.send),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 12,
            children: [
              for (final note in S.quickNotes)
                FilterChip(
                  label: Text(note),
                  labelStyle: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 12,
                  ),
                  selected: state.quickNotes.contains(note),
                  selectedColor: Brand.accent.withValues(alpha: 0.35),
                  showCheckmark: true,
                  onSelected: (_) => cubit.toggleQuickNote(note),
                ),
            ],
          ),
          const SizedBox(height: 20),
          TextField(
            minLines: 3,
            maxLines: 6,
            style: const TextStyle(fontSize: 22),
            decoration: const InputDecoration(hintText: S.notesHint),
            onChanged: cubit.setExtraNotes,
          ),
        ],
      ),
    );
  }
}

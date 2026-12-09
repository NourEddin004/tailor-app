import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/brand.dart';
import '../../../core/jordan_phone.dart';
import '../../../core/strings.dart';
import '../../../widgets/ui.dart';
import '../../auth/auth_cubit.dart';
import '../data/orders_repository.dart';
import '../logic/new_order_cubit.dart';
import 'order_done_page.dart';

/// New order, one question per screen: name, phone, photo, then the work.
class NewOrderPage extends StatelessWidget {
  const NewOrderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (c) => NewOrderCubit(c.read<OrdersRepository>(), c.read<AuthCubit>().state.tailor!),
      child: BlocConsumer<NewOrderCubit, NewOrderState>(
        listenWhen: (a, b) => a.saved == null && b.saved != null,
        listener: (context, state) => Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(builder: (_) => OrderDonePage(order: state.saved!)),
        ),
        builder: (context, state) {
          final cubit = context.read<NewOrderCubit>();
          final total = NewOrderStep.values.length;
          return PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, _) async {
              if (didPop || state.sending) return;
              if (cubit.back()) return;
              final leave = await confirm(context, title: S.leaveAsk, body: S.leaveBody, yes: S.yes, danger: true);
              if (leave && context.mounted) Navigator.of(context).pop();
            },
            child: Scaffold(
              appBar: AppBar(
                leading: const BackSquare(),
                leadingWidth: 72,
                title: Text(S.stepOf(state.step.index + 1, total),
                    style: const TextStyle(fontFamily: 'Plex', fontSize: 17, fontWeight: FontWeight.w500, color: Brand.muted)),
                bottom: PreferredSize(
                  preferredSize: const Size.fromHeight(12),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                    child: Row(
                      children: [
                        for (var i = 0; i < total; i++) ...[
                          if (i > 0) const SizedBox(width: 6),
                          Expanded(
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              height: 4,
                              decoration: BoxDecoration(
                                color: i < state.step.index
                                    ? Brand.ink
                                    : i == state.step.index
                                        ? Brand.accent
                                        : Brand.line,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              body: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: switch (state.step) {
                  NewOrderStep.name => _NameStep(key: const ValueKey('name'), initial: state.name),
                  NewOrderStep.phone => _PhoneStep(key: const ValueKey('phone'), initial: state.phone),
                  NewOrderStep.photo => const _PhotoStep(key: ValueKey('photo')),
                  NewOrderStep.notes => const _NotesStep(key: ValueKey('notes')),
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Question at the top, content, one big button at the bottom.
class _StepLayout extends StatelessWidget {
  const _StepLayout({required this.question, this.hint, required this.child, required this.button});

  final String question;
  final String? hint;
  final Widget child;
  final Widget button;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(question, style: Theme.of(context).textTheme.headlineMedium),
                if (hint != null) ...[
                  const SizedBox(height: 6),
                  Text(hint!, style: Theme.of(context).textTheme.bodyMedium),
                ],
                const SizedBox(height: 24),
                child,
              ],
            ),
          ),
        ),
        ActionBar(child: button),
      ],
    );
  }
}

class _NextButton extends StatelessWidget {
  const _NextButton({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => FilledButton.icon(
        onPressed: onPressed,
        iconAlignment: IconAlignment.end,
        icon: const Icon(Icons.arrow_forward_rounded),
        label: const Text(S.next),
      );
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
        builder: (_, _) => _NextButton(onPressed: _name.text.trim().isEmpty ? null : _next),
      ),
      child: TextField(
        controller: _name,
        autofocus: true,
        textInputAction: TextInputAction.next,
        style: const TextStyle(fontSize: 24, color: Brand.ink),
        decoration: const InputDecoration(hintText: S.nameHint),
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
  final _focus = FocusNode();
  String? _error;

  @override
  void initState() {
    super.initState();
    // autofocus alone loses the race with the step animation.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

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
      hint: S.phoneWhy,
      button: _NextButton(onPressed: _next),
      child: TextField(
        controller: _phone,
        focusNode: _focus,
        keyboardType: TextInputType.phone,
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center,
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9٠-٩+ ]'))],
        style: const TextStyle(fontSize: 30, letterSpacing: 3, color: Brand.ink),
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
    final file = await ImagePicker().pickImage(source: source, maxWidth: 1280, maxHeight: 1280, imageQuality: 70);
    if (file != null) cubit.setPhoto(await file.readAsBytes());
  }

  @override
  Widget build(BuildContext context) {
    final photo = context.watch<NewOrderCubit>().state.photo;
    return _StepLayout(
      question: S.askPhoto,
      hint: S.photoWhy,
      button: _NextButton(onPressed: photo == null ? null : context.read<NewOrderCubit>().photoDone),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (photo == null)
            Panel(
              onTap: () => _pick(context, ImageSource.camera),
              padding: EdgeInsets.zero,
              child: SizedBox(
                height: 260,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 96,
                      height: 96,
                      decoration: const BoxDecoration(color: Brand.ink, shape: BoxShape.circle),
                      child: const Icon(Icons.photo_camera_rounded, size: 44, color: Colors.white),
                    ),
                    const SizedBox(height: 16),
                    const Text(S.takePhoto, style: TextStyle(fontSize: 21, fontWeight: FontWeight.w600, color: Brand.ink)),
                  ],
                ),
              ),
            )
          else ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(Brand.radius),
              child: Image.memory(photo, height: 300, fit: BoxFit.cover),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => _pick(context, ImageSource.camera),
              icon: const Icon(Icons.photo_camera_outlined),
              label: const Text(S.retakePhoto),
            ),
          ],
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: () => _pick(context, ImageSource.gallery),
            icon: const Icon(Icons.photo_library_outlined, size: 24),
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
    const label = TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Brand.ink);
    return _StepLayout(
      question: S.askNotes,
      button: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (state.failed)
            const Padding(
              padding: EdgeInsets.only(bottom: 10),
              child: Text(S.sendFailed, textAlign: TextAlign.center, style: TextStyle(fontSize: 17, color: Brand.danger)),
            ),
          FilledButton.icon(
            onPressed: canSend ? cubit.submit : null,
            icon: state.sending
                ? const SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 3, color: Colors.white))
                : const Icon(Icons.check_rounded),
            label: Text(state.sending ? S.sending : S.send),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final note in S.quickNotes)
                _Choice(label: note, selected: state.quickNotes.contains(note), onTap: () => cubit.toggleQuickNote(note)),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            minLines: 2,
            maxLines: 5,
            style: const TextStyle(fontSize: 19, color: Brand.ink),
            decoration: const InputDecoration(hintText: S.notesHint),
            onChanged: cubit.setExtraNotes,
          ),
          const SizedBox(height: 24),
          const Text(S.dueLabel, style: label),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < S.dueOptions.length; i++)
                _Choice(
                  label: S.dueOptions[i],
                  selected: state.dueInDays == S.dueDays[i],
                  onTap: () => cubit.setDue(S.dueDays[i]),
                  radio: true,
                ),
            ],
          ),
          const SizedBox(height: 24),
          const Text(S.priceLabel, style: label),
          const SizedBox(height: 10),
          SizedBox(
            width: 180,
            child: TextField(
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              textDirection: TextDirection.ltr,
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.٠-٩]'))],
              style: const TextStyle(fontSize: 22, color: Brand.ink),
              decoration: const InputDecoration(
                hintText: S.priceHint,
                suffixText: 'د.أ',
                suffixStyle: TextStyle(fontSize: 18, color: Brand.muted),
              ),
              onChanged: cubit.setPrice,
            ),
          ),
        ],
      ),
    );
  }
}

/// A tappable option. Same width on and off (the mark is always there),
/// so nothing moves when the tailor taps.
class _Choice extends StatelessWidget {
  const _Choice({required this.label, required this.selected, required this.onTap, this.radio = false});

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool radio;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(14);
    return Material(
      color: selected ? Brand.ink : Brand.surface,
      shape: RoundedRectangleBorder(
        borderRadius: r,
        side: BorderSide(color: selected ? Brand.ink : Brand.line, width: 1.5),
      ),
      child: InkWell(
        borderRadius: r,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 54),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                selected
                    ? (radio ? Icons.radio_button_checked_rounded : Icons.check_circle_rounded)
                    : Icons.radio_button_unchecked_rounded,
                size: 22,
                color: selected ? Brand.accent : Brand.faint,
              ),
              const SizedBox(width: 8),
              Text(label,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: selected ? Colors.white : Brand.ink)),
            ],
          ),
        ),
      ),
    );
  }
}

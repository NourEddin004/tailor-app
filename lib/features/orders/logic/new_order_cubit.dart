import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart' show DateUtils;

import '../../auth/tailor.dart';
import '../data/order.dart';
import '../data/orders_repository.dart';

/// The four steps of a new order. One question per screen.
enum NewOrderStep { name, phone, photo, notes }

class NewOrderState extends Equatable {
  const NewOrderState({
    this.step = NewOrderStep.name,
    this.name = '',
    this.phone,
    this.photo,
    this.quickNotes = const {},
    this.extraNotes = '',
    this.dueInDays,
    this.price = '',
    this.sending = false,
    this.failed = false,
    this.saved,
  });

  final NewOrderStep step;
  final String name;
  final String? phone;
  final Uint8List? photo;
  final Set<String> quickNotes;
  final String extraNotes;

  /// Days from today the customer was promised; null when not chosen.
  final int? dueInDays;
  final String price;
  final bool sending;
  final bool failed;
  final TailorOrder? saved;

  String get notes => [
    ...quickNotes,
    if (extraNotes.trim().isNotEmpty) extraNotes.trim(),
  ].join('، ');

  NewOrderState copyWith({
    NewOrderStep? step,
    String? name,
    String? phone,
    Uint8List? photo,
    Set<String>? quickNotes,
    String? extraNotes,
    int? Function()? dueInDays,
    String? price,
    bool? sending,
    bool? failed,
    TailorOrder? saved,
  }) => NewOrderState(
    step: step ?? this.step,
    name: name ?? this.name,
    phone: phone ?? this.phone,
    photo: photo ?? this.photo,
    quickNotes: quickNotes ?? this.quickNotes,
    extraNotes: extraNotes ?? this.extraNotes,
    dueInDays: dueInDays == null ? this.dueInDays : dueInDays(),
    price: price ?? this.price,
    sending: sending ?? this.sending,
    failed: failed ?? this.failed,
    saved: saved ?? this.saved,
  );

  @override
  List<Object?> get props => [
    step,
    name,
    phone,
    photo,
    quickNotes,
    extraNotes,
    dueInDays,
    price,
    sending,
    failed,
    saved,
  ];
}

class NewOrderCubit extends Cubit<NewOrderState> {
  NewOrderCubit(this._repo, this._tailor) : super(const NewOrderState());

  final OrdersRepository _repo;
  final Tailor _tailor;

  void setName(String name) =>
      emit(state.copyWith(name: name.trim(), step: NewOrderStep.phone));

  void setPhone(String phone) =>
      emit(state.copyWith(phone: phone, step: NewOrderStep.photo));

  void setPhoto(Uint8List bytes) => emit(state.copyWith(photo: bytes));

  void photoDone() => emit(state.copyWith(step: NewOrderStep.notes));

  void toggleQuickNote(String note) {
    final notes = {...state.quickNotes};
    notes.contains(note) ? notes.remove(note) : notes.add(note);
    emit(state.copyWith(quickNotes: notes));
  }

  void setExtraNotes(String text) => emit(state.copyWith(extraNotes: text));

  /// Tapping the chosen day again clears it.
  void setDue(int days) =>
      emit(state.copyWith(dueInDays: () => state.dueInDays == days ? null : days));

  void setPrice(String price) => emit(state.copyWith(price: price.trim()));

  /// Goes one step back. Returns false on the first step (leave the screen).
  bool back() {
    if (state.step == NewOrderStep.name) return false;
    emit(state.copyWith(step: NewOrderStep.values[state.step.index - 1]));
    return true;
  }

  Future<void> submit() async {
    emit(state.copyWith(sending: true, failed: false));
    try {
      final order = await _repo.create(
        _tailor,
        OrderDraft(
          customerName: state.name,
          customerPhone: state.phone!,
          photoBytes: state.photo,
          notes: state.notes,
          dueDate: state.dueInDays == null
              ? null
              : DateUtils.dateOnly(DateTime.now()).add(Duration(days: state.dueInDays!)),
          price: state.price.isEmpty ? null : state.price,
        ),
      );
      emit(state.copyWith(sending: false, saved: order));
    } catch (_) {
      emit(state.copyWith(sending: false, failed: true));
    }
  }
}

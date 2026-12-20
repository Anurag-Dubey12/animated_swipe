import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/divine_colors.dart';
import '../../../../core/widgets/common.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/sankalp.dart';
import '../cubit/sankalp_cubit.dart';

Future<SankalpStartResult?> showNewSankalpSheet(BuildContext context) {
  final cubit = context.read<SankalpCubit>();
  return showModalBottomSheet<SankalpStartResult>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (_) => BlocProvider.value(value: cubit, child: const _NewSankalpSheet()),
  );
}

class _NewSankalpSheet extends StatefulWidget {
  const _NewSankalpSheet();

  @override
  State<_NewSankalpSheet> createState() => _NewSankalpSheetState();
}

class _NewSankalpSheetState extends State<_NewSankalpSheet> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _target = TextEditingController(text: '108');
  final _days = TextEditingController(text: '21');
  SankalpKind _kind = SankalpKind.jaap;
  bool _custom = false;

  @override
  void dispose() {
    _title.dispose();
    _target.dispose();
    _days.dispose();
    super.dispose();
  }

  Future<void> _start(Future<SankalpStartResult> Function() run) async {
    final r = await run();
    if (mounted && r != SankalpStartResult.invalid) Navigator.pop(context, r);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final cubit = context.read<SankalpCubit>();
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.8,
        maxChildSize: 0.95,
        builder: (context, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            Text(l.newSankalp, style: AppTypography.script(l.newSankalp, size: 24, weight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(l.sankalpSubtitle, style: context.text.bodyMedium?.copyWith(color: context.colors.onSurfaceVariant)),
            SegmentedButton<bool>(
              style: const ButtonStyle(visualDensity: VisualDensity.compact),
              segments: [
                ButtonSegment(value: false, label: Text(l.templates)),
                ButtonSegment(value: true, label: Text(l.customSankalp)),
              ],
              selected: {_custom},
              onSelectionChanged: (v) => setState(() => _custom = v.first),
            ).paddedTop(16),
            const SizedBox(height: 12),
            if (!_custom)
              for (final t in SankalpTemplate.all)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: DivineCard(
                    padding: EdgeInsets.zero,
                    onTap: () => _start(() => cubit.startTemplate(t)),
                    child: ListTile(
                      leading: Text(t.emoji, style: const TextStyle(fontSize: 28)),
                      title: Text(t.title, style: AppTypography.script(t.title, size: 15, weight: FontWeight.w700)),
                      subtitle: Text(t.subtitle),
                      trailing: const Icon(Icons.add_circle_outline_rounded),
                    ),
                  ),
                )
            else
              Form(
                key: _form,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _title,
                      textCapitalization: TextCapitalization.sentences,
                      maxLength: 60,
                      decoration: InputDecoration(labelText: l.sankalpName),
                      validator: (v) => (v ?? '').trim().isEmpty ? l.sankalpName : null,
                    ),
                    DropdownButtonFormField<SankalpKind>(
                      initialValue: _kind,
                      decoration: const InputDecoration(),
                      items: [
                        DropdownMenuItem(value: SankalpKind.jaap, child: Text('📿 ${l.naamJaap}')),
                        DropdownMenuItem(value: SankalpKind.paath, child: Text('📖 ${l.chalisa} / ${l.stotra}')),
                        DropdownMenuItem(value: SankalpKind.likhit, child: Text('✍️ ${l.likhitJaap}')),
                        const DropdownMenuItem(value: SankalpKind.vrat, child: Text('🌙 Vrat')),
                        DropdownMenuItem(value: SankalpKind.custom, child: Text('🎯 ${l.sankalp}')),
                      ],
                      onChanged: (v) => setState(() => _kind = v ?? _kind),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: _number(_target, l.howMany, 1, 10000000)),
                        const SizedBox(width: 12),
                        Expanded(child: _number(_days, l.inHowManyDays, 1, 1100)),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () {
                          if (!_form.currentState!.validate()) return;
                          _start(() => cubit.start(
                                title: _title.text,
                                kind: _kind,
                                target: int.parse(_target.text),
                                days: int.parse(_days.text),
                              ));
                        },
                        child: Text(l.takeSankalp),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _number(TextEditingController c, String label, int min, int max) => TextFormField(
        controller: c,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(8)],
        decoration: InputDecoration(labelText: label),
        validator: (v) {
          final n = int.tryParse(v ?? '');
          return n == null || n < min || n > max ? '$min – $max' : null;
        },
      );
}

extension on Widget {
  Widget paddedTop(double v) => Padding(padding: EdgeInsets.only(top: v), child: this);
}

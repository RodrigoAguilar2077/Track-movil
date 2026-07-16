import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../theme/app_colors.dart';
import '../widgets/common.dart';

class FamilyScreen extends StatelessWidget {
  const FamilyScreen({super.key, required this.state});

  final AppState state;

  void _openAddSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => AddFamilySheet(state: state),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
          children: [
            ScreenHeader(
              title: 'Familia',
              subtitle: 'Gestiona quién ve tu ubicación',
              trailing: InkWell(
                onTap: () => _openAddSheet(context),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Icon(Icons.add, color: AppColors.text, size: 20),
                ),
              ),
            ),
            if (state.family.isEmpty)
              const EmptyState(
                icon: Icons.group_outlined,
                text: 'Aún no has agregado familiares.\nToca "Agregar familiar" para invitar a alguien.',
              )
            else
              ...state.family.map((m) => FamilyRow(member: m)),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _openAddSheet(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                icon: const Icon(Icons.add),
                label: const Text('Agregar familiar', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        );
      },
    );
  }
}

class AddFamilySheet extends StatefulWidget {
  const AddFamilySheet({super.key, required this.state});

  final AppState state;

  @override
  State<AddFamilySheet> createState() => _AddFamilySheetState();
}

class _AddFamilySheetState extends State<AddFamilySheet> {
  final _nameCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();
  String _relation = 'Mamá';
  Color _color = AppColors.memberColors.first;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _contactCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Escribe un nombre para continuar')),
      );
      return;
    }
    widget.state.addFamilyMember(name, _relation, _color);
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$name fue invitado correctamente')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(4)),
              ),
            ),
            const Text('Agregar familiar',
                style: TextStyle(color: AppColors.text, fontSize: 17, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            _FieldLabel('Nombre'),
            TextField(
              controller: _nameCtrl,
              style: const TextStyle(color: AppColors.text),
              decoration: _inputDecoration('Ej. Mamá'),
            ),
            const SizedBox(height: 12),
            _FieldLabel('Parentesco'),
            DropdownButtonFormField<String>(
              value: _relation,
              dropdownColor: AppColors.surface2,
              style: const TextStyle(color: AppColors.text),
              decoration: _inputDecoration(null),
              items: ['Mamá', 'Papá', 'Hijo/a', 'Pareja', 'Otro']
                  .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                  .toList(),
              onChanged: (v) => setState(() => _relation = v ?? _relation),
            ),
            const SizedBox(height: 12),
            _FieldLabel('Invitar por'),
            TextField(
              controller: _contactCtrl,
              style: const TextStyle(color: AppColors.text),
              decoration: _inputDecoration('Correo o número de teléfono'),
            ),
            const SizedBox(height: 12),
            _FieldLabel('Color en el mapa'),
            const SizedBox(height: 6),
            Row(
              children: AppColors.memberColors.map((c) {
                final selected = c.value == _color.value;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: InkWell(
                    onTap: () => setState(() => _color = c),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: c,
                        shape: BoxShape.circle,
                        border: Border.all(color: selected ? Colors.white : Colors.transparent, width: 2),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                icon: const Icon(Icons.send),
                label: const Text('Enviar invitación', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(text, style: const TextStyle(color: AppColors.text2, fontSize: 12)),
    );
  }
}

InputDecoration _inputDecoration(String? hint) {
  return InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: AppColors.text3),
    filled: true,
    fillColor: AppColors.surface2,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: AppColors.border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: AppColors.border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: AppColors.primary),
    ),
  );
}

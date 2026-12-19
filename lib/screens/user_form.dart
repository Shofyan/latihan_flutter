import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../services/user_api.dart';

class UserForm extends StatefulWidget {
  const UserForm({super.key, required this.api, this.user});
  final UserApi api;
  final AppUser? user;
  @override
  State<UserForm> createState() => _UserFormState();
}

class _UserFormState extends State<UserForm> {
  final _form = GlobalKey<FormState>();
  late final _id = TextEditingController(text: widget.user?.id.toString());
  late final _nama = TextEditingController(text: widget.user?.nama);
  late final _email = TextEditingController(text: widget.user?.email);
  late final _umur = TextEditingController(text: widget.user?.umur?.toString());
  late final _saldo = TextEditingController(
    text: widget.user?.saldo.toString() ?? '0',
  );
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    for (final controller in [_id, _nama, _email, _umur, _saldo]) {
      controller.dispose();
    }
    super.dispose();
  }

  String? _integer(String? value, {bool optional = false, int min = 0}) {
    if (optional && (value ?? '').trim().isEmpty) return null;
    final number = int.tryParse((value ?? '').trim());
    return number == null || number < min || number > 2147483647
        ? 'Masukkan bilangan bulat $min–2147483647.'
        : null;
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final user = AppUser(
      id: int.parse(_id.text.trim()),
      nama: _nama.text,
      email: _email.text,
      umur: int.tryParse(_umur.text.trim()),
      saldo: double.tryParse(_saldo.text.trim()) ?? 0,
    );
    try {
      if (widget.user == null) {
        await widget.api.createUser(user);
      } else {
        await widget.api.updateUser(user);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) {
        setState(() {
          _error = error.toString();
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_saving,
    child: AlertDialog(
      title: Text(widget.user == null ? 'Tambah user' : 'Edit user'),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Form(
            key: _form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _id,
                  enabled: !_saving && widget.user == null,
                  decoration: const InputDecoration(
                    labelText: 'ID',
                    helperText: 'ID unik, diisi manual dan tidak dapat diubah.',
                  ),
                  keyboardType: TextInputType.number,
                  validator: (v) => _integer(v, min: 1),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _nama,
                  enabled: !_saving,
                  decoration: const InputDecoration(labelText: 'Nama'),
                  textCapitalization: TextCapitalization.words,
                  validator: (v) => v == null || v.trim().isEmpty
                      ? 'Nama wajib diisi.'
                      : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _email,
                  enabled: !_saving,
                  decoration: const InputDecoration(labelText: 'Email'),
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) =>
                      !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                          .hasMatch((v ?? '').trim())
                      ? 'Format email tidak valid.'
                      : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _umur,
                  enabled: !_saving,
                  decoration: const InputDecoration(
                    labelText: 'Umur (opsional)',
                  ),
                  keyboardType: TextInputType.number,
                  validator: (v) => _integer(v, optional: true),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _saldo,
                  enabled: !_saving,
                  decoration: const InputDecoration(
                    labelText: 'Saldo',
                    helperText:
                        'Gunakan titik untuk desimal. Kosong berarti 0.',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: (v) {
                    if ((v ?? '').trim().isEmpty) return null;
                    final number = double.tryParse(v!.trim());
                    return number == null ||
                            !number.isFinite ||
                            number < 0 ||
                            number > 3.4028234663852886e38
                        ? 'Masukkan saldo positif atau nol dalam rentang REAL.'
                        : null;
                  },
                ),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Text(
                      _error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(_saving ? 'Menyimpan…' : 'Simpan'),
        ),
      ],
    ),
  );
}

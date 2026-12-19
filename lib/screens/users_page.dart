import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../services/user_api.dart';
import 'user_form.dart';

class UsersPage extends StatefulWidget {
  const UsersPage({super.key, this.api});
  final UserApi? api;
  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  late final _api = widget.api ?? UserApi();
  List<AppUser> _users = [];
  bool _loading = true;
  bool _deleting = false;
  String? _error;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    if (widget.api == null) _api.close();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final users = await _api.getUsers();
      if (mounted) setState(() => _users = users);
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _edit([AppUser? user]) async {
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => UserForm(api: _api, user: user),
    );
    if (saved == true && mounted) {
      _message(
        user == null
            ? 'User berhasil ditambahkan.'
            : 'User berhasil diperbarui.',
      );
      await _load();
    }
  }

  Future<void> _delete(AppUser user) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus user?'),
        content: Text(
          'Data ${user.nama} (ID ${user.id}) akan dihapus permanen.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _deleting = true);
    try {
      await _api.deleteUser(user.id);
      if (mounted) {
        _message('User berhasil dihapus.');
        await _load();
      }
    } catch (error) {
      if (mounted) _message(error.toString());
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _users
        .where(
          (user) => '${user.id} ${user.nama} ${user.email}'
              .toLowerCase()
              .contains(_query),
        )
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola User'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: _loading || _deleting ? null : _load,
            icon: const Icon(Icons.refresh),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _loading || _deleting ? null : () => _edit(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah user'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                Text(
                  'Direktori pengguna',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 6),
                const Text('Kelola data pengguna dari API latihan-node.'),
                const SizedBox(height: 20),
                TextField(
                  decoration: const InputDecoration(
                    hintText: 'Cari nama, email, atau ID',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (value) =>
                      setState(() => _query = value.trim().toLowerCase()),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: _loading
                      ? const Center(child: CircularProgressIndicator())
                      : _error != null
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.cloud_off, size: 40),
                              const SizedBox(height: 12),
                              Text(_error!, textAlign: TextAlign.center),
                              const SizedBox(height: 12),
                              FilledButton(
                                onPressed: _load,
                                child: const Text('Coba lagi'),
                              ),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _load,
                          child: ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.only(bottom: 100),
                            children: [
                              Text(
                                '${_users.length} pengguna • ${filtered.length} ditampilkan',
                              ),
                              const SizedBox(height: 12),
                              if (filtered.isEmpty)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 48,
                                  ),
                                  child: Text(
                                    _users.isEmpty
                                        ? 'Belum ada user. Tambahkan user pertama Anda.'
                                        : 'Tidak ada user yang cocok.',
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              for (final user in filtered)
                                Card(
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            CircleAvatar(
                                              child: Text(
                                                user.nama.isEmpty
                                                    ? '?'
                                                    : user.nama.characters.first
                                                          .toUpperCase(),
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Text(
                                                user.nama,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .titleMedium,
                                              ),
                                            ),
                                            IconButton(
                                              tooltip: 'Edit ${user.nama}',
                                              onPressed: _deleting
                                                  ? null
                                                  : () => _edit(user),
                                              icon: const Icon(
                                                Icons.edit_outlined,
                                              ),
                                            ),
                                            IconButton(
                                              tooltip: 'Hapus ${user.nama}',
                                              onPressed: _deleting
                                                  ? null
                                                  : () => _delete(user),
                                              icon: Icon(
                                                Icons.delete_outline,
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .error,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        SelectableText(user.email),
                                        const SizedBox(height: 12),
                                        Wrap(
                                          spacing: 20,
                                          runSpacing: 6,
                                          children: [
                                            Text('ID: ${user.id}'),
                                            Text(
                                              'Umur: ${user.umur == null ? '—' : '${user.umur} tahun'}',
                                            ),
                                            Text(
                                              'Saldo: Rp ${user.saldo.toStringAsFixed(2)}',
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

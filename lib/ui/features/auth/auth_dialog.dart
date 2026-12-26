import 'package:material_ui/material_ui.dart';
import 'package:sarana_hijau/ui/core/theme/app_theme.dart';
import 'package:sarana_hijau/ui/core/widgets/shared_widgets.dart';
import 'package:sarana_hijau/ui/state/app_view_model.dart';

Future<void> showAuthDialog(BuildContext context, AppViewModel viewModel) {
  return showDialog<void>(
    context: context,
    builder: (context) => _AuthDialog(viewModel: viewModel),
  );
}

class _AuthDialog extends StatefulWidget {
  const _AuthDialog({required this.viewModel});

  final AppViewModel viewModel;

  @override
  State<_AuthDialog> createState() => _AuthDialogState();
}

class _AuthDialogState extends State<_AuthDialog> {
  bool _isRegister = false;
  bool _loading = false;
  String _selectedRole = 'customer';
  String? _error;

  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    final String? err;
    if (_isRegister) {
      err = await widget.viewModel.registerWithEmail(
        email: _emailCtrl.text,
        password: _passwordCtrl.text,
        displayName: _nameCtrl.text.isEmpty ? 'Mitra Tani' : _nameCtrl.text,
        role: _selectedRole,
      );
    } else {
      err = await widget.viewModel.signInWithEmail(
        _emailCtrl.text,
        _passwordCtrl.text,
      );
    }

    if (!mounted) return;
    setState(() {
      _loading = false;
      _error = err;
    });

    if (err == null) {
      Navigator.of(context).pop();
      showAppToast(
        context,
        _isRegister ? 'Akun berhasil dibuat & masuk!' : 'Berhasil masuk!',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.viewModel.currentUser;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: user != null
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Akun Sarana Hijau',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.forestSlate,
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: AppColors.primaryLeafGreen,
                        child: Text(
                          widget.viewModel.accountInitials,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      title: Text(
                        user.displayName,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        user.isAnonymous
                            ? 'Mode Tamu • Peran: ${user.role}'
                            : '${user.email} • Peran: ${user.role}',
                      ),
                    ),
                    const SizedBox(height: 12),
                    StatusPill(
                      label: widget.viewModel.isCloudSynced
                          ? '● Cloud Firestore Real-time Aktif'
                          : '● Mode Sinkronisasi Lokal',
                      backgroundColor: widget.viewModel.isCloudSynced
                          ? AppColors.softGreen
                          : AppColors.softGold,
                      textColor: widget.viewModel.isCloudSynced
                          ? AppColors.primaryLeafGreen
                          : AppColors.harvestGoldText,
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: () async {
                        await widget.viewModel.signOut();
                        if (!context.mounted) return;
                        Navigator.of(context).pop();
                        showAppToast(context, 'Anda telah keluar.');
                      },
                      icon: const Icon(Icons.logout_rounded, size: 18),
                      label: const Text('Keluar Akun'),
                    ),
                  ],
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _isRegister ? 'Daftar Akun Baru' : 'Masuk Sarana Hijau',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.forestSlate,
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (_isRegister) ...[
                      TextField(
                        controller: _nameCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Nama Lengkap / Kelompok Tani',
                        ),
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedRole,
                        decoration: const InputDecoration(
                          labelText: 'Daftar Sebagai',
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'customer',
                            child: Text('Customer (Petani / Pengepul)'),
                          ),
                          DropdownMenuItem(
                            value: 'driver',
                            child: Text('Mitra Driver / Vendor'),
                          ),
                        ],
                        onChanged: (v) {
                          if (v != null) setState(() => _selectedRole = v);
                        },
                      ),
                      const SizedBox(height: 10),
                    ],
                    TextField(
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(labelText: 'Email'),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _passwordCtrl,
                      obscureText: true,
                      decoration: const InputDecoration(labelText: 'Password'),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        _error!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFFD14343),
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    ElevatedButton(
                      onPressed: _loading ? null : _submit,
                      child: Text(
                        _loading
                            ? 'Memproses...'
                            : _isRegister
                                ? 'Daftar Sekarang'
                                : 'Masuk',
                      ),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton(
                      onPressed: _loading
                          ? null
                          : () async {
                              setState(() => _loading = true);
                              final err =
                                  await widget.viewModel.signInAsGuest();
                              if (!context.mounted) return;
                              setState(() {
                                _loading = false;
                                _error = err;
                              });
                              if (err == null) {
                                Navigator.of(context).pop();
                                showAppToast(
                                  context,
                                  'Masuk sebagai Tamu berhasil!',
                                );
                              }
                            },
                      child: const Text('Masuk Cepat (Tamu)'),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => setState(() {
                        _isRegister = !_isRegister;
                        _error = null;
                      }),
                      child: Text(
                        _isRegister
                            ? 'Sudah punya akun? Masuk di sini'
                            : 'Belum punya akun? Daftar gratis',
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

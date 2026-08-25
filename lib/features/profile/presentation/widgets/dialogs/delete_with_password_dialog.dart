import 'package:flutter/material.dart';

/// Dialog hapus akun dengan password.
class DeleteWithPasswordDialog extends StatefulWidget {
  final Future<void> Function(String password) onConfirm;

  const DeleteWithPasswordDialog({super.key, required this.onConfirm});

  @override
  State<DeleteWithPasswordDialog> createState() =>
      _DeleteWithPasswordDialogState();
}

class _DeleteWithPasswordDialogState extends State<DeleteWithPasswordDialog> {
  final _controller = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Row(
        children: [
          Icon(
            Icons.delete_forever_rounded,
            color: Color(0xFF880E4F),
            size: 28,
          ),
          SizedBox(width: 12),
          Text(
            'Hapus Akun?',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Masukkan password Anda untuk mengkonfirmasi penghapusan akun. Semua data akan dihapus permanen dan tidak dapat dikembalikan.',
            style: TextStyle(fontSize: 15),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            obscureText: _obscure,
            enabled: !_loading,
            decoration: InputDecoration(
              labelText: 'Password',
              hintText: 'Masukkan password Anda',
              errorText: _error,
              prefixIcon: const Icon(Icons.lock_outline_rounded),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscure
                      ? Icons.visibility_off_rounded
                      : Icons.visibility_rounded,
                ),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _loading ? null : () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _loading
              ? null
              : () async {
                  final password = _controller.text.trim();
                  if (password.isEmpty) {
                    setState(() => _error = 'Password tidak boleh kosong');
                    return;
                  }
                  setState(() {
                    _loading = true;
                    _error = null;
                  });
                  try {
                    await widget.onConfirm(password);
                    if (mounted) {
                      Navigator.pop(context);
                    }
                  } catch (e) {
                    if (mounted) {
                      setState(() {
                        _loading = false;
                        final errStr = e.toString().toLowerCase();
                        if (errStr.contains('wrong-password') ||
                            errStr.contains('invalid-credential') ||
                            errStr.contains('invalid_login_credentials')) {
                          _error = 'Password salah. Silakan coba lagi.';
                        } else if (errStr.contains('too-many-requests')) {
                          _error = 'Terlalu banyak percobaan. Coba lagi nanti.';
                        } else {
                          _error = 'Gagal memverifikasi password. Coba lagi.';
                        }
                      });
                    }
                  }
                },
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF880E4F),
            disabledBackgroundColor: const Color(
              0xFF880E4F,
            ).withValues(alpha: 0.5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: _loading
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Hapus'),
        ),
      ],
    );
  }
}

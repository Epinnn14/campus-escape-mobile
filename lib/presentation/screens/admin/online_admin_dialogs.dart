part of 'online_admin_screen.dart';

// Panel admin online: tampilan sesi berakhir / error dan dialog (teks, acara baru).

class _SessionEnded extends StatelessWidget {
  final VoidCallback onLogin;
  const _SessionEnded({required this.onLogin});

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_outline_rounded, size: 40, color: AppColors.textMuted),
              const SizedBox(height: AppSpacing.sm),
              Text('Sesi admin berakhir.', style: AppTypography.bodyMd),
              const SizedBox(height: AppSpacing.md),
              PrimaryButton(label: 'Login lagi', icon: Icons.login_rounded, onPressed: onLogin),
            ],
          ),
        ),
      );
}

class _ErrorBox extends StatelessWidget {
  final String text;
  const _ErrorBox(this.text);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(AppSpacing.screenH),
        child: StatusBanner(text: text, kind: BannerKind.danger),
      );
}

/// Dialog teks sederhana (ganti nama acara). Controller dimiliki State
/// dialog sendiri supaya dibersihkan setelah dialog benar-benar tertutup.
class _TextPromptDialog extends StatefulWidget {
  final String title;
  final String hint;
  final String initial;
  const _TextPromptDialog({required this.title, required this.hint, required this.initial});

  @override
  State<_TextPromptDialog> createState() => _TextPromptDialogState();
}

class _TextPromptDialogState extends State<_TextPromptDialog> {
  late final TextEditingController _ctrl = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _submit() {
    final v = _ctrl.text.trim();
    if (v.isEmpty) return;
    Navigator.of(context).pop(v);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(widget.title),
        content: TextField(
          controller: _ctrl,
          autofocus: true,
          maxLength: 40,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(hintText: widget.hint, counterText: ''),
          onSubmitted: (_) => _submit(),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Batal')),
          TextButton(onPressed: _submit, child: const Text('Simpan')),
        ],
      );
}

/// Dialog "Acara baru": nama kunjungan + kode acara (ditentukan admin,
/// format 3 huruf + 3 angka; tombol acak untuk saran kode).
class _CreateEventDialog extends StatefulWidget {
  const _CreateEventDialog();

  @override
  State<_CreateEventDialog> createState() => _CreateEventDialogState();
}

class _CreateEventDialogState extends State<_CreateEventDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  late final TextEditingController _codeCtrl = TextEditingController(text: EventCodeFormat.generate());

  @override
  void dispose() {
    _nameCtrl.dispose();
    _codeCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop((
      name: _nameCtrl.text.trim(),
      code: EventCodeFormat.normalize(_codeCtrl.text),
    ));
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Acara baru'),
        content: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Nama kunjungan', style: AppTypography.caption),
              TextFormField(
                controller: _nameCtrl,
                autofocus: true,
                maxLength: 40,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(hintText: 'Misal: Kunjungan SMAN 1 Bekasi', counterText: ''),
                validator: (v) => (v ?? '').trim().isEmpty ? 'Nama kunjungan wajib diisi' : null,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text('Kode acara (3 huruf + 3 angka)', style: AppTypography.caption),
              TextFormField(
                controller: _codeCtrl,
                maxLength: EventCodeFormat.length,
                textCapitalization: TextCapitalization.characters,
                textInputAction: TextInputAction.done,
                autocorrect: false,
                enableSuggestions: false,
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]'))],
                style: AppTypography.numberSm.copyWith(fontSize: 18, letterSpacing: 4),
                decoration: InputDecoration(
                  hintText: 'Misal: ABC321',
                  counterText: '',
                  suffixIcon: IconButton(
                    tooltip: 'Acak',
                    icon: const Icon(Icons.casino_outlined, size: 20),
                    onPressed: () => setState(() => _codeCtrl.text = EventCodeFormat.generate()),
                  ),
                ),
                validator: EventCodeFormat.validate,
                onFieldSubmitted: (_) => _submit(),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Batal')),
          TextButton(onPressed: _submit, child: const Text('Buat')),
        ],
      );
}

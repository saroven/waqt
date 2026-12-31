import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/state/app_state.dart';
import 'glass.dart';

class BackupSection extends StatelessWidget {
  final AppState state;

  const BackupSection({super.key, required this.state});

  void _toast(BuildContext context, String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _export(BuildContext context) async {
    final json = state.exportBackup();
    try {
      final dir = await getTemporaryDirectory();
      final now = DateTime.now();
      String two(int n) => '$n'.padLeft(2, '0');
      final file = File(
        '${dir.path}/waqt-backup-${now.year}-${two(now.month)}-${two(now.day)}.json',
      );
      await file.writeAsString(json, flush: true);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'application/json')],
        ),
      );
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: json));
      if (context.mounted) _toast(context, state.s.backupCopied);
    }
  }

  Future<void> _import(BuildContext context) async {
    final text = await showDialog<String>(
      context: context,
      builder: (_) => _RestoreDialog(state: state),
    );
    if (text == null) return;
    final ok = await state.importBackup(text);
    if (context.mounted) {
      // Read the strings again: a restore can change the language.
      _toast(context, ok ? state.s.backupRestored : state.s.backupInvalid);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = state.s;
    final scheme = Theme.of(context).colorScheme;
    final sub = TextStyle(fontSize: 12, color: scheme.onSurfaceVariant);
    return GlassCard(
      child: Column(
        children: [
          ListTile(
            leading: Icon(Icons.upload_file_rounded, color: scheme.primary),
            title: Text(s.backupExport),
            subtitle: Text(s.backupExportSub, style: sub),
            onTap: () => _export(context),
          ),
          const Divider(),
          ListTile(
            leading: Icon(Icons.restore_rounded, color: scheme.primary),
            title: Text(s.backupImport),
            subtitle: Text(s.backupImportSub, style: sub),
            onTap: () => _import(context),
          ),
        ],
      ),
    );
  }
}

class _RestoreDialog extends StatefulWidget {
  final AppState state;

  const _RestoreDialog({required this.state});

  @override
  State<_RestoreDialog> createState() => _RestoreDialogState();
}

class _RestoreDialogState extends State<_RestoreDialog> {
  final TextEditingController _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (mounted && data?.text != null) {
      setState(() => _text.text = data!.text!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state.s;
    return AlertDialog(
      title: Text(s.backupImport),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(s.backupReplaceWarning, style: const TextStyle(fontSize: 13.5)),
            const SizedBox(height: 12),
            TextField(
              controller: _text,
              minLines: 3,
              maxLines: 6,
              autocorrect: false,
              enableSuggestions: false,
              style: const TextStyle(fontSize: 12),
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(hintText: s.backupPasteHint),
            ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton.icon(
                onPressed: _paste,
                icon: const Icon(Icons.content_paste_rounded, size: 17),
                label: Text(s.paste),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(s.cancel),
        ),
        FilledButton(
          onPressed: _text.text.trim().isEmpty
              ? null
              : () => Navigator.of(context).pop(_text.text),
          child: Text(s.restore),
        ),
      ],
    );
  }
}

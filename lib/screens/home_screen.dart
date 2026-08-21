import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../models/note.dart';
import '../store/notes_store.dart';
import '../theme.dart';
import '../widgets/term.dart';
import 'editor_screen.dart';

class HomeScreen extends StatefulWidget {
  final NotesStore store;

  const HomeScreen({super.key, required this.store});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _queryCtrl = TextEditingController();
  final _grepFocus = FocusNode();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _queryCtrl.addListener(() => setState(() => _query = _queryCtrl.text));
  }

  @override
  void dispose() {
    _queryCtrl.dispose();
    _grepFocus.dispose();
    super.dispose();
  }

  void _openEditor(Note note) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => EditorScreen(store: widget.store, note: note),
      ),
    );
  }

  void _createNote() {
    HapticFeedback.lightImpact();
    final note = widget.store.createNote();
    _openEditor(note);
  }

  @override
  Widget build(BuildContext context) {
    // Subscribe to the store so edits saved in the editor, deletes,
    // pins and undos all show up in the list immediately on return.
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) => _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    final notes = widget.store.visible(_query);
    final total = widget.store.totalCount;

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: _createNote,
        tooltip: 'new note',
        elevation: 0,
        highlightElevation: 0,
        backgroundColor: T.panel,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.zero,
          side: const BorderSide(color: T.accent),
        ),
        child: Text('+_', style: T.ts(16, color: T.accent, weight: FontWeight.w700)),
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _header(total),
            _grepBar(),
            const Divider(color: T.border, height: 1, thickness: 1),
            Expanded(
              child: notes.isEmpty
                  ? _emptyState(total)
                  : _list(notes),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header(int total) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      child: Row(
        children: [
          Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: ShapeDecoration(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.zero,
                side: const BorderSide(color: T.accentDim),
              ),
              color: T.panel,
            ),
            child: Text('>_',
                style: T.ts(10, color: T.accent, weight: FontWeight.w700)),
          ),
          const SizedBox(width: 10),
          Text('mininotes',
              style: T.ts(17, weight: FontWeight.w700, color: T.fg)),
          const SizedBox(width: 6),
          Text('v1.0', style: T.ts(11, color: T.faint)),
          const Spacer(),
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: T.accent,
              boxShadow: [
                BoxShadow(color: T.accent.withValues(alpha: 0.7), blurRadius: 6),
              ],
            ),
          ),
          const SizedBox(width: 7),
          Text('$total notes', style: T.ts(12, color: T.dim)),
        ],
      ),
    );
  }

  Widget _grepBar() {
    final focused = _grepFocus.hasFocus;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 12),
      child: Container(
        decoration: BoxDecoration(
          color: T.panel,
          border: Border.all(color: focused ? T.accentDim : T.border),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          children: [
            Text('\$ ', style: T.ts(14, color: T.accent, weight: FontWeight.w700)),
            Text('grep ', style: T.ts(14, color: T.dim)),
            Expanded(
              child: TextField(
                controller: _queryCtrl,
                focusNode: _grepFocus,
                style: T.ts(14, color: T.fg),
                cursorWidth: 2,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration.collapsed(
                  hintText: '-i "filter notes…"',
                  hintStyle: T.ts(13, color: T.faint, italic: true),
                ),
              ),
            ),
            if (_query.isNotEmpty)
              GestureDetector(
                onTap: _queryCtrl.clear,
                child: Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: Text('×', style: T.ts(16, color: T.dim)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _list(List<Note> notes) {
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 96),
      itemCount: notes.length + 1,
      itemBuilder: (context, i) {
        if (i == notes.length) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
            child: Text(
              '// long-press a note for actions',
              style: T.ts(11, color: T.faint, italic: true),
            ),
          );
        }
        return _NoteTile(
          note: notes[i],
          index: i + 1,
          onTap: () => _openEditor(notes[i]),
          onLongPress: () => _showActions(notes[i]),
        );
      },
    );
  }

  Widget _emptyState(int total) {
    if (total == 0) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '┌──────────────────────┐\n'
              '│                      │\n'
              '│   nothing here yet.  │\n'
              '│   the terminal is    │\n'
              '│   listening…         │\n'
              '│                      │\n'
              '└──────────────────────┘',
              style: T.ts(12, color: T.dim, height: 1.45),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 28),
            const BlinkingCursor(),
            const SizedBox(height: 28),
            _TouchButton(onTap: _createNote),
          ],
        ),
      );
    }
    // Notes exist but the grep found nothing.
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('\$ grep -ri "${_query.trim()}"',
              style: T.ts(13, color: T.dim)),
          const SizedBox(height: 6),
          Text('grep: no matches found',
              style: T.ts(13, color: T.red, height: 1.4)),
          const SizedBox(height: 24),
          GestureDetector(
            onTap: _queryCtrl.clear,
            child: Text('\$ clear', style: T.ts(13, color: T.accent)),
          ),
        ],
      ),
    );
  }

  void _showActions(Note note) {
    HapticFeedback.selectionClick();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: T.panelAlt,
      elevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.zero,
        side: BorderSide(color: T.border),
      ),
      builder: (ctx) => SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
              child: Text(
                '\$ mininotes --action "${note.fileName}"',
                style: T.ts(12, color: T.dim),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Divider(color: T.border, height: 1, thickness: 1),
            _action('> ${note.pinned ? "unpin" : "pin"} note', () {
              Navigator.pop(ctx);
              widget.store.togglePin(note);
            }),
            _action('> copy contents', () async {
              Navigator.pop(ctx);
              await Clipboard.setData(
                  ClipboardData(text: '${note.title}\n\n${note.body}'.trim()));
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    duration: const Duration(seconds: 2),
                    content: Text('✓ copied to clipboard',
                        style: T.ts(13, color: T.fg))));
              }
            }),
            _action('> share…', () {
              Navigator.pop(ctx);
              SharePlus.instance.share(ShareParams(
                title: note.title.isEmpty ? 'note' : note.title,
                text: '${note.title}\n\n${note.body}'.trim(),
              ));
            }),
            _action('> rm (delete)', () {
              Navigator.pop(ctx);
              _confirmDelete(note);
            }, color: T.red),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _action(String label, VoidCallback onTap, {Color color = T.fg}) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Text(label, style: T.ts(14, color: color)),
      ),
    );
  }

  void _confirmDelete(Note note) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('\$ rm ${note.fileName}', style: T.ts(15, color: T.fg, weight: FontWeight.w700)),
        content: Text('delete this note permanently?\nit cannot be undone.',
            style: T.ts(13, color: T.dim, height: 1.5)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('CANCEL', style: T.ts(12, color: T.dim)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              final removed = widget.store.deleteById(note.id);
              if (removed == null) return;
              HapticFeedback.mediumImpact();
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                duration: const Duration(seconds: 5),
                content: Text('✓ ${removed.fileName} deleted',
                    style: T.ts(13, color: T.fg)),
                action: SnackBarAction(
                  label: 'UNDO',
                  textColor: T.accent,
                  onPressed: () => widget.store.restore(removed),
                ),
              ));
            },
            child: Text('rm -f', style: T.ts(12, color: T.red, weight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

/// `$ touch new_note.md` — the empty-state create button.
class _TouchButton extends StatelessWidget {
  final VoidCallback onTap;
  const _TouchButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Text('\$ touch new_note.md',
            style: T.ts(14, color: T.accent, weight: FontWeight.w500)),
      ),
    );
  }
}

class _NoteTile extends StatelessWidget {
  final Note note;
  final int index;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const _NoteTile({
    required this.note,
    required this.index,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final title = note.title.trim().isEmpty ? 'untitled' : note.title.trim();
    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: T.border)),
        ),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (note.pinned) ...[
                  Text('▲ ', style: T.ts(10, color: T.amber)),
                ],
                Text(index.toString().padLeft(3, '0'),
                    style: T.ts(12, color: T.faint)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: T.ts(15, color: T.fg, weight: FontWeight.w500),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              note.preview.isEmpty ? '(empty file)' : note.preview,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: T.ts(
                12,
                color: note.preview.isEmpty ? T.faint : T.dim,
                italic: note.preview.isEmpty,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              '${note.fileName} · ${Note.fmtDate(note.updatedAt)} · ${note.wordCount}w',
              style: T.ts(11, color: T.faint),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

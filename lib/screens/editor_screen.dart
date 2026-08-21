import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../models/note.dart';
import '../store/notes_store.dart';
import '../theme.dart';

class EditorScreen extends StatefulWidget {
  final NotesStore store;
  final Note note;
  final bool isNew;

  const EditorScreen({
    super.key,
    required this.store,
    required this.note,
    this.isNew = false,
  });

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

enum _SaveState { idle, dirty, saved }

class _EditorScreenState extends State<EditorScreen>
    with WidgetsBindingObserver {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _bodyCtrl;
  Timer? _debounce;
  bool _everDirty = false;
  bool _exited = false;
  _SaveState _saveState = _SaveState.idle;
  int _caretLine = 1;

  static const _saveDebounce = Duration(milliseconds: 600);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _titleCtrl = TextEditingController(text: widget.note.title);
    _bodyCtrl = TextEditingController(text: widget.note.body);
    _titleCtrl.addListener(_onChange);
    _bodyCtrl.addListener(_onChange);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _debounce?.cancel();
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) _flushNow();
  }

  void _onChange() {
    if (_exited) return;
    _everDirty = true;
    setState(() => _saveState = _SaveState.dirty);
    final sel = _bodyCtrl.selection;
    if (sel.isValid && sel.baseOffset >= 0) {
      final line =
          _bodyCtrl.text.substring(0, sel.baseOffset).split('\n').length;
      if (line != _caretLine) _caretLine = line;
    }
    _debounce?.cancel();
    _debounce = Timer(_saveDebounce, _flushNow);
  }

  void _flushNow() {
    _debounce?.cancel();
    if (_exited || !_everDirty) return;
    widget.note
      ..title = _titleCtrl.text
      ..body = _bodyCtrl.text;
    widget.store.update(widget.note);
    if (mounted) {
      setState(() => _saveState = _SaveState.saved);
    }
  }

  /// Back button / system back: persist, drop brand-new empty notes, leave.
  void _exit() {
    if (_exited) return;
    _exited = true;
    _debounce?.cancel();
    if (!_everDirty && widget.isNew) {
      widget.store.deleteById(widget.note.id);
    } else if (_everDirty) {
      widget.note
        ..title = _titleCtrl.text
        ..body = _bodyCtrl.text;
      widget.store.update(widget.note);
    }
    Navigator.of(context).pop();
  }

  // --- keyboard toolbar -------------------------------------------------

  void _insertText(String s) => _applyEdit(s, null);

  void _insertPair(String open, String close) => _applyEdit(open, close);

  void _applyEdit(String open, String? close) {
    final sel = _bodyCtrl.selection;
    final text = _bodyCtrl.text;
    var start = sel.baseOffset;
    var end = sel.extentOffset;
    if (!sel.isValid || start < 0 || end < 0) {
      start = end = text.length;
    }
    if (start > end) (start, end) = (end, start);
    final selected = text.substring(start, end);
    final replacement = close == null ? open : '$open$selected$close';
    final newText = text.replaceRange(start, end, replacement);
    final caret = start + (close == null ? open.length : open.length + selected.length);
    _bodyCtrl.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: caret),
    );
  }

  Widget _key(String label, VoidCallback onTap) {
    return InkWell(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Container(
        margin: const EdgeInsets.only(right: 6),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: T.panelAlt,
          border: Border.all(color: T.border),
        ),
        child: Text(label, style: T.ts(12, color: T.fg)),
      ),
    );
  }

  Widget _toolbar() {
    return Container(
      decoration: const BoxDecoration(
        color: T.bg,
        border: Border(top: BorderSide(color: T.border)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _key('TAB', () => _insertText('  ')),
            _key('{}', () => _insertPair('{', '}')),
            _key('()', () => _insertPair('(', ')')),
            _key('[]', () => _insertPair('[', ']')),
            _key('<>', () => _insertPair('<', '>')),
            _key('""', () => _insertPair('"', '"')),
            _key("''", () => _insertPair("'", "'")),
            _key('``', () => _insertPair('`', '`')),
            _key('- ', () => _insertText('- ')),
            _key('# ', () => _insertText('# ')),
            _key('> ', () => _insertText('> ')),
            _key('=>', () => _insertText('=> ')),
            _key('|', () => _insertText('|')),
          ],
        ),
      ),
    );
  }

  // --- menu actions -----------------------------------------------------

  void _menuAction(String value) {
    switch (value) {
      case 'copy':
        Clipboard.setData(ClipboardData(
            text: '${_titleCtrl.text}\n\n${_bodyCtrl.text}'.trim()));
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            duration: const Duration(seconds: 2),
            content:
                Text('✓ copied to clipboard', style: T.ts(13, color: T.fg))));
      case 'share':
        SharePlus.instance.share(ShareParams(
          title: _titleCtrl.text.isEmpty ? 'note' : _titleCtrl.text,
          text: '${_titleCtrl.text}\n\n${_bodyCtrl.text}'.trim(),
        ));
      case 'delete':
        _confirmDelete();
    }
  }

  void _confirmDelete() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('\$ rm ${widget.note.fileName}',
            style: T.ts(15, color: T.fg, weight: FontWeight.w700)),
        content: Text('delete this note permanently?\nit cannot be undone.',
            style: T.ts(13, color: T.dim, height: 1.5)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('CANCEL', style: T.ts(12, color: T.dim)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx); // dialog
              _exited = true;
              _debounce?.cancel();
              final removed = widget.store.deleteById(widget.note.id);
              Navigator.of(context).pop(); // editor
              if (removed != null && mounted) {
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
              }
            },
            child: Text('rm -f',
                style: T.ts(12, color: T.red, weight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  // --- build ------------------------------------------------------------

  String get _statusLabel {
    switch (_saveState) {
      case _SaveState.dirty:
        return '● recording…';
      case _SaveState.saved:
        return '✓ saved ${Note.fmtTime(widget.note.updatedAt)}';
      case _SaveState.idle:
        return '✓ saved ${Note.fmtTime(widget.note.updatedAt)}';
    }
  }

  Color get _statusColor {
    switch (_saveState) {
      case _SaveState.dirty:
        return T.amber;
      default:
        return T.accentDim;
    }
  }

  @override
  Widget build(BuildContext context) {
    final body = _bodyCtrl.text;
    final words = body.trim().isEmpty
        ? 0
        : body.trim().split(RegExp(r'\s+')).length;

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) _exit();
      },
      child: Scaffold(
        appBar: AppBar(
          leadingWidth: 52,
          leading: InkWell(
            onTap: _exit,
            child: Center(
              child: Text('<-',
                  style: T.ts(17, color: T.accent, weight: FontWeight.w700)),
            ),
          ),
          titleSpacing: 0,
          title: Text(widget.note.fileName,
              style: T.ts(13, color: T.dim), maxLines: 1, overflow: TextOverflow.ellipsis),
          actions: [
            PopupMenuButton<String>(
              onSelected: _menuAction,
              icon: const Icon(Icons.more_vert, color: T.dim, size: 20),
              itemBuilder: (_) => [
                PopupMenuItem(value: 'copy', height: 44, child: Text('> copy', style: T.ts(14))),
                PopupMenuItem(value: 'share', height: 44, child: Text('> share…', style: T.ts(14))),
                PopupMenuItem(value: 'delete', height: 44, child: Text('> rm (delete)', style: T.ts(14, color: T.red))),
              ],
            ),
          ],
        ),
        body: SafeArea(
          top: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Text('\$ ',
                          style: T.ts(18, color: T.accent, weight: FontWeight.w700)),
                    ),
                    Expanded(
                      child: TextField(
                        controller: _titleCtrl,
                        style: T.ts(18, color: T.fg, weight: FontWeight.w700),
                        cursorWidth: 2,
                        maxLines: 1,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration.collapsed(
                          hintText: 'untitled',
                          hintStyle: T.ts(18, color: T.faint, weight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(color: T.border, height: 1, thickness: 1),
              Expanded(
                child: TextField(
                  controller: _bodyCtrl,
                  style: T.ts(14, color: T.fg, height: 1.55),
                  cursorWidth: 2,
                  keyboardType: TextInputType.multiline,
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top,
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                    border: InputBorder.none,
                    hintText: '# start typing…\n\nplain text. markdown-ish.\nwhatever fits your brain.',
                    hintStyle: T.ts(14, color: T.faint, height: 1.55),
                  ),
                ),
              ),
              _toolbar(),
              Container(
                decoration: const BoxDecoration(
                  color: T.panel,
                  border: Border(top: BorderSide(color: T.border)),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                child: Row(
                  children: [
                    Text('L:$_caretLine', style: T.ts(11, color: T.faint)),
                    const SizedBox(width: 10),
                    Text('C:${body.length}', style: T.ts(11, color: T.faint)),
                    const SizedBox(width: 10),
                    Text('W:$words', style: T.ts(11, color: T.faint)),
                    const Spacer(),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 150),
                      child: Text(_statusLabel,
                          key: ValueKey(_statusLabel),
                          style: T.ts(11, color: _statusColor)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

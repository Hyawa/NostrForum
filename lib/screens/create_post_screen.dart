import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../providers/nostr_provider.dart';
import '../providers/draft_provider.dart';

class StyledMarkdownController extends TextEditingController {
  StyledMarkdownController({String? text}) : super(text: text);

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    List<TextSpan> children = [];
    final RegExp exp = RegExp(r'(\*\*(.*?)\*\*)|(\*(.*?)\*)|(<u>(.*?)</u>)|(!\[.*?\]\(.*?\))|(\[.*?\]\(.*?\))|(#\w+)', multiLine: true, dotAll: true);
    
    int lastEnd = 0;
    for (final Match match in exp.allMatches(text)) {
      if (match.start > lastEnd) {
        children.add(TextSpan(text: text.substring(lastEnd, match.start), style: style));
      }

      TextStyle? matchStyle = style;
      if (match.group(1) != null) { // Bold
        matchStyle = style?.copyWith(fontWeight: FontWeight.bold);
      } else if (match.group(3) != null) { // Italic
        matchStyle = style?.copyWith(fontStyle: FontStyle.italic);
      } else if (match.group(5) != null) { // Underline
        matchStyle = style?.copyWith(decoration: TextDecoration.underline);
      } else if (match.group(7) != null || match.group(8) != null) { // Image or Link
        matchStyle = style?.copyWith(color: Colors.blue);
      } else if (match.group(9) != null) { // Hashtag
        matchStyle = style?.copyWith(color: Colors.deepPurple, fontWeight: FontWeight.bold);
      }
      
      children.add(TextSpan(text: match.group(0), style: matchStyle));
      lastEnd = match.end;
    }

    if (lastEnd < text.length) {
      children.add(TextSpan(text: text.substring(lastEnd), style: style));
    }

    return TextSpan(style: style, children: children);
  }
}

class CreatePostScreen extends ConsumerStatefulWidget {
  const CreatePostScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends ConsumerState<CreatePostScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  late StyledMarkdownController _contentController;
  final _contentFocusNode = FocusNode();
  
  bool _isPublishing = false;
  bool _isMarkdownMode = false;
  
  String? _currentDraftId;
  List<String> _tags = [];

  final List<String> _officialTags = ['#noticias', '#memes', '#flutter', '#nostr', '#tecnologia', '#politica'];

  @override
  void initState() {
    super.initState();
    _contentController = StyledMarkdownController();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _contentFocusNode.dispose();
    super.dispose();
  }

  void _loadDraft(Draft draft) {
    setState(() {
      _currentDraftId = draft.id;
      _titleController.text = draft.title;
      _contentController.text = draft.content;
      _tags = List.from(draft.tags);
    });
  }

  void _saveDraft() {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Escreva pelo menos um título para salvar como rascunho.'))
      );
      return;
    }

    final draft = Draft(
      id: _currentDraftId ?? const Uuid().v4(),
      title: _titleController.text,
      content: _contentController.text,
      tags: _tags,
    );
    
    ref.read(draftsProvider.notifier).saveDraft(draft);
    setState(() => _currentDraftId = draft.id);
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Rascunho salvo com sucesso!'))
    );
  }

  void _showDrafts() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) {
        return Consumer(
          builder: (context, ref, child) {
            final drafts = ref.watch(draftsProvider);
            if (drafts.isEmpty) {
              return const SizedBox(
                height: 200,
                child: Center(child: Text('Nenhum rascunho salvo.'))
              );
            }
            return ListView.builder(
              itemCount: drafts.length,
              itemBuilder: (context, index) {
                final draft = drafts[index];
                return ListTile(
                  leading: const Icon(Icons.drafts),
                  title: Text(draft.title.isEmpty ? '(Sem título)' : draft.title),
                  subtitle: Text(draft.content.length > 30 ? '${draft.content.substring(0, 30)}...' : draft.content),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      ref.read(draftsProvider.notifier).deleteDraft(draft.id);
                    },
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _loadDraft(draft);
                  },
                );
              },
            );
          },
        );
      },
    );
  }

  void _wrapOrInsertText(String prefix, String suffix, String defaultText) {
    final textSelection = _contentController.selection;
    if (textSelection.start == -1) {
      // No selection, insert default text at the end
      _contentController.text += "$prefix$defaultText$suffix";
      _contentController.selection = TextSelection.collapsed(
        offset: _contentController.text.length,
      );
    } else {
      // We have a selection
      final String originalText = _contentController.text;
      final int start = textSelection.start;
      final int end = textSelection.end;
      
      final String selectedText = originalText.substring(start, end);
      final String newText = selectedText.isEmpty ? defaultText : selectedText;
      
      final String replaced = originalText.replaceRange(start, end, "$prefix$newText$suffix");
      
      _contentController.value = TextEditingValue(
        text: replaced,
        selection: TextSelection.collapsed(
          offset: start + prefix.length + newText.length + suffix.length,
        ),
      );
    }
    _contentFocusNode.requestFocus();
  }
  
  void _insertAtCursor(String textToInsert) {
    final textSelection = _contentController.selection;
    if (textSelection.start == -1) {
      _contentController.text += textToInsert;
      _contentController.selection = TextSelection.collapsed(offset: _contentController.text.length);
    } else {
      final originalText = _contentController.text;
      final start = textSelection.start;
      final end = textSelection.end;
      final replaced = originalText.replaceRange(start, end, textToInsert);
      _contentController.value = TextEditingValue(
        text: replaced,
        selection: TextSelection.collapsed(offset: start + textToInsert.length),
      );
    }
    _contentFocusNode.requestFocus();
  }

  void _showTagBottomSheet() {
    final tagController = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom, 
            left: 16, 
            right: 16, 
            top: 16
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Adicionar Tag', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              const Text('Tags Oficiais', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: _officialTags.map((tag) => ActionChip(
                  label: Text(tag),
                  onPressed: () {
                    if (!_tags.contains(tag)) {
                      setState(() => _tags.add(tag));
                    }
                    Navigator.pop(ctx);
                  },
                )).toList(),
              ),
              const Divider(height: 32),
              TextField(
                controller: tagController,
                decoration: const InputDecoration(
                  labelText: 'Tags personalizadas (ex: #historia)',
                  border: OutlineInputBorder(),
                  prefixText: '#',
                ),
                onSubmitted: (val) {
                  final newTag = val.trim().startsWith('#') ? val.trim() : '#${val.trim()}';
                  if (newTag.length > 1 && !_tags.contains(newTag)) {
                    setState(() => _tags.add(newTag));
                  }
                  Navigator.pop(ctx);
                },
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton(
                  onPressed: () {
                    final val = tagController.text;
                    final newTag = val.trim().startsWith('#') ? val.trim() : '#${val.trim()}';
                    if (newTag.length > 1 && !_tags.contains(newTag)) {
                      setState(() => _tags.add(newTag));
                    }
                    Navigator.pop(ctx);
                  },
                  child: const Text('Adicionar'),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      }
    );
  }

  bool _validateContent(String text) {
    if (text.trim().isEmpty) return false;
    final lines = text.split('\n').where((line) => line.trim().isNotEmpty).toList();
    if (text.length < 20 && lines.isEmpty) return false;
    return true;
  }

  void _publish() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_validateContent(_contentController.text)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('O post precisa ter ao menos um parágrafo consistente.'))
      );
      return;
    }

    setState(() => _isPublishing = true);
    final service = ref.read(nostrServiceProvider);

    try {
      // Append tags to content if they exist for Nostr
      String finalContent = _contentController.text;
      if (_tags.isNotEmpty) {
        finalContent += '\n\n' + _tags.join(' ');
      }

      await service.publishTopic(_titleController.text, finalContent);
      ref.invalidate(topicsProvider);
      if (mounted) {
        if (_currentDraftId != null) {
          ref.read(draftsProvider.notifier).deleteDraft(_currentDraftId!); // Cleanup draft
        }
        
        context.pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tópico publicado com sucesso!'))
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro: $e')));
      }
    } finally {
      if (mounted) setState(() => _isPublishing = false);
    }
  }

  Widget _buildToolbarIcon(IconData icon, String tooltip, VoidCallback onPressed) {
    return IconButton(
      icon: Icon(icon, size: 20),
      tooltip: tooltip,
      onPressed: onPressed,
      splashRadius: 20,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Criar Post', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          TextButton.icon(
            icon: const Icon(Icons.save, size: 18),
            label: const Text('Rascunhos Salvos'),
            onPressed: _showDrafts,
            style: TextButton.styleFrom(foregroundColor: theme.colorScheme.onPrimary),
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'markdown') {
                setState(() => _isMarkdownMode = !_isMarkdownMode);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(_isMarkdownMode ? 'Modo Markdown Exibido' : 'Modo RichText Exibido')),
                );
              }
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              CheckedPopupMenuItem<String>(
                value: 'markdown',
                checked: _isMarkdownMode,
                child: const Text('Alternar para Markdown'),
              ),
            ],
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: _titleController,
                      maxLength: 300,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'O título é obrigatório';
                        }
                        return null;
                      },
                      decoration: const InputDecoration(
                        labelText: 'Título',
                        border: OutlineInputBorder(),
                        counterText: '',
                      ),
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        ElevatedButton.icon(
                          onPressed: _showTagBottomSheet,
                          icon: const Icon(Icons.tag, size: 18),
                          label: const Text('Adicionar Tag'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: theme.colorScheme.secondaryContainer,
                            foregroundColor: theme.colorScheme.onSecondaryContainer,
                          ),
                        ),
                      ],
                    ),
                    if (_tags.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Wrap(
                          spacing: 8,
                          children: _tags.map((tag) => Chip(
                            label: Text(tag),
                            onDeleted: () {
                              setState(() {
                                _tags.remove(tag);
                              });
                            },
                          )).toList(),
                        ),
                      ),
                    const SizedBox(height: 16),
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: theme.dividerColor),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        children: [
                          // Toolbar
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surfaceContainerHighest,
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                            ),
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  _buildToolbarIcon(Icons.format_bold, 'Negrito', () => _wrapOrInsertText('**', '**', 'negrito')),
                                  _buildToolbarIcon(Icons.format_italic, 'Itálico', () => _wrapOrInsertText('*', '*', 'itálico')),
                                  _buildToolbarIcon(Icons.format_underlined, 'Sublinhado', () => _wrapOrInsertText('<u>', '</u>', 'sublinhado')),
                                  const SizedBox(height: 20, child: VerticalDivider(width: 16, thickness: 1)),
                                  _buildToolbarIcon(Icons.link, 'Link', () => _wrapOrInsertText('[', '](https://)', 'texto')),
                                  _buildToolbarIcon(Icons.image, 'Imagem', () => _wrapOrInsertText('![', '](https://img.url)', 'descrição')),
                                  _buildToolbarIcon(Icons.video_library, 'Vídeo', () => _wrapOrInsertText('![video](', ')', 'https://video.url')),
                                  const SizedBox(height: 20, child: VerticalDivider(width: 16, thickness: 1)),
                                  _buildToolbarIcon(Icons.format_list_bulleted, 'Lista', () => _insertAtCursor('\n- item 1\n- item 2\n')),
                                  _buildToolbarIcon(Icons.table_chart, 'Tabela', () => _insertAtCursor('\n| Col1 | Col2 |\n|---|---|\n| Val1 | Val2 |\n')),
                                ],
                              ),
                            ),
                          ),
                          // Editor
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: TextFormField(
                              controller: _contentController,
                              focusNode: _contentFocusNode,
                              maxLines: 15,
                              minLines: 10,
                              decoration: const InputDecoration(
                                hintText: 'Escreva o conteúdo do post aqui...',
                                border: InputBorder.none,
                              ),
                              // Visualmente aplicamos um estilo neutro. O _contentController vai aplicar highlight se Markdown
                              style: _isMarkdownMode 
                                ? const TextStyle(fontFamily: 'monospace') // Monospace se for puro markdown
                                : theme.textTheme.bodyMedium, // Estilo normal que será estilizado por span no StyledMarkdownController
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Bottom Action Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                boxShadow: const [
                  BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, -2))
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _saveDraft,
                    child: const Text('Salvar Rascunho'),
                  ),
                  const SizedBox(width: 16),
                  ElevatedButton(
                    onPressed: _isPublishing ? null : _publish,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                    child: _isPublishing
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Text('Postar', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

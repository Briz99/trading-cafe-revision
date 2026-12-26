import 'package:markdown/markdown.dart' as md;
import 'package:material_ui/material_ui.dart';
import 'package:trading_cafe_revision/features/course/visuals/course_visual.dart';

/// Renders the Markdown subset used by the course: headings, paragraphs,
/// bold and italic text, inline code, lists (nested) and tables.
class MarkdownView extends StatelessWidget {
  const new({required this.markdown, super.key});

  final String markdown;

  @override
  Widget build(BuildContext context) {
    // The text goes to Flutter, not to a web page: "P&L" must stay as is.
    final nodes = md.Document(
      extensionSet: md.ExtensionSet.gitHubFlavored,
      encodeHtml: false,
    ).parse(_keepNumbersWhole(markdown));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final node in nodes)
          if (node is md.Element) _Block(element: node),
      ],
    );
  }
}

/// Thousands separators become non-breaking, so that "2 650" is never cut at
/// the end of a line.
String _keepNumbersWhole(String markdown) =>
    markdown.replaceAll(RegExp(r'(?<=\d) (?=\d{3}(?!\d))'), '\u202F');

class _Block extends StatelessWidget {
  const new({required this.element});

  final md.Element element;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return switch (element.tag) {
      'h1' => _Spaced(
        top: 0,
        child: _Inline(nodes: element.children, style: text.headlineSmall),
      ),
      'h2' => _Spaced(
        top: 20,
        child: _Inline(nodes: element.children, style: text.titleLarge),
      ),
      'h3' || 'h4' => _Spaced(
        top: 16,
        child: _Inline(nodes: element.children, style: text.titleMedium),
      ),
      'p' => switch (visualMarker.firstMatch(element.textContent.trim())) {
        final match? => CourseVisual(name: match.group(1)!),
        null => _Spaced(
          child: _Inline(nodes: element.children, style: text.bodyLarge),
        ),
      },
      'ul' || 'ol' => _Spaced(child: _MarkdownList(element: element)),
      'table' => _Spaced(child: _MarkdownTable(element: element)),
      'hr' => const Divider(height: 24),
      _ => _Spaced(
        child: _Inline(nodes: element.children, style: text.bodyLarge),
      ),
    };
  }
}

class _Spaced extends StatelessWidget {
  const new({required this.child, this.top = 0});

  final Widget child;
  final double top;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsetsDirectional.only(top: top, bottom: 10),
    child: child,
  );
}

/// Text with inline formatting.
class _Inline extends StatelessWidget {
  const new({required this.nodes, this.style});

  final List<md.Node>? nodes;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) =>
      Text.rich(TextSpan(style: style, children: inlineSpans(nodes ?? [])));
}

/// Converts inline nodes to spans. Block children inside list items are
/// flattened to text.
List<InlineSpan> inlineSpans(List<md.Node> nodes, [TextStyle? style]) => [
  for (final node in nodes)
    switch (node) {
      md.Text(:final text) => TextSpan(text: text, style: style),
      md.Element(tag: 'strong', :final children) => TextSpan(
        children: inlineSpans(
          children ?? [],
          (style ?? const TextStyle()).copyWith(fontWeight: FontWeight.bold),
        ),
      ),
      md.Element(tag: 'em', :final children) => TextSpan(
        children: inlineSpans(
          children ?? [],
          (style ?? const TextStyle()).copyWith(fontStyle: FontStyle.italic),
        ),
      ),
      md.Element(tag: 'code', :final children) => TextSpan(
        children: inlineSpans(
          children ?? [],
          (style ?? const TextStyle()).copyWith(fontFamily: 'monospace'),
        ),
      ),
      md.Element(tag: 'br') => const TextSpan(text: '\n'),
      md.Element(:final children) => TextSpan(
        children: inlineSpans(children ?? [], style),
      ),
      _ => TextSpan(text: node.textContent, style: style),
    },
];

class _MarkdownList extends StatelessWidget {
  const new({required this.element});

  final md.Element element;

  @override
  Widget build(BuildContext context) {
    final ordered = element.tag == 'ol';
    final items = (element.children ?? []).whereType<md.Element>().toList();
    final style = Theme.of(context).textTheme.bodyLarge;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, item) in items.indexed)
          Padding(
            padding: const EdgeInsetsDirectional.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 28,
                  child: Text(ordered ? '${index + 1}.' : '•', style: style),
                ),
                Expanded(
                  child: _ListItem(item: item, style: style),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _ListItem extends StatelessWidget {
  const new({required this.item, this.style});

  final md.Element item;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final children = item.children ?? [];
    final inline = children
        .where((n) => !(n is md.Element && _isBlock(n.tag)))
        .toList();
    final blocks = children.whereType<md.Element>().where(
      (n) => _isBlock(n.tag),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (inline.isNotEmpty)
          Text.rich(TextSpan(style: style, children: inlineSpans(inline))),
        for (final block in blocks)
          if (block.tag == 'p')
            Text.rich(
              TextSpan(
                style: style,
                children: inlineSpans(block.children ?? []),
              ),
            )
          else
            Padding(
              padding: const EdgeInsetsDirectional.only(top: 6),
              child: _Block(element: block),
            ),
      ],
    );
  }

  static bool _isBlock(String tag) =>
      const {'p', 'ul', 'ol', 'table', 'h1', 'h2', 'h3', 'h4'}.contains(tag);
}

class _MarkdownTable extends StatelessWidget {
  const new({required this.element});

  final md.Element element;

  @override
  Widget build(BuildContext context) {
    final rows = <(bool, List<md.Element>)>[];
    for (final section in (element.children ?? []).whereType<md.Element>()) {
      for (final row in (section.children ?? []).whereType<md.Element>()) {
        rows.add((
          section.tag == 'thead',
          (row.children ?? []).whereType<md.Element>().toList(),
        ));
      }
    }
    final columns = rows.fold(
      0,
      (max, r) => r.$2.length > max ? r.$2.length : max,
    );
    final colors = Theme.of(context).colorScheme;
    final style = Theme.of(context).textTheme.bodyMedium;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Table(
        defaultColumnWidth: const IntrinsicColumnWidth(),
        border: TableBorder.all(color: colors.outlineVariant),
        children: [
          for (final (isHeader, cells) in rows)
            TableRow(
              decoration: isHeader
                  ? BoxDecoration(color: colors.surfaceContainerHighest)
                  : null,
              children: [
                for (var i = 0; i < columns; i++)
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 260),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.all(8),
                      child: Text.rich(
                        TextSpan(
                          style: isHeader
                              ? style?.copyWith(fontWeight: FontWeight.bold)
                              : style,
                          children: i < cells.length
                              ? inlineSpans(cells[i].children ?? [])
                              : const [],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

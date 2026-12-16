import 'package:flutter/material.dart';

/// Hiển thị nội dung câu trả lời Chatbot AI có định dạng chuẩn
/// (tiêu đề, in đậm, in nghiêng, danh sách đánh số, gạch đầu dòng, hộp Mẹo nhỏ/Lưu ý)
/// thay vì để lộ ký tự Markdown thô như `**` hay `[ROOM_ID: ...]`.
class ChatMarkdownContent extends StatelessWidget {
  final String text;
  final TextStyle? baseStyle;

  const ChatMarkdownContent({
    super.key,
    required this.text,
    this.baseStyle,
  });

  static final RegExp _roomIdLineRegex = RegExp(
    r'^[ \t]*(?:👉[ \t]*)?(?:Xem chi tiết(?: ngay)?:[ \t]*)?(?:\*{1,2}|_{1,2})?\[(?:ROOM_ID|MÃ)\s*:\s*[^\]]+\](?:\*{1,2}|_{1,2})?[ \t]*$',
    multiLine: true,
    caseSensitive: false,
  );
  static final RegExp _roomIdInlineRegex = RegExp(
    r'(?:\*{1,2}|_{1,2})?\s*\[(?:ROOM_ID|MÃ)\s*:\s*[^\]]+\]\s*(?:\*{1,2}|_{1,2})?',
    caseSensitive: false,
  );
  static final RegExp _leadingBotPrefixRegex = RegExp(
    r'^\s*(?:🤖\s*)?(?:\*{1,2}|_{1,2})?(?:Trợ lý(?:\s+ảo)?(?:\s+(?:Trọ Tốt|TroTot(?:\s+AI)?))?|TroTot AI)\s*:\s*(?:\*{1,2}|_{1,2})?\s*',
    caseSensitive: false,
  );
  static final RegExp _headingRegex = RegExp(r'^#{1,6}\s+(.+)$');
  static final RegExp _numberedItemRegex = RegExp(r'^\s*(\d+)\.\s+(.+)$');
  static final RegExp _bulletItemRegex = RegExp(r'^(\s*)[-*•]\s+(.+)$');
  static final RegExp _calloutPrefixRegex = RegExp(
    r'^\s*(?:💡\s*)?(?:\*{1,2}|_{1,2})?(?:Mẹo nhỏ|Lưu ý|Ghi chú|Khuyến nghị)\s*:(?:\*{1,2}|_{1,2})?',
    caseSensitive: false,
  );
  static final RegExp _inlineTokenRegex = RegExp(
    r'\*\*(.+?)\*\*|__(.+?)__|`([^`]+)`|\*([^\s*][^*]*?[^\s*]|[^\s*])\*',
  );

  /// Làm sạch các tag kỹ thuật và tiền tố thừa trước khi hiển thị cho người dùng.
  static String sanitizeDisplayText(String raw) {
    var cleaned = raw.replaceAll('\r\n', '\n');
    cleaned = cleaned.replaceAll(_roomIdLineRegex, '');
    cleaned = cleaned.replaceAll(_roomIdInlineRegex, ' ');
    cleaned = cleaned.replaceAll(RegExp(r'(?<=[^\s])[ \t]{2,}'), ' ');
    cleaned = cleaned.replaceAll(RegExp(r' ([.,;:?!])'), r'$1');
    cleaned = cleaned.replaceFirst(_leadingBotPrefixRegex, '');
    cleaned = cleaned.replaceAll(RegExp(r'\n{3,}'), '\n\n');
    return cleaned.trim();
  }

  /// Chuyển đổi sang văn bản thuần gọn gàng để sao chép hoặc hiển thị preview lịch sử.
  static String toPlainText(String raw) {
    var text = sanitizeDisplayText(raw);
    text = text.replaceAllMapped(
      RegExp(r'^\s*#{1,6}\s+(.+)$', multiLine: true),
      (m) => m.group(1) ?? '',
    );
    text = text.replaceAllMapped(
      RegExp(r'^(\s*)[-*]\s+', multiLine: true),
      (m) => '${m.group(1) ?? ''}• ',
    );
    text = text.replaceAll('**', '');
    text = text.replaceAll('__', '');
    text = text.replaceAll('`', '');
    text = text.replaceAllMapped(
      RegExp(r'\*([^\s*][^*]*?[^\s*]|[^\s*])\*'),
      (m) => m.group(1) ?? '',
    );
    text = text.replaceAll(RegExp(r'\n{3,}'), '\n\n');
    return text.trim();
  }

  /// Tách chuỗi thành các `TextSpan` định dạng đậm, nghiêng, inline code.
  static List<InlineSpan> parseInlineSpans(
    String text, {
    required TextStyle baseStyle,
  }) {
    final spans = <InlineSpan>[];
    var cursor = 0;

    void appendPlain(String segment) {
      if (segment.isEmpty) return;
      final sanitizedSegment = segment.replaceAll('**', '');
      if (sanitizedSegment.isNotEmpty) {
        spans.add(TextSpan(text: sanitizedSegment, style: baseStyle));
      }
    }

    for (final match in _inlineTokenRegex.allMatches(text)) {
      if (match.start > cursor) {
        appendPlain(text.substring(cursor, match.start));
      }

      final boldText = match.group(1) ?? match.group(2);
      final codeText = match.group(3);
      final italicText = match.group(4);

      if (boldText != null) {
        spans.add(
          TextSpan(
            text: boldText,
            style: baseStyle.copyWith(
              fontWeight: FontWeight.w700,
              color: const Color(0xFF0F172A),
            ),
          ),
        );
      } else if (codeText != null) {
        spans.add(
          TextSpan(
            text: ' $codeText ',
            style: baseStyle.copyWith(
              fontWeight: FontWeight.w600,
              color: const Color(0xFF00695C),
              backgroundColor: const Color(0xFFE0F2F1),
            ),
          ),
        );
      } else if (italicText != null) {
        spans.add(
          TextSpan(
            text: italicText,
            style: baseStyle.copyWith(
              fontStyle: FontStyle.italic,
              color: const Color(0xFF334155),
            ),
          ),
        );
      }

      cursor = match.end;
    }

    if (cursor < text.length) {
      appendPlain(text.substring(cursor));
    }

    return spans.isEmpty ? [TextSpan(text: text, style: baseStyle)] : spans;
  }

  bool _isCalloutStart(String line) {
    final trimmed = line.trimLeft();
    return _calloutPrefixRegex.hasMatch(trimmed) || trimmed.startsWith('💡');
  }

  @override
  Widget build(BuildContext context) {
    final effectiveStyle = baseStyle ??
        const TextStyle(
          fontSize: 14,
          color: Color(0xFF1E293B),
          height: 1.52,
        );

    final cleaned = sanitizeDisplayText(text);
    if (cleaned.isEmpty) {
      return const SizedBox.shrink();
    }

    final lines = cleaned.split('\n');
    final blocks = <Widget>[];
    var i = 0;

    while (i < lines.length) {
      final line = lines[i];
      if (line.trim().isEmpty) {
        i++;
        continue;
      }

      final headingMatch = _headingRegex.firstMatch(line.trim());
      if (headingMatch != null) {
        blocks.add(
          Padding(
            padding: EdgeInsets.only(top: blocks.isEmpty ? 0 : 6, bottom: 4),
            child: Text.rich(
              TextSpan(
                children: parseInlineSpans(
                  headingMatch.group(1)!.trim(),
                  baseStyle: effectiveStyle.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0F172A),
                  ),
                ),
              ),
            ),
          ),
        );
        i++;
        continue;
      }

      final numberedMatch = _numberedItemRegex.firstMatch(line);
      if (numberedMatch != null) {
        final indexLabel = '${numberedMatch.group(1)}.';
        final content = numberedMatch.group(2)!.trim();
        blocks.add(
          Padding(
            padding: EdgeInsets.only(top: blocks.isEmpty ? 0 : 4, bottom: 2),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 24,
                  child: Text(
                    indexLabel,
                    style: effectiveStyle.copyWith(
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF00796B),
                    ),
                  ),
                ),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: parseInlineSpans(content, baseStyle: effectiveStyle),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
        i++;
        continue;
      }

      final bulletMatch = _bulletItemRegex.firstMatch(line);
      if (bulletMatch != null) {
        final indentCount = (bulletMatch.group(1) ?? '').length;
        final isSubBullet = indentCount >= 2;
        final content = bulletMatch.group(2)!.trim();
        blocks.add(
          Padding(
            padding: EdgeInsets.only(
              left: isSubBullet ? 22 : 4,
              top: blocks.isEmpty ? 0 : 3,
              bottom: 2,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 1, right: 8),
                  child: Text(
                    isSubBullet ? '◦' : '•',
                    style: effectiveStyle.copyWith(
                      fontWeight: FontWeight.w700,
                      color: isSubBullet ? const Color(0xFF475569) : const Color(0xFF00897B),
                    ),
                  ),
                ),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: parseInlineSpans(content, baseStyle: effectiveStyle),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
        i++;
        continue;
      }

      // Gom các dòng văn bản thường liên tiếp thành một đoạn hoàn chỉnh
      final paragraphLines = <String>[line.trimRight()];
      i++;
      while (i < lines.length) {
        final next = lines[i];
        if (next.trim().isEmpty ||
            _headingRegex.hasMatch(next.trim()) ||
            _numberedItemRegex.hasMatch(next) ||
            _bulletItemRegex.hasMatch(next) ||
            _isCalloutStart(next)) {
          break;
        }
        paragraphLines.add(next.trimRight());
        i++;
      }

      final paragraphText = paragraphLines.join('\n').trim();
      final isCallout = _isCalloutStart(paragraphLines.first);

      if (isCallout) {
        blocks.add(
          Container(
            width: double.infinity,
            margin: EdgeInsets.only(top: blocks.isEmpty ? 0 : 8, bottom: 2),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF0FDFA),
              borderRadius: BorderRadius.circular(10),
              border: const Border(
                left: BorderSide(color: Color(0xFF00897B), width: 3),
              ),
            ),
            child: Text.rich(
              TextSpan(
                children: parseInlineSpans(
                  paragraphText,
                  baseStyle: effectiveStyle.copyWith(
                    fontSize: 13.5,
                    color: const Color(0xFF134E4A),
                  ),
                ),
              ),
            ),
          ),
        );
      } else {
        blocks.add(
          Padding(
            padding: EdgeInsets.only(top: blocks.isEmpty ? 0 : 8, bottom: 2),
            child: Text.rich(
              TextSpan(
                children: parseInlineSpans(paragraphText, baseStyle: effectiveStyle),
              ),
            ),
          ),
        );
      }
    }

    return SelectionArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: blocks,
      ),
    );
  }
}

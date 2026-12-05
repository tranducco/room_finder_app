import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:room_finder_app/presentation/home/widgets/chat_markdown_content.dart';

void main() {
  group('ChatMarkdownContent Formatting & Sanitization Tests', () {
    test('toPlainText strips raw Markdown markers and bot prefix cleanly', () {
      const raw = '''
🤖 **Trợ lý ảo:** Mức giá **100.000 VNĐ/tháng** cho tiền nước là **khá phổ biến**.

1. **Tính theo đầu người:**
   - Nếu là **100k/người/tháng** thì rất hợp lý.

*Mẹo nhỏ:* Nên hỏi kỹ chủ nhà trước khi ký.
👉 Xem chi tiết ngay: [ROOM_ID: room_cau_giay_01]
''';

      final plain = ChatMarkdownContent.toPlainText(raw);
      expect(plain, isNot(contains('**')));
      expect(plain, isNot(contains('[ROOM_ID:')));
      expect(plain, isNot(contains('Trợ lý ảo:')));
      expect(plain, contains('Mức giá 100.000 VNĐ/tháng'));
      expect(plain, contains('• Nếu là 100k/người/tháng'));
      expect(plain, contains('Mẹo nhỏ: Nên hỏi kỹ chủ nhà trước khi ký.'));
    });

    testWidgets('ChatMarkdownContent renders bold, italic, lists and callout without raw ** tokens', (
      WidgetTester tester,
    ) async {
      const sampleReply = '''
🤖 **Trợ lý ảo:** Mức giá **100.000 VNĐ/tháng** cho tiền nước là **khá phổ biến** tại các khu nhà trọ.

1. **Tính theo đầu người hay theo phòng:**
  - Nếu là **100k/người/tháng** thì rất hợp lý.

*Mẹo nhỏ:* Nếu dùng đồng hồ riêng thì chỉ hết `50k - 70k/tháng`.
👉 Xem chi tiết ngay: [ROOM_ID: room_cg_01]
''';

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: ChatMarkdownContent(text: sampleReply),
            ),
          ),
        ),
      );

      // Không còn ký tự ** thô, không còn [ROOM_ID: ...], không còn tiền tố 🤖 **Trợ lý ảo:**
      expect(find.textContaining('**'), findsNothing);
      expect(find.textContaining('[ROOM_ID:'), findsNothing);
      expect(find.textContaining('Trợ lý ảo:'), findsNothing);

      // Các phần đã được định dạng hiển thị đầy đủ
      expect(find.text('1.'), findsOneWidget);
      expect(find.text('◦'), findsOneWidget);
      expect(find.textContaining('Mức giá ', findRichText: true), findsOneWidget);
      expect(find.textContaining('100.000 VNĐ/tháng', findRichText: true), findsOneWidget);
      expect(find.textContaining('Mẹo nhỏ:', findRichText: true), findsOneWidget);

      // Kiểm tra TextSpan đậm & nghiêng thực sự được tạo
      final richTexts = tester.widgetList<RichText>(find.byType(RichText)).toList();
      final allSpans = <TextSpan>[];
      void collectSpans(InlineSpan span) {
        if (span is TextSpan) {
          allSpans.add(span);
          span.children?.forEach(collectSpans);
        }
      }

      for (final rt in richTexts) {
        collectSpans(rt.text);
      }

      expect(
        allSpans.any((s) => s.text == '100.000 VNĐ/tháng' && s.style?.fontWeight == FontWeight.w700),
        isTrue,
      );
      expect(
        allSpans.any((s) => s.text == 'Mẹo nhỏ:' && s.style?.fontStyle == FontStyle.italic),
        isTrue,
      );
    });
  });
}

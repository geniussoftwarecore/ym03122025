import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/providers/locale_provider.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../core/services/ai_assistant_service.dart';
import '../../../../core/services/mock_ai_assistant_service.dart';

class AiWorkOrderAssistantPage extends ConsumerStatefulWidget {
  final String workOrderId;

  const AiWorkOrderAssistantPage({
    required this.workOrderId,
    super.key,
  });

  @override
  ConsumerState<AiWorkOrderAssistantPage> createState() => _AiWorkOrderAssistantPageState();
}

class _AiWorkOrderAssistantPageState extends ConsumerState<AiWorkOrderAssistantPage> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  final List<Map<String, dynamic>> _messages = [];
  bool _isLoading = false;
  final bool _isStreaming = false;
  late AiAssistantService _aiService;

  @override
  void initState() {
    super.initState();
    _aiService = MockAiAssistantService();
    _addInitialMessage();
  }

  void _addInitialMessage() {
    setState(() {
      _messages.add({
        'role': 'assistant',
        'content': 'مرحباً! أنا هنا لمساعدتك بخصوص أمر العمل #${widget.workOrderId}. يمكنك السؤال عن الحالة، الخدمات، الأسعار، أو الوقت المتوقع.',
        'timestamp': DateTime.now(),
      });
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage() async {
    final message = _messageController.text.trim();
    if (message.isEmpty || _isLoading || _isStreaming) return;

    _messageController.clear();

    setState(() {
      _messages.add({
        'role': 'user',
        'content': message,
        'timestamp': DateTime.now(),
      });
      _isLoading = true;
    });

    _scrollToBottom();

    try {
      final response = await _aiService.getAnswer(
        question: message,
        workOrderId: widget.workOrderId,
      );

      if (mounted) {
        setState(() {
          _messages.add({
            'role': 'assistant',
            'content': response,
            'timestamp': DateTime.now(),
          });
          _isLoading = false;
        });
        _scrollToBottom();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);

    return Directionality(
      textDirection: locale.textDirection,
      child: Scaffold(
        appBar: AppBar(
          title: Text('🤖 المساعد الذكي – أمر العمل #${widget.workOrderId}'),
          elevation: 0,
          backgroundColor: Colors.deepPurple,
          foregroundColor: Colors.white,
        ),
        body: Column(
          children: [
            Expanded(
              child: _messages.isEmpty
                  ? Center(
                      child: Text(
                        'لم تتم أي محادثة حتى الآن',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    )
                  : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.all(16),
                      itemCount: _messages.length,
                      itemBuilder: (context, index) {
                        final msg = _messages[index];
                        final isUser = msg['role'] == 'user';
                        final timestamp = msg['timestamp'] as DateTime;
                        final formattedTime = DateFormat('HH:mm').format(timestamp);

                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Column(
                            crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                            children: [
                              Align(
                                alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                                child: Container(
                                  constraints: BoxConstraints(
                                    maxWidth: MediaQuery.of(context).size.width * 0.8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isUser ? Colors.deepPurple : Colors.grey.shade200,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      if (!isUser)
                                        const Padding(
                                          padding: EdgeInsets.only(bottom: 8),
                                          child: Text(
                                            '🤖 المساعد الذكي',
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.deepPurple,
                                            ),
                                          ),
                                        ),
                                      SelectableText(
                                        msg['content'] ?? '',
                                        style: TextStyle(
                                          color: isUser ? Colors.white : Colors.black87,
                                          fontSize: 14,
                                          height: 1.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  formattedTime,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(
                  top: BorderSide(
                    color: Colors.grey.shade300,
                  ),
                ),
              ),
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: _messageController,
                      hintText: 'اسأل عن هذا الأمر...',
                      prefixIcon: Icons.chat_bubble_outline,
                      maxLines: null,
                      enabled: !_isLoading && !_isStreaming,
                    ),
                  ),
                  const SizedBox(width: 8),
                  FloatingActionButton(
                    mini: true,
                    onPressed: (_isLoading || _isStreaming || _messageController.text.isEmpty)
                        ? null
                        : _sendMessage,
                    backgroundColor: Colors.deepPurple,
                    child: const Icon(Icons.send),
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

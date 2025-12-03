class ChatMessage {
  final String id;
  final String senderId;
  final String senderName;
  final String role;
  final String text;
  final String? imageUrl;
  final DateTime timestamp;

  ChatMessage({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.role,
    required this.text,
    this.imageUrl,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'senderId': senderId,
    'senderName': senderName,
    'role': role,
    'text': text,
    'imageUrl': imageUrl,
    'timestamp': timestamp.toIso8601String(),
  };
}

class ChatRoom {
  final String chatId;
  final String type;
  final int? workOrderId;
  final List<String> participants;
  final List<int> participantIds;
  late List<ChatMessage> messages;
  final DateTime createdAt;
  DateTime? lastMessageAt;
  String? lastMessage;

  ChatRoom({
    required this.chatId,
    required this.type,
    this.workOrderId,
    required this.participants,
    required this.participantIds,
    List<ChatMessage>? initialMessages,
    required this.createdAt,
    this.lastMessageAt,
    this.lastMessage,
  }) {
    messages = initialMessages ?? [];
  }

  void addMessage(ChatMessage message) {
    messages.add(message);
    lastMessageAt = message.timestamp;
    lastMessage = message.text;
  }

  Map<String, dynamic> toJson() => {
    'chatId': chatId,
    'type': type,
    'workOrderId': workOrderId,
    'participants': participants,
    'participantIds': participantIds,
    'messages': messages.map((m) => m.toJson()).toList(),
    'createdAt': createdAt.toIso8601String(),
    'lastMessageAt': lastMessageAt?.toIso8601String(),
    'lastMessage': lastMessage,
  };
}

class MockChatRepository {
  static int _nextChatId = 1;
  static int _nextMessageId = 1;
  static final List<ChatRoom> mockChats = [];

  MockChatRepository() {
    _initializeMockData();
  }

  void _initializeMockData() {
    if (mockChats.isEmpty) {
      final now = DateTime.now();

      final chat1 = ChatRoom(
        chatId: 'chat_${_nextChatId++}',
        type: 'customer',
        workOrderId: 1,
        participants: ['أحمد علي (عميل)', 'محمد السلام (مبيعات)'],
        participantIds: [101, 1],
        createdAt: now.subtract(const Duration(days: 2)),
        lastMessageAt: now.subtract(const Duration(hours: 1)),
        lastMessage: 'شكرا على الخدمة الممتازة',
      );
      chat1.messages = [
        ChatMessage(
          id: 'msg_$_nextMessageId',
          senderId: '1',
          senderName: 'محمد السلام',
          role: 'Sales',
          text: 'أهلا وسهلا بك، كيف يمكن أساعدك؟',
          timestamp: now.subtract(const Duration(hours: 3)),
        ),
        ChatMessage(
          id: 'msg_${_nextMessageId + 1}',
          senderId: '101',
          senderName: 'أحمد علي',
          role: 'Customer',
          text: 'أريد أعرف حالة السيارة',
          timestamp: now.subtract(const Duration(hours: 2, minutes: 30)),
        ),
        ChatMessage(
          id: 'msg_${_nextMessageId + 2}',
          senderId: '1',
          senderName: 'محمد السلام',
          role: 'Sales',
          text: 'السيارة الآن قيد التنفيذ، المهندس يقدم الخدمات',
          timestamp: now.subtract(const Duration(hours: 2)),
        ),
        ChatMessage(
          id: 'msg_${_nextMessageId + 3}',
          senderId: '101',
          senderName: 'أحمد علي',
          role: 'Customer',
          text: 'شكرا على الخدمة الممتازة',
          timestamp: now.subtract(const Duration(hours: 1)),
        ),
      ];
      mockChats.add(chat1);
      _nextMessageId += 4;

      final chat2 = ChatRoom(
        chatId: 'chat_${_nextChatId++}',
        type: 'customer',
        workOrderId: 2,
        participants: ['فاطمة محمد (عميل)', 'محمد السلام (مبيعات)'],
        participantIds: [102, 1],
        createdAt: now.subtract(const Duration(days: 1)),
        lastMessageAt: now.subtract(const Duration(minutes: 30)),
        lastMessage: 'متى تكون السيارة جاهزة؟',
      );
      chat2.messages = [
        ChatMessage(
          id: 'msg_$_nextMessageId',
          senderId: '1',
          senderName: 'محمد السلام',
          role: 'Sales',
          text: 'مرحبا، كيف حالك؟',
          timestamp: now.subtract(const Duration(hours: 1)),
        ),
        ChatMessage(
          id: 'msg_${_nextMessageId + 1}',
          senderId: '102',
          senderName: 'فاطمة محمد',
          role: 'Customer',
          text: 'متى تكون السيارة جاهزة؟',
          timestamp: now.subtract(const Duration(minutes: 30)),
        ),
      ];
      mockChats.add(chat2);
      _nextMessageId += 2;

      final chat3 = ChatRoom(
        chatId: 'chat_${_nextChatId++}',
        type: 'internal',
        workOrderId: 1,
        participants: [
          'علي محمود (مهندس)',
          'سالم أحمد (مشرف)',
          'محمد السلام (مبيعات)',
        ],
        participantIds: [201, 301, 1],
        createdAt: now.subtract(const Duration(days: 2)),
        lastMessageAt: now.subtract(const Duration(minutes: 45)),
        lastMessage: 'تم الانتهاء من الفحص النهائي',
      );
      chat3.messages = [
        ChatMessage(
          id: 'msg_$_nextMessageId',
          senderId: '201',
          senderName: 'علي محمود',
          role: 'Engineer',
          text: 'انتهيت من الخدمة الأولى',
          timestamp: now.subtract(const Duration(hours: 4)),
        ),
        ChatMessage(
          id: 'msg_${_nextMessageId + 1}',
          senderId: '301',
          senderName: 'سالم أحمد',
          role: 'Supervisor',
          text: 'ممتاز، بدأ الفحص النهائي',
          timestamp: now.subtract(const Duration(hours: 3, minutes: 30)),
        ),
        ChatMessage(
          id: 'msg_${_nextMessageId + 2}',
          senderId: '301',
          senderName: 'سالم أحمد',
          role: 'Supervisor',
          text: 'تم الانتهاء من الفحص النهائي',
          timestamp: now.subtract(const Duration(minutes: 45)),
        ),
      ];
      mockChats.add(chat3);
      _nextMessageId += 3;
    }
  }

  Future<List<ChatRoom>> getChatsForUser(String userId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return mockChats
        .where(
          (chat) =>
              chat.participants.any((p) => p.contains(userId)) ||
              chat.participantIds.contains(int.tryParse(userId) ?? -1),
        )
        .toList();
  }

  Future<List<ChatRoom>> getCustomerChats() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return mockChats.where((chat) => chat.type == 'customer').toList();
  }

  Future<List<ChatRoom>> getInternalChats() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return mockChats.where((chat) => chat.type == 'internal').toList();
  }

  Future<ChatRoom?> getChatById(String chatId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      return mockChats.firstWhere((chat) => chat.chatId == chatId);
    } catch (e) {
      return null;
    }
  }

  Future<ChatRoom?> getOrCreateWorkOrderChat(int workOrderId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      return mockChats.firstWhere((chat) => chat.workOrderId == workOrderId);
    } catch (e) {
      final newChat = ChatRoom(
        chatId: 'chat_${_nextChatId++}',
        type: 'customer',
        workOrderId: workOrderId,
        participants: ['عميل', 'محمد السلام (مبيعات)'],
        participantIds: [100 + workOrderId, 1],
        createdAt: DateTime.now(),
      );
      mockChats.add(newChat);
      return newChat;
    }
  }

  Future<ChatRoom?> sendMessage(String chatId, ChatMessage message) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      final chat = mockChats.firstWhere((c) => c.chatId == chatId);
      chat.addMessage(message);
      return chat;
    } catch (e) {
      return null;
    }
  }

  Future<ChatRoom?> createNewChat({
    required String type,
    required List<String> participants,
    required List<int> participantIds,
    int? workOrderId,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final newChat = ChatRoom(
      chatId: 'chat_${_nextChatId++}',
      type: type,
      workOrderId: workOrderId,
      participants: participants,
      participantIds: participantIds,
      createdAt: DateTime.now(),
    );
    mockChats.add(newChat);
    return newChat;
  }

  Future<List<ChatRoom>> getAllChats() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return mockChats;
  }
}

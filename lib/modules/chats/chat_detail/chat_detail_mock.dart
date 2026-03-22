import '../../../data/models/chat_model.dart';
import '../../../data/models/message_model.dart';

class ChatDetailMock {
  static List<MessageModel> getMessages(ChatModel chat) {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    final today = DateTime.now();

    final m4 = MessageModel(
      id: "4",
      text: "No problem. It is addition of two-digit numbers. Did you try using carry method?",
      isMine: true,
      time: DateTime(today.year, today.month, today.day, 8, 21),
      status: MessageStatus.read,
    );

    final readMessages = [
      MessageModel(
        id: "y1",
        text: "Voice message",
        isMine: true,
        time: DateTime(yesterday.year, yesterday.month, yesterday.day, 22, 30),
        status: MessageStatus.read,
      ),
      MessageModel(
        id: "1",
        text: "Good evening Ma'am 😊",
        isMine: false,
        time: DateTime(today.year, today.month, today.day, 8, 21),
        status: MessageStatus.read,
      ),
      MessageModel(
        id: "2",
        text: "Good evening. Yes?",
        isMine: true,
        time: DateTime(today.year, today.month, today.day, 8, 21),
        status: MessageStatus.read,
      ),
      MessageModel(
        id: "3",
        text: "I did not understand the Maths homework question no. 3",
        isMine: false,
        time: DateTime(today.year, today.month, today.day, 8, 21),
        status: MessageStatus.read,
      ),
      m4,
      MessageModel(
        id: "5",
        text: "Yes but I am getting wrong answer. 😣",
        isMine: false,
        time: DateTime(today.year, today.month, today.day, 8, 21),
        status: MessageStatus.read,
        replyTo: m4,
      ),
      MessageModel(
        id: "6",
        text: "You forgot to carry 1 here. Check again and solve once more 👆",
        isMine: true,
        time: DateTime(today.year, today.month, today.day, 8, 22),
        status: MessageStatus.read,
      ),
      MessageModel(
        id: "7",
        text: "Okay, thank you 🙏",
        isMine: false,
        time: DateTime(today.year, today.month, today.day, 8, 22),
        status: MessageStatus.read,
      ),
      MessageModel(
        id: "8",
        text: "Reminder: Unit Test for English on Monday. Please revise Lesson 3.",
        isMine: true,
        time: DateTime(today.year, today.month, today.day, 8, 22),
        status: MessageStatus.read,
      ),
      MessageModel(
        id: "9",
        text: "Okay Ma'am",
        isMine: false,
        time: DateTime(today.year, today.month, today.day, 8, 22),
        status: MessageStatus.read,
      ),
    ];

    // Generate exactly chat.unreadCount unread messages
    final unreadMessages = List.generate(
      chat.unreadCount,
          (i) => MessageModel(
        id: "unread_$i",
        text: _unreadSamples[i % _unreadSamples.length],
        isMine: false,
        time: DateTime(
          today.year,
          today.month,
          today.day,
          9,
          10 + i,
        ),
        status: MessageStatus.sent, // sent = unread by teacher
      ),
    );

    return [...readMessages, ...unreadMessages];
  }

  static const _unreadSamples = [
    "Sir when is the next test?",
    "Can you share the syllabus again?",
    "Ma'am I didn't understand today's topic.",
    "When will results be out?",
    "Can I submit the assignment tomorrow?",
    "Sir please check my last assignment.",
    "Ma'am are you free for a doubt session?",
    "Thank you Ma'am!",
    "Okay I will try again.",
    "Sir the homework is too long 😅",
  ];
}
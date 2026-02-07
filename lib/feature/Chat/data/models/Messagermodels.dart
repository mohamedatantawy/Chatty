import 'package:cloud_firestore/cloud_firestore.dart';

class MessageModels {
  final String id;
  final String text;
  final DateTime time;
  final String senderId;
  final String receiverId;
  final String conversationId;
  final bool isRead;
  final String? status; // sent, delivered, read
  final String type; // text, image, video, etc.
  final bool isDateHeader;

  MessageModels({
    required this.id,
    required this.text,
    required this.time,
    required this.senderId,
    required this.receiverId,
    required this.conversationId,
    this.isRead = false,
    this.status = 'sent',
    this.type = 'text',
    this.isDateHeader = false,
  });

  // Factory method for creating date headers
  factory MessageModels.createDateHeader(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final messageDate = DateTime(date.year, date.month, date.day);

    String headerText;
    if (messageDate == today) {
      headerText = 'Today';
    } else if (messageDate == yesterday) {
      headerText = 'Yesterday';
    } else {
      headerText = '${date.day}/${date.month}/${date.year}';
    }

    return MessageModels(
      id: 'date_header_${date.millisecondsSinceEpoch}',
      text: headerText,
      time: date,
      senderId: '',
      receiverId: '',
      conversationId: '',
      isDateHeader: true,
    );
  }

  factory MessageModels.fromMap(Map<String, dynamic> map) {
    try {
      // Handle date headers
      if (map['isDateHeader'] == true) {
        return MessageModels(
          id: map['id'] ?? '',
          text: map['text'] ?? '',
          time: DateTime.parse(map['time'] ?? DateTime.now().toIso8601String()),
          senderId: map['senderId'] ?? '',
          receiverId: map['receiverId'] ?? '',
          conversationId: map['conversationId'] ?? '',
          isRead: map['isRead'] ?? false,
          status: map['status'] ?? 'sent',
          type: map['type'] ?? 'text',
          isDateHeader: true,
        );
      }

      // Handle regular messages
      Timestamp timestamp;
      if (map['time'] is Timestamp) {
        timestamp = map['time'] as Timestamp;
      } else if (map['time'] is String) {
        timestamp = Timestamp.fromDate(DateTime.parse(map['time']));
      } else {
        timestamp = Timestamp.now();
      }

      return MessageModels(
        id: map['id'] ?? '',
        text: map['text'] ?? '',
        time: timestamp.toDate(),
        senderId: map['senderId'] ?? '',
        receiverId: map['receiverId'] ?? '',
        conversationId: map['conversationId'] ?? '',
        isRead: map['isRead'] ?? false,
        status: map['status'] ?? 'sent',
        type: map['type'] ?? 'text',
      );
    } catch (e) {
      print('Error parsing message: $e');
      return MessageModels(
        id: 'error',
        text: 'Error loading message',
        time: DateTime.now(),
        senderId: '',
        receiverId: '',
        conversationId: '',
      );
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'text': text,
      'time': Timestamp.fromDate(time),
      'senderId': senderId,
      'receiverId': receiverId,
      'conversationId': conversationId,
      'isRead': isRead,
      'status': status,
      'type': type,
      'isDateHeader': isDateHeader,
    };
  }
}
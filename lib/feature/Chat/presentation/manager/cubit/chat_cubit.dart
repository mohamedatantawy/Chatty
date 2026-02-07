import 'package:bloc/bloc.dart';
import 'package:chatty/feature/Chat/data/models/Messagermodels.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:meta/meta.dart';

part 'chat_state.dart';

class ChatCubit extends Cubit<ChatState> {
  final FirebaseFirestore firestore;
  final String currentUserId;
  late String _conversationId;

  ChatCubit({
    required this.firestore,
    required this.currentUserId,
    required String otherUserId,
  }) : super(ChatInitial()) {
    _conversationId = _getConversationId(currentUserId, otherUserId);
    _initializeConversation(otherUserId);
  }

  // Generate unique conversation ID
  String _getConversationId(String userId1, String userId2) {
    final ids = [userId1, userId2]..sort();
    return '${ids[0]}_${ids[1]}';
  }

  // Initialize conversation if it doesn't exist
  Future<void> _initializeConversation(String otherUserId) async {
    try {
      final doc = await firestore
          .collection('conversations')
          .doc(_conversationId)
          .get();

      if (!doc.exists) {
        await firestore.collection('conversations').doc(_conversationId).set({
          'participants': [currentUserId, otherUserId],
          'participantsData': {
            currentUserId: {'lastSeen': FieldValue.serverTimestamp()},
            otherUserId: {'lastSeen': FieldValue.serverTimestamp()},
          },
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      print('Error initializing conversation: $e');
    }
  }

  // Stream messages with WhatsApp-like grouping
  Stream<List<MessageModels>> getMessagesStream() {
    return firestore
        .collection('conversations')
        .doc(_conversationId)
        .collection('messages')
        .orderBy('time', descending: false)
        .snapshots()
        .handleError((error) {
          print('Stream error: $error');
          emit(ChatError(message: 'Connection error: $error'));
        })
        .map((snapshot) {
          final messages = snapshot.docs.map((doc) {
            return MessageModels.fromMap({
              ...doc.data(),
              'id': doc.id,
            });
          }).toList();
          
          // Group messages by date
          return _groupMessagesByDate(messages);
        });
  }

  // Group messages by date (WhatsApp-style)
  List<MessageModels> _groupMessagesByDate(List<MessageModels> messages) {
    List<MessageModels> groupedMessages = [];
    DateTime? lastMessageDate;
    
    for (var message in messages) {
      final messageDate = DateTime(
        message.time.year,
        message.time.month,
        message.time.day,
      );
      
      // If this is the first message or date changed, add date header
      if (lastMessageDate == null || !_isSameDay(lastMessageDate, messageDate)) {
        groupedMessages.add(
          MessageModels.createDateHeader(messageDate),
        );
        lastMessageDate = messageDate;
      }
      
      groupedMessages.add(message);
    }
    
    return groupedMessages;
  }

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
           date1.month == date2.month &&
           date1.day == date2.day;
  }

  // Send message
  Future<void> sendMessage({
    required String text,
    required String receiverId,
  }) async {
    if (text.trim().isEmpty) return;

    try {
      emit(ChatSending());
      
      final messageId = firestore
          .collection('conversations')
          .doc(_conversationId)
          .collection('messages')
          .doc().id;

      final messageData = {
        'id': messageId,
        'text': text.trim(),
        'time': FieldValue.serverTimestamp(),
        'senderId': currentUserId,
        'receiverId': receiverId,
        'conversationId': _conversationId,
        'isRead': false,
        'type': 'text',
      };

      // Add message
      await firestore
          .collection('conversations')
          .doc(_conversationId)
          .collection('messages')
          .doc(messageId)
          .set(messageData);

      // Update conversation
      await firestore.collection('conversations').doc(_conversationId).set({
        'lastMessage': text.trim(),
        'lastMessageTime': FieldValue.serverTimestamp(),
        'lastMessageSenderId': currentUserId,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      // Mark as delivered to receiver
      await _markMessageAsDelivered(messageId, receiverId);
      
      emit(ChatMessageSent());
    } catch (e) {
      emit(ChatError(message: 'Failed to send message: $e'));
      rethrow;
    }
  }

  // Mark message as delivered
  Future<void> _markMessageAsDelivered(String messageId, String receiverId) async {
    try {
      await firestore
          .collection('conversations')
          .doc(_conversationId)
          .collection('messages')
          .doc(messageId)
          .update({
        'status': 'delivered',
        'deliveredAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error marking as delivered: $e');
    }
  }

  // Mark message as read
  Future<void> markMessageAsRead(String messageId) async {
    try {
      await firestore
          .collection('conversations')
          .doc(_conversationId)
          .collection('messages')
          .doc(messageId)
          .update({
        'isRead': true,
        'readAt': FieldValue.serverTimestamp(),
        'status': 'read',
      });
    } catch (e) {
      print('Error marking as read: $e');
    }
  }

  // Update user's last seen
  Future<void> updateLastSeen() async {
    try {
      await firestore.collection('conversations').doc(_conversationId).update({
        'participantsData.$currentUserId.lastSeen': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error updating last seen: $e');
    }
  }

  // Get other user's status (online/offline/last seen)
  Stream<Map<String, dynamic>> getOtherUserStatus(String otherUserId) {
    return firestore
        .collection('conversations')
        .doc(_conversationId)
        .snapshots()
        .map((snapshot) {
          final data = snapshot.data();
          if (data == null) return {'isOnline': false, 'lastSeen': null};
          
          final participantData = data['participantsData'] as Map<String, dynamic>? ?? {};
          final otherUserData = participantData[otherUserId] as Map<String, dynamic>? ?? {};
          
          final lastSeen = (otherUserData['lastSeen'] as Timestamp?)?.toDate();
          
          // Check if user is online (last seen within 1 minute)
          final isOnline = lastSeen != null && 
            DateTime.now().difference(lastSeen).inMinutes < 1;
          
          return {
            'isOnline': isOnline,
            'lastSeen': lastSeen,
          };
        });
  }

  bool isMyMessage(MessageModels message) {
    return message.senderId == currentUserId;
  }
}
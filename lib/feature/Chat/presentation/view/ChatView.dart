import 'package:chatty/feature/Chat/data/models/Messagermodels.dart';
import 'package:chatty/feature/Chat/presentation/manager/cubit/chat_cubit.dart';
import 'package:chatty/feature/auth/data/models/UserModels.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ChatView extends StatefulWidget {
  const ChatView({super.key, required this.user});
  final UserModel user;
  
  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late ChatCubit _chatCubit;
  String _currentUserId = '';

  @override
  void initState() {
    super.initState();
    _currentUserId = FirebaseAuth.instance.currentUser?.uid ?? '';
    _chatCubit = ChatCubit(
      firestore: FirebaseFirestore.instance,
      currentUserId: _currentUserId,
      otherUserId: widget.user.uid,
    );
    
    print('🤖 Chat Initialized:');
    print('   👤 Current User: $_currentUserId');
    print('   👥 Other User: ${widget.user.uid} (${widget.user.name})');
  }

  void _sendMessage() {
    final messageText = _controller.text.trim();
    if (messageText.isEmpty) return;

    print('📤 Sending message: "$messageText" to ${widget.user.name}');
    
    _chatCubit.sendMessage(
      text: messageText,
      receiverId: widget.user.uid,
    );

    _controller.clear();
    
    // Scroll to bottom after sending
    Future.delayed(const Duration(milliseconds: 300), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      }
    });
  }

  // Format time like WhatsApp: 10:30 AM or 22:30
  String _formatTime(DateTime time) {
    final hour = time.hour;
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  // Format date headers like WhatsApp
  String _formatDateHeader(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final messageDate = DateTime(date.year, date.month, date.day);

    if (messageDate == today) return 'TODAY';
    if (messageDate == yesterday) return 'YESTERDAY';
    
    // Format: 15 Jan 2024
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _chatCubit,
      child: Scaffold(
        backgroundColor: const Color(0xFF0C1317), // WhatsApp dark background
        appBar: AppBar(
          backgroundColor: const Color(0xFF1F2C33), // WhatsApp appbar color
          foregroundColor: Colors.white,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
          title: Row(
            children: [
              CircleAvatar(
                backgroundColor: Colors.green,
                radius: 18,
                child: Text(
                  widget.user.name?.isNotEmpty == true 
                      ? widget.user.name![0].toUpperCase()
                      : '?',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.user.name ?? 'Unknown',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    StreamBuilder<Map<String, dynamic>>(
                      stream: _chatCubit.getOtherUserStatus(widget.user.uid),
                      initialData: {'isOnline': false, 'lastSeen': null},
                      builder: (context, snapshot) {
                        final data = snapshot.data ?? {'isOnline': false, 'lastSeen': null};
                        final isOnline = data['isOnline'] ?? false;
                        final lastSeen = data['lastSeen'] as DateTime?;
                        
                        if (isOnline) {
                          return const Text(
                            'online',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.green,
                            ),
                          );
                        } else if (lastSeen != null) {
                          return Text(
                            'last seen ${_formatTimeForStatus(lastSeen)}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          );
                        } else {
                          return const Text(
                            '',
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.videocam, size: 24),
              onPressed: () {},
            ),
            IconButton(
              icon: const Icon(Icons.call, size: 22),
              onPressed: () {},
            ),
            PopupMenuButton(
              icon: const Icon(Icons.more_vert),
              color: const Color(0xFF23323B),
              itemBuilder: (context) => [
                PopupMenuItem(
                  child: Row(
                    children: const [
                      Icon(Icons.info, color: Colors.white70),
                      SizedBox(width: 12),
                      Text('Contact info', style: TextStyle(color: Colors.white)),
                    ],
                  ),
                ),
                PopupMenuItem(
                  child: Row(
                    children: const [
                      Icon(Icons.block, color: Colors.white70),
                      SizedBox(width: 12),
                      Text('Block', style: TextStyle(color: Colors.white)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
        body: Column(
          children: [
            // Chat Messages Area
            Expanded(
              child: StreamBuilder<List<MessageModels>>(
                stream: _chatCubit.getMessagesStream(),
                builder: (context, snapshot) {
                  // Show loading
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF00A884),
                      ),
                    );
                  }

                  // Show error
                  if (snapshot.hasError) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.error_outline, size: 48, color: Colors.red),
                          const SizedBox(height: 16),
                          Text(
                            'Error loading messages',
                            style: TextStyle(color: Colors.grey.shade400),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF00A884),
                            ),
                            onPressed: () {},
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    );
                  }

                  // Get messages
                  final messages = snapshot.data ?? [];
                  
                  // Scroll to bottom when messages load
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    _scrollToBottom();
                  });

                  // Empty state
                  if (messages.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.chat_bubble_outline,
                            size: 80,
                            color: Colors.grey.shade600,
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'Start a conversation',
                            style: TextStyle(
                              fontSize: 20,
                              color: Colors.grey.shade300,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 40),
                            child: Text(
                              'Send your first message to ${widget.user.name ?? "this user"}',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.grey.shade500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  // Display messages
                  return ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final message = messages[index];
                      
                      // Check if this is a date header
                      if (message.isDateHeader) {
                        return _buildDateHeader(message);
                      }
                      
                      // Check if message is from me (current user)
                      final isMyMessage = message.senderId == _currentUserId;
                      
                      return _buildMessageBubble(message, isMyMessage);
                    },
                  );
                },
              ),
            ),
            
            // Message Input Area
            _buildMessageInput(),
          ],
        ),
      ),
    );
  }

  // Build date header (like WhatsApp)
  Widget _buildDateHeader(MessageModels header) {
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 16),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFF1F2C33),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          header.text,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  // Build message bubble (MY messages on RIGHT, OTHER on LEFT)
  Widget _buildMessageBubble(MessageModels message, bool isMyMessage) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: Row(
        mainAxisAlignment: isMyMessage 
            ? MainAxisAlignment.end  // MY messages on RIGHT
            : MainAxisAlignment.start, // THEIR messages on LEFT
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Their avatar (only for their messages, show on first in sequence)
          if (!isMyMessage) ...[
            CircleAvatar(
              backgroundColor: Colors.green,
              radius: 14,
              child: Text(
                widget.user.name?.isNotEmpty == true 
                    ? widget.user.name![0].toUpperCase()
                    : '?',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
          
          // Message bubble
          Flexible(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.7,
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: isMyMessage 
                    ? const Color(0xFF005C4B) // MY message color (WhatsApp green)
                    : const Color(0xFF1F2C33), // THEIR message color (WhatsApp grey)
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(8),
                  topRight: const Radius.circular(8),
                  bottomLeft: isMyMessage 
                      ? const Radius.circular(8)  // MY message: rounded left bottom
                      : const Radius.circular(2), // THEIR message: sharp left bottom
                  bottomRight: isMyMessage 
                      ? const Radius.circular(2)  // MY message: sharp right bottom
                      : const Radius.circular(8), // THEIR message: rounded right bottom
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Message text
                  Text(
                    message.text,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                    ),
                  ),
                  
                  // Time and status
                  const SizedBox(height: 4),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Time
                      Text(
                        _formatTime(message.time),
                        style: TextStyle(
                          color: isMyMessage 
                              ? Colors.green.shade200 
                              : Colors.grey.shade400,
                          fontSize: 11,
                        ),
                      ),
                      
                      // Status ticks only for MY messages
                      if (isMyMessage) ...[
                        const SizedBox(width: 4),
                        Icon(
                          message.isRead 
                              ? Icons.done_all  // Double tick for read
                              : Icons.done,     // Single tick for sent/delivered
                          size: 14,
                          color: message.isRead
                              ? Colors.blue.shade300  // Blue for read
                              : Colors.grey.shade400, // Grey for sent/delivered
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
          
          // Spacing for my messages
          if (isMyMessage) const SizedBox(width: 8),
        ],
      ),
    );
  }

  // Build message input field (like WhatsApp)
  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.all(8),
      color: const Color(0xFF1F2C33),
      child: SafeArea(
        child: Row(
          children: [
            // Emoji button
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFF2A3942),
                borderRadius: BorderRadius.circular(24),
              ),
              child: IconButton(
                icon: const Icon(Icons.emoji_emotions_outlined, 
                    color: Colors.grey),
                onPressed: () {},
              ),
            ),
            
            const SizedBox(width: 8),
            
            // Text input field
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF2A3942),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        style: const TextStyle(color: Colors.white),
                        maxLines: 5,
                        minLines: 1,
                        decoration: const InputDecoration(
                          hintText: 'Message',
                          hintStyle: TextStyle(color: Colors.grey),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                        ),
                        onSubmitted: (_) => _sendMessage(),
                        textInputAction: TextInputAction.send,
                      ),
                    ),
                    
                    // Attachment button
                    IconButton(
                      icon: const Icon(Icons.attach_file, color: Colors.grey),
                      onPressed: () {},
                    ),
                    
                    // Camera button
                    IconButton(
                      icon: const Icon(Icons.camera_alt, color: Colors.grey),
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(width: 8),
            
            // Send button
            BlocBuilder<ChatCubit, ChatState>(
              builder: (context, state) {
                final isSending = state is ChatSending;
                final hasText = _controller.text.trim().isNotEmpty;
                
                return Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: hasText 
                        ? const Color(0xFF00A884) // Green when has text
                        : const Color(0xFF2A3942), // Grey when empty
                  ),
                  child: IconButton(
                    icon: isSending
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Icon(
                            hasText ? Icons.send : Icons.mic,
                            color: Colors.white,
                            size: 22,
                          ),
                    onPressed: hasText ? _sendMessage : () {},
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // Format time for status (like WhatsApp)
  String _formatTimeForStatus(DateTime time) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final messageDate = DateTime(time.year, time.month, time.day);
    
    if (messageDate == today) {
      // Today: show time only
      final hour = time.hour;
      final minute = time.minute.toString().padLeft(2, '0');
      return 'at $hour:$minute';
    } else if (now.difference(time).inDays == 1) {
      // Yesterday
      final hour = time.hour;
      final minute = time.minute.toString().padLeft(2, '0');
      return 'yesterday at $hour:$minute';
    } else {
      // Older: show date
      final day = time.day;
      final month = time.month;
      final year = time.year;
      return 'on $day/$month/$year';
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _chatCubit.close();
    super.dispose();
  }
}
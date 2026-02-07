part of 'chat_cubit.dart';

@immutable
sealed class ChatState {}

class ChatInitial extends ChatState {}

class ChatLoading extends ChatState {}

class ChatSending extends ChatState {}

class ChatMessageSent extends ChatState {}

class ChatLoaded extends ChatState {
  final List<MessageModels> messages;
  
  ChatLoaded({required this.messages});
}

class ChatError extends ChatState {
  final String message;
  
  ChatError({required this.message});
}
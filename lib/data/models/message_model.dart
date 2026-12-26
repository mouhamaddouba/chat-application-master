// ignore_for_file: overridden_fields
import 'package:chat_application/data/models/replay_model.dart';
import 'package:chat_application/data/models/sender_model.dart';
import 'package:chat_application/domain/entities/message_entity.dart';

import 'file_model.dart';

class MessageModel extends MessagesEntity {
  @override
  String? sId;
  @override
  String? chatId;
  SenderModel? sender;
  @override
  String? content;
  List<ReplayModel>? replies;
  List<String>? likes;
  @override
  String? status;
  @override
  String? createdDate;
  FileModel? file;
  @override
  String? contentType;

  @override
  MessageModel(
      {this.sId,
      this.chatId,
      this.sender,
      this.content,
      this.replies,
      this.likes,
      this.status,
      this.file,
      this.contentType,
      this.createdDate})
      : super(
          fileEntity: file,
          replyList: replies ?? [],
          likesList: likes ?? [],
          senderEntity: sender,
        );

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    final replies = <ReplayModel>[];
    final likes = <String>[];
    if (json['replies'] != null) {
      json['replies'].forEach((v) {
        replies.add(ReplayModel.fromJson(v));
      });
    }
    if (json['likes'] != null) {
      json['likes'].forEach((v) {
        likes.add(v);
      });
    }

    return MessageModel(
      sId: json['_id'],
      contentType: json['contentType'],
      file: json['file'] != null ? FileModel.fromJson(json['file']) : null,
      chatId: json['chatId'],
      sender:
          json['sender'] != null ? SenderModel.fromJson(json['sender']) : null,
      content: json['content'],
      status: json['status'],
      createdDate: json['createdDate'],
      likes: likes,
      replies: replies,
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = sId;
    data['chatId'] = chatId;
    if (sender != null) {
      data['sender'] = sender!.toJson();
    }
    data['content'] = content;
    if (replies != null) {
      data['replies'] = replies!.map((v) => v.toJson()).toList();
    }
    if (likes != null) {
      data['likes'] = likes!.map((v) => v).toList();
    }
    data['status'] = status;
    data['createdDate'] = createdDate;
    return data;
  }

  factory MessageModel.fromEntity(MessagesEntity entity) {
    final replies =
        entity.replyList.map((e) => ReplayModel.fromReplayEntity(e)).toList();
    return MessageModel(
      sId: entity.sId,
      createdDate: entity.createdDate,
      chatId: entity.chatId,
      content: entity.content,
      likes: entity.likesList,
      replies: replies,
      status: entity.status,
      sender: SenderModel.fromEntity(entity.senderEntity),
      contentType: entity.contentType,
      file: FileModel.fromEntity(entity.fileEntity),
    );
  }

  static String toStringFy(MessageModel? m) {
    return '"newDiscussion":{"sender":{"_id":"${m?.sender?.sId}","name":"${m?.sender?.name}","img":"${m?.sender?.img}"},"content":"${m?.content}","replies":[],"likes":[],"status":"open"}';
  }

  static String toStringFyWithFile(MessageModel? m) {
    return '"newDiscussion":{"sender":{"_id":"${m?.sender?.sId}","name":"${m?.sender?.name}","img":"${m?.sender?.img}"},"content":"${m?.content}","contentType":"${m?.contentType}","file":{"name":"${m?.file?.name}","url":"${m?.file?.url}","size":"${m?.file?.size}","ext":"${m?.file?.ext}"},"replies":[],"likes":[],"status":"open"}';
  }
}

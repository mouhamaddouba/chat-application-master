// ignore_for_file: overridden_fields
import 'package:chat_application/data/models/file_model.dart';
import 'package:chat_application/data/models/sender_model.dart';
import 'package:chat_application/domain/entities/replay_entity.dart';

class ReplayModel extends ReplayEntity {
  SenderModel? sender;
  @override
  String? content;

  List<String>? likes;
  @override
  String? sId;
  @override
  String? createdDate;

  //TODO: add this tow line to the replayTable
  FileModel? file;
  @override
  String? contentType;

  ReplayModel(
      {this.sender,
      this.content,
      this.likes,
      this.sId,
      this.contentType,
      this.createdDate,
      this.file})
      : super(likeList: likes ?? [], senderEntity: sender, fileEntity: file);

  factory ReplayModel.fromJson(Map<String, dynamic> json) {
    final likes = <String>[];
    if (json['likes'] != null) {
      json['likes'].forEach((v) {
        likes.add(v);
      });
    }

    return ReplayModel(
      sender:
          json['sender'] != null ? SenderModel.fromJson(json['sender']) : null,
      content: json['content'],
      contentType: json['contentType'],
      sId: json['_id'],
      file: json['file'] != null ? FileModel.fromJson(json['file']) : null,
      createdDate: json['createdDate'],
      likes: likes,
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (sender != null) {
      data['sender'] = sender!.toJson();
    }
    data['content'] = content;
    data['contentType'] = contentType;
    data['file'] = file?.toJson();
    if (likes != null) {
      data['likes'] = likes!.map((v) => v).toList();
    }
    data['_id'] = sId;
    data['createdDate'] = createdDate;
    return data;
  }

  factory ReplayModel.fromReplayEntity(ReplayEntity entity) {
    return ReplayModel(
      sender: SenderModel.fromEntity(entity.senderEntity),
      likes: entity.likeList,
      content: entity.content,
      createdDate: entity.createdDate,
      sId: entity.sId,
    );
  }

  /// The `newReply` object sent to the socket server.
  static Map<String, dynamic> toSocketMap(ReplayModel r) => {
        'sender': {
          '_id': r.sender?.sId,
          'name': r.sender?.name,
          'img': r.sender?.img,
        },
        'content': r.content,
        if (r.file != null && r.file?.url != null) ...{
          'contentType': r.contentType,
          'file': r.file!.toJson(),
        } else
          'contentType': 'text',
        'likes': const [],
      };
}

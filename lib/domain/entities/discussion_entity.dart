class DiscussionEntity {
  final int? id;
  final String? image;
  final String? writer;
  final String? linkedSource;
  final String? date;
  final String? content;
  final int? replyCount;
  final int? likeCount;
  final bool? status;

  DiscussionEntity(
      {this.id,
      this.image,
      this.writer,
      this.linkedSource,
      this.date,
      this.content,
      this.replyCount,
      this.likeCount,
      this.status});
}

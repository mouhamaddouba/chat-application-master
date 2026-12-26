import 'package:chat_application/di/git_it.dart';
import 'package:chat_application/domain/entities/file_entity.dart';
import 'package:chat_application/domain/entities/file_param.dart';
import 'package:chat_application/domain/entities/group_entitiy.dart';
import 'package:chat_application/domain/entities/message_entity.dart';
import 'package:chat_application/domain/entities/personal_entity.dart';
import 'package:chat_application/domain/entities/user_entity.dart';
import 'package:chat_application/domain/usecases/uploade_file.dart';
import 'package:chat_application/presentation/cubits/archive_discussion/archive_discussion_cubit.dart';
import 'package:chat_application/presentation/cubits/change_status/change_status_cubit.dart';
import 'package:chat_application/presentation/cubits/edit_discussion/edit_discussion_cubit.dart';
import 'package:chat_application/presentation/cubits/like_message/like_message_cubit.dart';
import 'package:chat_application/presentation/cubits/new_message/new_message_cubit.dart';
import 'package:chat_application/presentation/cubits/play_sound/play_sound_cubit.dart';
import 'package:chat_application/presentation/cubits/send_replay/send_replay_cubit.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/extentions/string_extension.dart';
import '../../../common/utilities/attachment_store.dart';
import '../../../common/utilities/choose_file_from_phone.dart';
import '../../../common/utilities/download_file.dart';
import '../../../common/utilities/show_toast_message.dart';
import '../../motion/sheet.dart';
import '../../motion/soft_route.dart';
import '../../theme/tokens.dart';
import '../../widgets/kit.dart';
import '../discussion/discussion_screen.dart';
import '../photo/photo_screen.dart';
import '../share/share_sheet.dart';
import 'discussion_card.dart';

/// The chat a screen is showing, and every action on its discussions.
/// Shared by the conversation and the replies screen.
class ChatScope {
  ChatScope({
    required this.user,
    required this.isGroup,
    this.group,
    this.personal,
  });

  final UserEntity user;
  final bool isGroup;
  final GroupEntity? group;
  final PersonalEntity? personal;

  String get chatId => (isGroup ? group?.sId : personal?.sId) ?? '';
  String get myId => user.id ?? '';
  GroupEntity get g => group ?? GroupEntity();
  PersonalEntity get p => personal ?? PersonalEntity();

  /// Uploads a picked file; null when it failed (a toast says why).
  Future<FileEntity?> upload(BuildContext context, PickedAttachment file) async {
    final result = await getItInstance<UploadeFile>()
        .call(FileParam(name: file.name, url: file.path, ext: file.extension));
    return result.fold((l) {
      showToastMessage(message: 'upload_failed', color: context.mounted ? context.tokens.danger : null);
      return null;
    }, (f) {
      // Keep the picked bytes under the uploaded url so images show at once.
      final bytes = AttachmentStore.get(file.path);
      if (bytes != null && f.url != null && AttachmentStore.get(f.url) == null) {
        AttachmentStore.putAt(f.url!, bytes);
      }
      return f;
    });
  }

  Future<bool> sendDiscussion(BuildContext context, String text, PickedAttachment? attachment) async {
    FileEntity? file;
    if (attachment != null) {
      file = await upload(context, attachment);
      if (file == null) return false;
    }
    if (!context.mounted) return false;
    final cubit = getItInstance<NewMessageCubit>();
    await cubit.addMessage(
      context: context,
      isGroup: isGroup,
      group: g,
      personal: p,
      content: text,
      file: file,
    );
    final ok = cubit.state is NewMessageSuccessfully;
    await cubit.close();
    return ok;
  }

  Future<bool> sendReply(BuildContext context, MessagesEntity m, String text,
      PickedAttachment? attachment) async {
    FileEntity? file;
    if (attachment != null) {
      file = await upload(context, attachment);
      if (file == null) return false;
    }
    if (!context.mounted) return false;
    final cubit = getItInstance<SendReplayCubit>();
    await cubit.sendReplay(
      context: context,
      isGroup: isGroup,
      group: g,
      personal: p,
      content: text,
      discussionId: m.sId ?? '',
      file: file,
    );
    return cubit.state is SendReplaySuccessfully;
  }

  DiscussionActions actions(BuildContext context) => DiscussionActions(
        onLike: (m, like) {
          HapticFeedback.lightImpact();
          if (like) context.read<PlaySoundCubit>().playEffect('like_disc');
          final cubit = getItInstance<LikeMessageCubit>();
          cubit
              .addLikeToMessage(
                context: context,
                isGroup: isGroup,
                group: g,
                personal: p,
                type: like ? 'like' : 'dislike',
                discussionId: m.sId ?? '',
                userId: myId,
              )
              .whenComplete(cubit.close);
        },
        onShare: (m) => showShareSheet(context, message: m, currentChatId: chatId),
        onStatus: (m, status) {
          if (status == 'close') context.read<PlaySoundCubit>().playEffect('close_disc');
          getItInstance<ChangeStatusCubit>().changeStatus(
            context: context,
            isGroup: isGroup,
            group: g,
            personal: p,
            status: status,
            discussionId: m.sId ?? '',
          );
        },
        onArchive: (m) {
          context.read<PlaySoundCubit>().playEffect('archive_disc');
          context.read<ArchiveDiscussionCubit>().archive(id: m.sId ?? '');
        },
        onEdit: (m) => _edit(context, m),
        onOpenThread: (m) => Navigator.of(context).push(SoftRoute(
          builder: (_) => BlocProvider.value(
            value: context.read<ArchiveDiscussionCubit>(),
            child: DiscussionScreen(scope: this, discussionId: m.sId ?? ''),
          ),
        )),
        onOpenImage: (url, tag, name) => Navigator.of(context).push(
          PhotoRoute(url: url, heroTag: tag, title: name),
        ),
        onOpenFile: (file) async {
          final url = file.url ?? '';
          final opened = await openAttachment(url);
          if (!opened) showToastMessage(message: 'file_preview_demo');
        },
        onReply: (m) => (text, file) => sendReply(context, m, text, file),
      );

  Future<void> _edit(BuildContext context, MessagesEntity m) async {
    final controller = TextEditingController(text: m.content ?? '');
    final saved = await showSoftSheet<String>(
      context,
      builder: (sheet) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('edit_discussion'.t(sheet), style: sheet.text.titleLarge),
            const SizedBox(height: 14),
            SoftField(
              controller: controller,
              hint: 'write_your_discussion'.t(sheet),
              icon: Icons.edit_rounded,
              maxLines: 6,
              minLines: 3,
              autofocus: true,
            ),
            const SizedBox(height: 16),
            SoftButton(
              label: 'save'.t(sheet),
              onTap: () => Navigator.pop(sheet, controller.text.trim()),
            ),
          ],
        ),
      ),
    );
    if (saved == null || saved.isEmpty || saved == m.content || !context.mounted) return;
    final cubit = getItInstance<EditDiscussionCubit>();
    await cubit.editMessage(
      context: context,
      isGroup: isGroup,
      group: g,
      personal: p,
      discussionId: m.sId ?? '',
      discussionContent: saved,
    );
    await cubit.close();
    showToastMessage(message: 'edit_saved');
  }
}

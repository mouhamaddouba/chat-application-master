import 'package:chat_application/common/constants/translation_constants.dart';
import 'package:chat_application/common/extentions/string_extension.dart';
import 'package:chat_application/di/git_it.dart';
import 'package:chat_application/domain/entities/group_entitiy.dart';
import 'package:chat_application/domain/entities/message_entity.dart';
import 'package:chat_application/domain/entities/personal_entity.dart';
import 'package:chat_application/domain/entities/user_entity.dart';
import 'package:chat_application/presentation/cubits/archive_discussion/archive_discussion_cubit.dart';
import 'package:chat_application/presentation/screens/conversation/widget/discussion_list_item_widget.dart';
import 'package:chat_application/presentation/themes/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../cubits/fetch_archive_messages/fetch_archive_messages_cubit.dart';
import '../../layouts/custom_error_layou.dart';
import '../../layouts/custom_loading_layout.dart';

class ArchiveScreen extends StatefulWidget {
  final UserEntity user;
  final bool isGroup;
  final GroupEntity? group;
  final PersonalEntity? personal;
  final List<MessagesEntity> messages;
  const ArchiveScreen(
      {Key? key,
      required this.user,
      this.messages = const [],
      required this.isGroup,
      this.group,
      this.personal})
      : super(key: key);

  @override
  State<ArchiveScreen> createState() => _ArchiveScreenState();
}

class _ArchiveScreenState extends State<ArchiveScreen> {
  late FetchArchiveMessagesCubit fetchArchiveMessagesCubit;

  @override
  void initState() {
    fetchArchiveMessagesCubit = getItInstance<FetchArchiveMessagesCubit>()
      ..fetchArchiveMessages(
        chatId:
            (widget.isGroup ? widget.group?.sId : widget.personal?.sId) ?? '',
        context: context,
        offset: 0,
        limit: 20,
      );
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final archiveCubit = BlocProvider.of<ArchiveDiscussionCubit>(context)
      ..clearArchiveDiscussion();
    return Scaffold(
      backgroundColor: AppColors.screenBackgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.cornflowerBlue,
        title: Row(
          children: [
            CircleAvatar(
                backgroundColor: AppColors.orchid,
                radius: 20,
                child: SvgPicture.asset('assets/svgs/archive_dis_icon.svg',
                    color: Colors.white)),
            const SizedBox(width: 8),
            Text(TranslationConstants.archivedDiscussion.t(context)),
          ],
        ),
      ),
      body: BlocBuilder<FetchArchiveMessagesCubit, FetchArchiveMessagesState>(
          builder: (context, archivedMessagesState) {
        if (archivedMessagesState is FetchArchivedMessagesLoading) {
          return const CustomLoadingLayout();
        }
        if (archivedMessagesState is FetchArchivedMessagesError) {
          return CustomErrorLayout(message: archivedMessagesState.message);
        }
        if (archivedMessagesState is FetchArchivedMessagesSuccessfully) {
          return archivedMessagesState.archivedMessages.isNotEmpty
              ? ListView.builder(
                  padding:
                      const EdgeInsets.symmetric(vertical: 16, horizontal: 6),
                  itemCount: archivedMessagesState.archivedMessages.length,
                  itemBuilder: (context, index) {
                    return DiscussionListItemWidget(
                      user: widget.user,
                      group: widget.group,
                      personal: widget.personal,
                      isGroup: widget.isGroup,
                      message: archivedMessagesState.archivedMessages[index],
                      archiveCubit: archiveCubit,
                    );
                  },
                )
              : const Center(
                  child: Text('There is no archived message'),
                );
        }
        return const SizedBox();
      }),
    );
  }
}

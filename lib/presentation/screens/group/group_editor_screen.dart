import 'package:chat_application/di/git_it.dart';
import 'package:chat_application/domain/entities/group_entitiy.dart';
import 'package:chat_application/domain/entities/personal_entity.dart';
import 'package:chat_application/domain/entities/user_entity.dart';
import 'package:chat_application/presentation/cubits/create_group/create_group_cubit.dart';
import 'package:chat_application/presentation/cubits/fetch_chat/fetch_chat_cubit.dart';
import 'package:chat_application/presentation/cubits/fetch_members/fetch_members_cubit.dart';
import 'package:chat_application/presentation/cubits/update_group/update_group_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/extentions/string_extension.dart';
import '../../../common/utilities/choose_file_from_phone.dart';
import '../../../common/utilities/convet_file_to_base64_format.dart';
import '../../../common/utilities/show_toast_message.dart';
import '../../motion/entrance.dart';
import '../../motion/motion.dart';
import '../../motion/pressable.dart';
import '../../theme/tokens.dart';
import '../../widgets/avatar.dart';
import '../../widgets/kit.dart';
import '../../widgets/net_image.dart';
import '../../widgets/states.dart';

/// Create a group, or edit one when [group] is given.
class GroupEditorScreen extends StatefulWidget {
  const GroupEditorScreen({super.key, required this.user, this.group});

  final UserEntity user;
  final GroupEntity? group;

  @override
  State<GroupEditorScreen> createState() => _GroupEditorScreenState();
}

class _GroupEditorScreenState extends State<GroupEditorScreen> {
  late final _name = TextEditingController(text: widget.group?.name ?? '');
  late final _description = TextEditingController(text: widget.group?.description ?? '');
  final _members = getItInstance<FetchMembersCubit>();
  final _create = getItInstance<CreateGroupCubit>();
  final _update = getItInstance<UpdateGroupCubit>();
  late final Set<String> _selected = {
    ...?widget.group?.membersIds.where((id) => id != widget.user.id),
  };
  PickedAttachment? _logo;
  String _q = '';

  bool get _editing => widget.group != null;

  @override
  void initState() {
    super.initState();
    _name.addListener(() => setState(() {}));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _members.fetchMembersFromLocalSource(context: context);
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _members.close();
    _create.close();
    _update.close();
    super.dispose();
  }

  Future<void> _pickLogo() async {
    final file = await chooseFileFromPhone(imagesOnly: true);
    if (file != null && mounted) setState(() => _logo = file);
  }

  void _save() {
    FocusScope.of(context).unfocus();
    final name = _name.text.trim();
    if (name.isEmpty) return;
    if (_editing) {
      final g = widget.group!;
      final updated = GroupEntity(
        sId: g.sId,
        type: 'group',
        name: name,
        description: _description.text.trim(),
        membersIds: [if (widget.user.id != null) widget.user.id!, ..._selected],
        logo: _logo == null ? g.logo : convertFileToBase64Format(_logo!.path),
        createdDate: g.createdDate,
        newNotifications: g.newNotifications,
        messageList: g.messageList,
      );
      _update.editGroup(
        context: context,
        group: updated,
        oldAndNewMembers: _selected.toList(),
        logo: _logo == null ? null : updated.logo,
      );
    } else {
      _create.createNewGroup(
        context: context,
        groupName: name,
        descriptionName: _description.text.trim(),
        membersIds: _selected.toList(),
        groupLogo: _logo?.path ?? '',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return MultiBlocListener(
      listeners: [
        BlocListener<CreateGroupCubit, CreateGroupState>(
          bloc: _create,
          listener: (context, state) {
            if (state is CreateGroupSuccessfully) {
              getItInstance<FetchChatCubit>().addGroup(state.group);
              showToastMessage(message: 'group_created', color: t.open);
              Navigator.pop(context);
            } else if (state is CreateGroupError) {
              showToastMessage(message: state.message, color: t.danger);
            }
          },
        ),
        BlocListener<UpdateGroupCubit, UpdateGroupState>(
          bloc: _update,
          listener: (context, state) {
            if (state is UpdateGroupSuccessfully) {
              final g = widget.group!;
              getItInstance<FetchChatCubit>().updateGroupInfo(
                group: GroupEntity(
                  sId: g.sId,
                  type: 'group',
                  name: _name.text.trim(),
                  description: _description.text.trim(),
                  membersIds: [if (widget.user.id != null) widget.user.id!, ..._selected],
                  logo: _logo == null ? g.logo : convertFileToBase64Format(_logo!.path),
                  createdDate: g.createdDate,
                  newNotifications: g.newNotifications,
                  messageList: g.messageList,
                ),
              );
              showToastMessage(message: 'group_saved', color: t.open);
              Navigator.pop(context);
            } else if (state is UpdateGroupError) {
              showToastMessage(message: state.message, color: t.danger);
            }
          },
        ),
      ],
      child: Scaffold(
        backgroundColor: t.canvas,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                child: Row(
                  children: [
                    IconBtn(
                      icon: Icons.close_rounded,
                      onTap: () => Navigator.maybePop(context),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        (_editing ? 'edit_group' : 'create_a_group').t(context),
                        style: context.text.titleLarge,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: BlocBuilder<FetchMembersCubit, FetchMembersState>(
                  bloc: _members,
                  builder: (context, state) {
                    final live = getItInstance<FetchChatCubit>().personals;
                    final people = live.isNotEmpty
                        ? live
                        : state is FetchMembersSuccessfully
                            ? state.members
                            : <PersonalEntity>[];
                    final filtered = people
                        .where((p) => _q.isEmpty || (p.name ?? '').toLowerCase().contains(_q))
                        .toList();
                    return ListView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(18, 10, 18, 120),
                      children: [
                        FadeSlideIn(child: Center(child: _LogoPicker(
                          seed: widget.group?.sId ?? _name.text,
                          url: widget.group?.logo,
                          picked: _logo,
                          onTap: _pickLogo,
                        ))),
                        const SizedBox(height: 20),
                        FadeSlideIn(
                          delay: const Duration(milliseconds: 60),
                          child: SoftField(
                            controller: _name,
                            hint: 'group_name'.t(context),
                            icon: Icons.forum_rounded,
                            textInputAction: TextInputAction.next,
                          ),
                        ),
                        const SizedBox(height: 12),
                        FadeSlideIn(
                          delay: const Duration(milliseconds: 100),
                          child: SoftField(
                            controller: _description,
                            hint: 'group_description'.t(context),
                            icon: Icons.notes_rounded,
                            maxLines: 3,
                            minLines: 2,
                          ),
                        ),
                        SectionLabel(
                          'members'.t(context),
                          trailing: AnimatedSwitcher(
                            duration: Motion.short,
                            child: Text(
                              'selected_count'.t(context).replaceFirst('{n}', '${_selected.length}'),
                              key: ValueKey(_selected.length),
                              style: context.text.labelMedium?.copyWith(color: t.accent),
                            ),
                          ),
                        ),
                        SoftSize(
                          child: _selected.isEmpty
                              ? const SizedBox(width: double.infinity)
                              : Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      for (final p in people.where((p) => _selected.contains(p.userDataEntity?.sId)))
                                        FadeSlideIn(
                                          key: ValueKey('chip-${p.sId}'),
                                          scaleFrom: 0.8,
                                          offset: Offset.zero,
                                          duration: Motion.base,
                                          child: _MemberChip(
                                            person: p,
                                            onRemove: () => setState(() => _selected.remove(p.userDataEntity?.sId)),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                        ),
                        SoftField(
                          hint: 'search_in_members'.t(context),
                          icon: Icons.search_rounded,
                          onChanged: (v) => setState(() => _q = v.trim().toLowerCase()),
                        ),
                        const SizedBox(height: 8),
                        if (people.isEmpty && (state is FetchMembersLoading || state is FetchMembersInitial))
                          const SizedBox(height: 240, child: SkeletonList(count: 3))
                        else
                          for (var i = 0; i < filtered.length; i++)
                            FadeSlideIn(
                              key: ValueKey(filtered[i].sId),
                              delay: Motion.stagger(i, stepMs: 35),
                              child: _MemberRow(
                                person: filtered[i],
                                selected: _selected.contains(filtered[i].userDataEntity?.sId),
                                onTap: () => setState(() {
                                  final id = filtered[i].userDataEntity?.sId;
                                  if (id == null) return;
                                  if (!_selected.remove(id)) _selected.add(id);
                                }),
                              ),
                            ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: SafeArea(
          minimum: const EdgeInsets.fromLTRB(18, 8, 18, 12),
          child: BlocBuilder<CreateGroupCubit, CreateGroupState>(
            bloc: _create,
            builder: (context, c) => BlocBuilder<UpdateGroupCubit, UpdateGroupState>(
              bloc: _update,
              builder: (context, u) => SoftButton(
                label: (_editing ? 'save' : 'create_group_button').t(context),
                icon: _editing ? Icons.check_rounded : Icons.add_rounded,
                loading: c is CreateGroupLoading || u is UpdateGroupLoading,
                onTap: _name.text.trim().isEmpty ? null : _save,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LogoPicker extends StatelessWidget {
  const _LogoPicker({required this.seed, required this.url, required this.picked, required this.onTap});
  final String seed;
  final String? url;
  final PickedAttachment? picked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Pressable(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(34),
            child: SizedBox.square(
              dimension: 104,
              child: picked != null
                  ? NetImage(
                      url: picked!.path,
                      fallback: Avatar(seed: seed, name: '', isGroup: true, size: 104),
                    )
                  : Avatar(seed: seed, name: '', url: url, isGroup: true, size: 104),
            ),
          ),
          PositionedDirectional(
            end: -4,
            bottom: -4,
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                gradient: t.thread,
                shape: BoxShape.circle,
                border: Border.all(color: t.canvas, width: 3),
              ),
              child: Icon(Icons.photo_camera_rounded, size: 18, color: t.onAccent),
            ),
          ),
        ],
      ),
    );
  }
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({required this.person, required this.selected, required this.onTap});
  final PersonalEntity person;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Pressable(
      onTap: onTap,
      pressedScale: 0.98,
      child: AnimatedContainer(
        duration: Motion.base,
        curve: Motion.settle,
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: selected ? t.accentSoft : t.surface,
          borderRadius: BorderRadius.circular(Gap.radiusM),
        ),
        child: Row(
          children: [
            Avatar(
                seed: person.userDataEntity?.sId ?? '',
                name: person.name,
                url: person.logo,
                size: 42),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(person.name ?? '', style: context.text.titleSmall),
                  if ((person.description ?? '').isNotEmpty)
                    Text(person.description!, style: context.text.bodySmall),
                ],
              ),
            ),
            AnimatedContainer(
              duration: Motion.base,
              curve: Motion.settle,
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                gradient: selected ? t.thread : null,
                shape: BoxShape.circle,
                border: selected ? null : Border.all(color: t.line, width: 2),
              ),
              child: AnimatedScale(
                scale: selected ? 1 : 0,
                duration: Motion.base,
                curve: Curves.easeOutBack,
                child: Icon(Icons.check_rounded, size: 16, color: t.onAccent),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MemberChip extends StatelessWidget {
  const _MemberChip({required this.person, required this.onRemove});
  final PersonalEntity person;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(4, 4, 8, 4),
      decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(99), boxShadow: t.softShadow),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Avatar(seed: person.userDataEntity?.sId ?? '', name: person.name, url: person.logo, size: 26),
          const SizedBox(width: 6),
          Text((person.name ?? '').split(' ').first, style: context.text.labelMedium?.copyWith(color: t.ink)),
          const SizedBox(width: 4),
          Pressable(
            onTap: onRemove,
            pressedScale: 0.8,
            child: Icon(Icons.close_rounded, size: 16, color: t.inkFaint),
          ),
        ],
      ),
    );
  }
}

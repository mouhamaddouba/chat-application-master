// import 'package:chat_application/common/extentions/string_extension.dart';
// import 'package:chat_application/presentation/cubits/emoji/emoji_cubit.dart';
// import 'package:chat_application/presentation/screens/conversation/widget/discussion_item_send_replay_widget.dart';
// import 'package:chat_application/presentation/screens/replay/widgets/replay_on_discussion_item_widget.dart';
// import 'package:chat_application/presentation/themes/app_colors.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import '../../../common/constants/translation_constants.dart';
// import '../../../di/git_it.dart';
// import '../../layouts/search_box.dart';
//
// class ReplayScreen extends StatefulWidget {
//   const ReplayScreen({Key? key}) : super(key: key);
//
//   @override
//   State<ReplayScreen> createState() => _ReplayScreenState();
// }
//
// class _ReplayScreenState extends State<ReplayScreen> {
//   bool isSearchFocused = false;
//   TextEditingController searchTextEditingController = TextEditingController();
//
//   @override
//   Widget build(BuildContext context) {
//     final emojiCubit = getItInstance<EmojiCubit>();
//
//     return Scaffold(
//       backgroundColor: AppColors.replyPageBackgroundColor,
//       appBar: AppBar(
//         titleSpacing: 0.0,
//         backgroundColor: AppColors.cornflowerBlue,
//         title: Text(TranslationConstants.repliesScreen.t(context)),
//         leading: SizedBox(
//           width: 24,
//           height: 24,
//           child: IconButton(
//             padding: const EdgeInsets.all(0),
//             onPressed: () {
//               Navigator.pop(context);
//             },
//             icon: const Icon(Icons.arrow_back),
//           ),
//         ),
//         actions: [
//           isSearchFocused
//               ? SearchBox(
//                   controller: searchTextEditingController,
//                   hint: TranslationConstants.searchInReplies.t(context),
//                 )
//               : const SizedBox(),
//           SizedBox(
//             width: 24,
//             height: 24,
//             child: IconButton(
//               padding: const EdgeInsets.only(left: 4.0),
//               icon: Icon(isSearchFocused ? Icons.clear : Icons.search),
//               onPressed: () {
//                 setState(() {
//                   isSearchFocused = !isSearchFocused;
//                   searchTextEditingController.text = '';
//                 });
//               },
//             ),
//           ),
//           // Padding(
//           //   padding: const EdgeInsets.only(right: 15),
//           //   child: SizedBox(
//           //     width: 24,
//           //     height: 24,
//           //     child: IconButton(
//           //       onPressed: () {},
//           //       icon: const Icon(Icons.more_vert),
//           //     ),
//           //   ),
//           // ),
//           SizedBox(width: 12.w),
//         ],
//
//         // actions: [
//
//         //   SizedBox(
//         //     width: 24.w,
//         //     height: 24.h,
//         //     child: IconButton(
//         //       padding: EdgeInsets.only(left: 4.0.w),
//         //       icon: const Icon(Icons.search),
//         //       onPressed: () {},
//         //     ),
//         //   ),
//         //   Padding(
//         //     padding: const EdgeInsets.only(right: 15),
//         //     child: SizedBox(
//         //       width: 24.w,
//         //       height: 24.h,
//         //       child: IconButton(
//         //         onPressed: () {},
//         //         icon: const Icon(Icons.more_vert),
//         //       ),
//         //     ),
//         //   ),
//         //   SizedBox(width: 8.w),
//         // ],
//       ),
//       body: BlocBuilder<EmojiCubit, bool>(
//         builder: (context, state) {
//           return SizedBox(
//             height: MediaQuery.of(context).size.height,
//             width: MediaQuery.of(context).size.width,
//             child: Column(
//               children: [
//                 Expanded(
//                   child: ListView.builder(
//                     padding: const EdgeInsets.symmetric(vertical: 20),
//                     itemCount: 20,
//                     itemBuilder: (context, index) {
//                       return const ReplayOnDiscussionItemWidget();
//                     },
//                   ),
//                 ),
//                 Padding(
//                   padding:
//                       const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
//                   child: DiscussionItemSendReplyWidget(emojiCubit: emojiCubit),
//                 ),
//               ],
//             ),
//           );
//         },
//       ),
//     );
//   }
// }

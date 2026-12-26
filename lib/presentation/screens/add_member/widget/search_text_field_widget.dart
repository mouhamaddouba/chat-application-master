// import 'package:chat_application/presentation/themes/app_colors.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import '../../../cubits/search/search_text_cubit.dart';
//
// class SearchTextFieldWidget extends StatelessWidget {
//   final TextEditingController controller;
//   const SearchTextFieldWidget({
//     Key? key,
//     required this.controller,
//   }) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     final searchCubit = BlocProvider.of<SearchTextCubit>(context);
//     return Container(
//       color: AppColors.containerSearchFieldColor,
//       padding: EdgeInsets.symmetric(horizontal: 19.5.w, vertical: 10.17.h),
//       child: SizedBox(
//         width: 388.99.w,
//         height: 44.h,
//         child: Container(
//           decoration: const BoxDecoration(
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.grey,
//                 blurRadius: 6,
//               ),
//             ],
//           ),
//           child: TextField(
//             controller: controller,
//             onChanged: (newValue) {
//               searchCubit.onSearchTextChanged(newValue);
//             },
//             decoration: InputDecoration(
//                 hintMaxLines: 1,
//                 alignLabelWithHint: true,
//                 border: const OutlineInputBorder(
//                   borderRadius: BorderRadius.all(Radius.circular(5)),
//                   borderSide: BorderSide.none,
//                 ),
//                 filled: true,
//                 fillColor: AppColors.replyPageBackgroundColor,
//                 contentPadding: EdgeInsets.only(
//                     left: 12.w, right: 12.44.h, top: 12.h, bottom: 11.h),
//                 // border: InputBorder.none,
//                 hintText: 'Search',
//                 hintStyle: const TextStyle(color: AppColors.searchIconColor),
//                 suffixIcon: const Icon(
//                   Icons.search,
//                   color: AppColors.searchIconColor,
//                 )),
//           ),
//         ),
//       ),
//       height: 70.34.h,
//     );
//   }
// }

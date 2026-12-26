import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class SearchBoxLayout extends StatelessWidget {
  final String hint;
  final Function? onChange;
  final EdgeInsetsGeometry margin;

  const SearchBoxLayout(
      {Key? key,
      this.hint = '',
      required this.onChange,
      this.margin = const EdgeInsets.all(0)})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      decoration: const ShapeDecoration(
        gradient: LinearGradient(
          colors: [Color(0xffEAEAF5), Color(0xFFffffff)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [0.0, 0.4],
          tileMode: TileMode.clamp,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(4.0)),
        ),
      ),
      child: SizedBox(
          height: 40,
          child: TextField(
            onChanged: (value) {
              onChange == null ? null : onChange!(value);
            },
            expands: false,
            style: const TextStyle(fontSize: 16.0, color: Colors.black54),
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.all(12.0),
              suffixIcon:Padding(
                padding: EdgeInsets.symmetric(horizontal: 10.w),
                child: SvgPicture.asset('assets/svgs/search.svg',
                width:16.w ,
                height: 16.h,
                 color: Colors.black26,),
              ),
               suffixIconConstraints: const BoxConstraints(
             minWidth: 15,
             minHeight: 15,
           ),
              hintText: hint,
              hintStyle: const TextStyle(color: Colors.black26),
              focusedBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: Colors.white),
                borderRadius: BorderRadius.circular(4.0),
              ),
              enabledBorder: const UnderlineInputBorder(
                borderSide: BorderSide.none,
              ),
            ),
          )),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LikeCountReplayItemWidget extends StatelessWidget {
  final bool likeOnRight;
  const LikeCountReplayItemWidget({
    Key? key,
    required this.likeOnRight,
  }) : super(key: key);

  likeOnLeftItem() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: SizedBox(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Container(
              width: 32.w,
              height: 32.h,
              decoration: const BoxDecoration(
                  color: Colors.blue,
                  borderRadius: BorderRadius.all(Radius.circular(30))),
              child: const Center(
                child: Icon(
                  Icons.thumb_up,
                  color: Colors.white,
                  size: 15,
                ),
              ),
            ),
            SizedBox(
              width: 3.1.w,
            ),
            const Text(
              '12',
              style: TextStyle(fontSize: 19),
            ),
          ],
        ),
      ),
    );
  }

  likeOnRightItem() {
    return SizedBox(
      child: Row(
        // crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          //  SizedBox(width: 3.1.w,),
          const Text(
            '5',
            style: TextStyle(fontSize: 12),
          ),
          SizedBox(
            width: 6.53.w,
          ),
          Container(
            width: 19.6.w,
            height: 19.6.h,
            decoration: const BoxDecoration(
                color: Colors.blue,
                borderRadius: BorderRadius.all(Radius.circular(30))),
            child: const Center(
              child: Icon(
                Icons.thumb_up,
                color: Colors.white,
                size: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return likeOnRight ? likeOnRightItem() : likeOnLeftItem();
  }
}

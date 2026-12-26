import 'package:flutter/material.dart';

class SettingBoxItemWidget extends StatelessWidget {
  final String? title;
  final double? textScale;
  final bool leftBorder;
  final bool rightBorder;
  final bool btnSelected;
  final Function? onTab;
  const SettingBoxItemWidget(
      {Key? key,
      this.title,
     required this.textScale,
      this.onTab,
      required this.leftBorder,
      required this.rightBorder,
      required this.btnSelected})
      : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Flexible(
      flex: 6,
      child: GestureDetector(
        onTap: () {
          onTab == null ? null : onTab!();
        },
        child: Material(
          color: const Color(0xFFFFFFFF),
          child: InkWell(
            child: Container(
              decoration: BoxDecoration(
                color: btnSelected
                    ? const Color(0xFFEEF1F0)
                    : const Color(0xFFFFFFFF),
                border: Border(
                  left: leftBorder
                      ? const BorderSide(color: Color(0xFFE8EEEB), width: 1)
                      : const BorderSide(color: Color(0xFFFFFFFF), width: 0),
                  right: rightBorder
                      ? const BorderSide(color: Color(0xFFE8EEEB), width: 1)
                      : const BorderSide(color: Color(0xFFFFFFFF), width: 0),
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                title!,
                textScaleFactor: textScale,
                style: TextStyle(
                  // ignore: prefer_const_constructors
                  color: btnSelected
                      ? const Color(0xFF444444)
                      : const Color(0xFF777777),
                  fontSize: 14,
                  fontWeight: btnSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

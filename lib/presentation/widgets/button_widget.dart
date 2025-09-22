import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'text_widget.dart';

buttonWidget({
  required BuildContext context,
  required double buttonWidth,
  required double buttonHeight,
  required String btnText,
  required Color color,
  required double fontSize,
  required double radius,
  Color? txtColor,
  String key = "",
  Color? shadowColor,
  required VoidCallback onPress,
  BorderSide? borderSide,
}) {
  ValueNotifier<bool> isPressed = ValueNotifier(false);
  return GestureDetector(
    onTapDown: (_) {
      isPressed.value = true;
    },
    onTapUp: (_) async {
      isPressed.value = false;
      await Future.delayed(const Duration(milliseconds: 50));
      onPress();
    },
    onTapCancel: () {
      isPressed.value = false;
    },
    child: Semantics(
      container: true,
      child: ValueListenableBuilder(
        valueListenable: isPressed,
        builder: (context, val, _) {
          return Stack(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 5),
                height: buttonHeight,
                width: buttonWidth,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: shadowColor ?? AppColors.grey,
                  borderRadius: BorderRadius.circular(13),
                ),
              ),

              Container(
                key: Key(key),
                alignment: Alignment.center,
                height: buttonHeight,
                width: buttonWidth,
                margin: EdgeInsets.only(top: val ? 5 : 0),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(radius),
                  color: val ? color.withOpacity(.6) : color,
                  border: Border.all(
                    style: BorderStyle.none,
                    color: AppColors.black,
                  ),
                ),
                child: TextWidget(
                  text: btnText,
                  color: txtColor ?? AppColors.white,
                  fontSize: fontSize,
                  fontWeight: FontWeight.bold,
                  textOverflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          );
        },
      ),
    ),
  );
}

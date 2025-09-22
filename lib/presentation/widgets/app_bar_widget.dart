import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:predict_play/presentation/widgets/app_colors.dart';
import 'package:predict_play/presentation/widgets/text_widget.dart';

class AppBarWidget extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool isLeading;

  const AppBarWidget({super.key, required this.title, required this.isLeading});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
  @override
  Widget build(BuildContext context) {
    return AppBar(
      leading: isLeading
          ? GestureDetector(
              onTap: () {
                Navigator.pop(context);
              },
              child: Icon(CupertinoIcons.chevron_left, color: AppColors.white),
            )
          : SizedBox(),
      backgroundColor: AppColors.deepPurple,
      centerTitle: true,
      elevation: 0,
      title: TextWidget(
        text: title,
        fontWeight: FontWeight.bold,
        fontSize: 27,
        color: AppColors.white,
      ),
    );
  }
}

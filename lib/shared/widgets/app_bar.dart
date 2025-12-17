import 'package:flutter/material.dart';
import 'package:flutter_application_11/core/theme/constants/the_colors.dart';
import 'package:flutter_application_11/core/theme/custom_theme/text_styles.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final Color backgroundColor;
  final double height;

  const CustomAppBar({
    super.key,
    required this.title,
    this.backgroundColor = TheColors.errorColor, // Default color
    this.height = 50, // Default height
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      child: AppBar(
        title: Text(
          title,
          style: TextStyles.siemreap(
            context,
            color: TheColors.bgColor,
            fontSize: 16,
          ),
        ),
        centerTitle: true,
        backgroundColor: backgroundColor,
        iconTheme: IconThemeData(
          color: TheColors.bgColor, // set your drawer icon color here
        ),
      ),
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(height);
}

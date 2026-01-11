import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'colors.dart';

class Styles {
  static final BoxDecoration roundedWhiteBoxStyle = BoxDecoration(
    borderRadius: BorderRadius.circular(30),
    color: AppColors.themeColorWhite,
    boxShadow: [
      BoxShadow(
        color: AppColors.themeColorOrange.withOpacity(0.2),
        blurRadius: 10,
        offset: const Offset(0, 4),
      ),
    ],
  );

  static final BoxDecoration orangeRectStyle = BoxDecoration(
    borderRadius: BorderRadius.circular(12),
    color: AppColors.themeColorOrange.withOpacity(0.8),
    // boxShadow: [
    //   BoxShadow(
    //     color: AppColors.themeColorOrange.withOpacity(0.2),
    //     blurRadius: 10,
    //     offset: const Offset(0, 4),
    //   ),
    // ],
  );


  static final BoxDecoration roundedTransparentBoxStyle = BoxDecoration(
    borderRadius: BorderRadius.circular(30),
    color: AppColors.themeColorTransparent,
    border: Border.all(
        color: AppColors.themeColorOrange,
        width: 1.5
    ),

  );

  static final BoxDecoration boxStyleBlue= BoxDecoration(
      borderRadius: BorderRadius.circular(30),
      color: AppColors.themeColorBlue
  );


  static final BoxDecoration boxStyleOrange= BoxDecoration(
      borderRadius: BorderRadius.circular(30),
      color: AppColors.themeColorOrange
  );


  static final BoxDecoration rectangularBoxStyle = BoxDecoration(
    borderRadius: BorderRadius.circular(15),
    color: AppColors.themeColorTransparent,
    border: Border.all(
      color: AppColors.themeColorOrange,
      width: 1.5
    ),

  );


  static final BoxDecoration roundedOrangeBoxStyle=BoxDecoration(
    borderRadius: BorderRadius.circular(30),
    color: AppColors.themeColorOrange
  );


  static final BoxDecoration profileBoxStyle=BoxDecoration(
    color: AppColors.themeColorOrange,
    borderRadius: BorderRadius.circular(15),

  );
  
  static final BoxDecoration cancelBtnStyle=BoxDecoration(
    color: AppColors.themeColorGrey,
    borderRadius: BorderRadius.circular(12)
  );

  static final BoxDecoration redBtnStyle=BoxDecoration(
    color: AppColors.themeColorRed,
    borderRadius: BorderRadius.circular(12)
  );

  static final BoxDecoration boxBorderGrey = BoxDecoration(
    borderRadius: BorderRadius.circular(20),
    border: Border.all(color: AppColors.themeColorGrey, width: 2),
  );

  static final TextStyle txtBoldBlack = TextStyle(
    color: AppColors.themeColorBlack,
    fontSize: 28,
    fontWeight: FontWeight.bold,
  );

  static final TextStyle errorTxtStyle = TextStyle(
    color: AppColors.themeColorRed,
    fontSize: 14,
  );

  static final TextStyle redTxtStyle = TextStyle(
    color: AppColors.themeColorRed,
    fontSize: 18,
    fontWeight: FontWeight.bold
  );

  static final TextStyle txtBoldOrange = TextStyle(
    color: AppColors.themeColorOrange,
    fontWeight: FontWeight.bold,
    fontSize: 22,
  );
  static final TextStyle txtBoldOrangeMid = TextStyle(
    color: AppColors.themeColorOrange,
    fontWeight: FontWeight.bold,
    fontSize: 18,
  );

  static final TextStyle txtBoldBlackMid = TextStyle(
    color: AppColors.themeColorBlack,
    fontSize: 20,
    fontWeight: FontWeight.bold,
  );

  static final TextStyle txtBoldBlackSmall = TextStyle(
    color: AppColors.themeColorBlack,
    fontSize: 15,
    fontWeight: FontWeight.bold,
  );

  static final TextStyle txtGreySmall = TextStyle(
    color: AppColors.themeColorGrey,
    fontWeight: FontWeight.bold,
    fontSize: 13,
  );

  static final TextStyle txtGreyMid = TextStyle(
    color: AppColors.themeColorGrey,
    fontSize: 15,
    fontWeight: FontWeight.bold,
  );


  static final TextStyle txtGreen = TextStyle(
    color: AppColors.themeColorGreen,
    fontSize: 18,
    fontWeight: FontWeight.bold,
  );

  static final TextStyle txtBtnWhite = TextStyle(
    color: AppColors.themeColorWhite,
    fontWeight: FontWeight.bold,
    fontSize: 18,
  );

  static final TextStyle txtMidWhite = TextStyle(
    color: AppColors.themeColorWhite,
    fontWeight: FontWeight.bold,
    fontSize: 20,
  );

  static final TextStyle txtMidWhiteSmall = TextStyle(
    color: AppColors.themeColorWhite,
    fontWeight: FontWeight.bold,

    fontSize: 18,
  );


  static final TextStyle txtMidWhiteMini = TextStyle(
    color: AppColors.themeColorWhite,
    fontWeight: FontWeight.bold,
    fontSize: 15,
  );

  static final TextStyle txtWhiteBigBold = TextStyle(
    color: AppColors.themeColorWhite,
    fontWeight: FontWeight.bold,
    fontSize: 30,
  );

  static final TextStyle txtFieldtxtStyle=TextStyle(
    color: AppColors.themeColorOrange,
    fontSize: 17,
    fontWeight: FontWeight.w600
  );


  static final TextStyle txtFieldtxtAddStyle=TextStyle(
    color: AppColors.themeColorBlack,
    fontSize: 17,
    fontWeight: FontWeight.w600
  );

  InputDecoration txtFormFieldStyle({
    required String label,
    String? hint,
    required IconData icon,
  }) {
    return InputDecoration(
      fillColor: AppColors.themeColorWhite,
      filled: true,
      hintText: label,
      hintStyle: Styles.txtFieldtxtStyle,
      prefixIcon: Icon(icon   , color: AppColors.themeColorOrange,size: 26,
          ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: AppColors.themeColorWhite
        )
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
              color: AppColors.themeColorWhite
          )
      ),
    );
  }



  InputDecoration txtFormFieldStyleAdd({
    required String label,
    String? hint,

  }) {
    return InputDecoration(
      fillColor: AppColors.themeColorGreyLight,
      filled: true,
      hintText: label,
      hintStyle: Styles.txtFieldtxtAddStyle,

      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: AppColors.themeColorWhite
        )
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
              color: AppColors.themeColorWhite
          )
      ),
    );
  }
}

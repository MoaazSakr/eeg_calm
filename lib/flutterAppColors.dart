import 'package:flutter/material.dart';

/// A class to hold the application's color palette.
class AppColors {
  // This class is not meant to be instantiated.
  AppColors._();

  // --- Theme-Agnostic Colors ---
  // These are the core colors from your design.
  static const Color primaryBlue = Color(0xFFA8D8EA);
  static const Color primaryPink = Color(0xFFFADADD);
  static const Color primaryGreen = Color(0xFFB6E2A1);
  static const Color primaryLavender = Color(0xFFCDB4DB);
  
  // Backgrounds
  static const Color lightBg = Color(0xFFFBFBFB); // الخلفية الرئيسية (ليست بيضاء)
  static const Color white = Color(0xFFFFFFFF); // لون البطاقات (أبيض)
  
  // Text
  static const Color textPrimary = Color(0xFF2d2d2d);
  static const Color textSecondary = Color(0xFF6b6b6b);
  
  // Gradients (from Login/Signup)
  static const Color gradientTop = Color(0xFFD6F3E5); // أخضر-أزرق فاتح
  static const Color gradientBottom = Color(0xFFE8DFF3); // بنفسجي فاتح

  // --- Light Theme Colors (:root) ---
  // Mapping the core colors to the theme variables.
    static const Color blueMist = AppColors.primaryBlue;
    static const Color softGreen = AppColors.primaryGreen;
    static const Color lavenderCalm = AppColors.primaryLavender;
    static const Color warmWhite = AppColors.lightBg; // تم التغيير من F6F5F2
    static const Color bakerMillerPink = AppColors.primaryPink;

    static const Color background = AppColors.lightBg; // خلفية التطبيق
    static const Color foreground = AppColors.textPrimary;
    static const Color card = AppColors.white; // خلفية البطاقات
    static const Color cardForeground = AppColors.textPrimary;
    static const Color popover = AppColors.white;
    static const Color popoverForeground = AppColors.textPrimary;
    
    static const Color primary = AppColors.primaryBlue;
    static const Color primaryForeground = AppColors.textPrimary;
    static const Color secondary = AppColors.primaryPink; // اللون الوردي
    static const Color secondaryForeground = AppColors.textPrimary;
    
    static const Color muted = AppColors.lightBg;
    static const Color mutedForeground = AppColors.textSecondary;
    static const Color accent = AppColors.primaryGreen;
    static const Color accentForeground = AppColors.textPrimary;
    static const Color destructive = AppColors.primaryPink; 
    static const Color destructiveForeground = AppColors.textPrimary;
    
    static const Color border = Color.fromRGBO(168, 216, 234, 0.2); 
    
    static const Color input = Colors.transparent; 
    static const Color inputBackground = AppColors.white;
    static const Color switchBackground = AppColors.primaryLavender;
    static const Color ring = AppColors.primaryBlue;

    static const Color chart1 = AppColors.primaryBlue;
    static const Color chart2 = AppColors.primaryGreen;
    static const Color chart3 = AppColors.primaryLavender;
    static const Color chart4 = AppColors.primaryPink;
    static const Color chart5 = AppColors.lightBg;

    static const Color sidebar = AppColors.white;
    static const Color sidebarForeground = Color(0xFF2d2d2d);
    static const Color sidebarPrimary = Color(0xFFA8D8EA);
    static const Color sidebarPrimaryForeground = Color(0xFF2d2d2d);
    static const Color sidebarAccent = Color(0xFFF6F5F2);
    static const Color sidebarAccentForeground = Color(0xFF2d2d2d);
    static const Color sidebarBorder = Color.fromRGBO(168, 216, 234, 0.2);
    static const Color sidebarRing = Color(0xFFA8D8EA);
  }



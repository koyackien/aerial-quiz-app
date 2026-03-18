import 'package:flutter/material.dart';

// ─── Brand Colors ────────────────────────────────────────────────────────────
class AppColors {
  AppColors._();

  // Primary
  static const primary       = Color(0xFF1D4ED8);
  static const primaryLight  = Color(0xFF3B82F6);
  static const primaryDark   = Color(0xFF1E3A8A);

  // Neutrals
  static const black         = Color(0xFF111827);
  static const grey900       = Color(0xFF1F2937);
  static const grey700       = Color(0xFF374151);
  static const grey500       = Color(0xFF6B7280);
  static const grey300       = Color(0xFFD1D5DB);
  static const grey100       = Color(0xFFF3F4F6);
  static const white         = Color(0xFFFFFFFF);

  // Semantic
  static const success       = Color(0xFF16A34A);
  static const successLight  = Color(0xFFDCFCE7);
  static const warning       = Color(0xFFD97706);
  static const warningLight  = Color(0xFFFEF3C7);
  static const error         = Color(0xFFDC2626);
  static const errorLight    = Color(0xFFFEE2E2);
  static const info          = Color(0xFF0284C7);
  static const infoLight     = Color(0xFFE0F2FE);

  // Background
  static const background    = Color(0xFFF9FAFB);
  static const surface       = Color(0xFFFFFFFF);
  static const surfaceAlt    = Color(0xFFF3F4F6);
}

// ─── Typography Sizes ────────────────────────────────────────────────────────
class AppTextSize {
  AppTextSize._();

  static const xs   = 11.0;
  static const sm   = 13.0;
  static const base = 15.0;
  static const md   = 16.0;
  static const lg   = 18.0;
  static const xl   = 20.0;
  static const xl2  = 24.0;
  static const xl3  = 30.0;
  static const xl4  = 36.0;
}

// ─── Spacing ─────────────────────────────────────────────────────────────────
class AppSpacing {
  AppSpacing._();

  static const xs   = 4.0;
  static const sm   = 8.0;
  static const md   = 12.0;
  static const base = 16.0;
  static const lg   = 20.0;
  static const xl   = 24.0;
  static const xl2  = 32.0;
  static const xl3  = 48.0;
  static const xl4  = 64.0;
}

// ─── Border Radius ───────────────────────────────────────────────────────────
class AppRadius {
  AppRadius._();

  static const xs   = 4.0;
  static const sm   = 8.0;
  static const md   = 12.0;
  static const lg   = 16.0;
  static const xl   = 20.0;
  static const xl2  = 24.0;
  static const full = 999.0;

  static BorderRadius get xsAll   => BorderRadius.circular(xs);
  static BorderRadius get smAll   => BorderRadius.circular(sm);
  static BorderRadius get mdAll   => BorderRadius.circular(md);
  static BorderRadius get lgAll   => BorderRadius.circular(lg);
  static BorderRadius get xlAll   => BorderRadius.circular(xl);
  static BorderRadius get fullAll => BorderRadius.circular(full);
}

// ─── Durations ───────────────────────────────────────────────────────────────
class AppDuration {
  AppDuration._();

  static const fast   = Duration(milliseconds: 150);
  static const normal = Duration(milliseconds: 300);
  static const slow   = Duration(milliseconds: 500);
  static const splash = Duration(milliseconds: 1500);
}

// ─── App Strings ─────────────────────────────────────────────────────────────
// Replace values here when reusing in a new project
class AppStrings {
  AppStrings._();

  static const appName    = 'My App';      // ← change this
  static const appVersion = 'v1.0.0';
  static const tagline    = 'Built with Flutter';

  // Auth
  static const login      = 'Login';
  static const logout     = 'Logout';
  static const username   = 'Username';
  static const password   = 'Password';

  // General
  static const save       = 'Save';
  static const cancel     = 'Cancel';
  static const confirm    = 'Confirm';
  static const delete     = 'Delete';
  static const edit       = 'Edit';
  static const add        = 'Add';
  static const search     = 'Search';
  static const loading    = 'Loading...';
  static const error      = 'Something went wrong';
  static const noData     = 'No data available';
  static const retry      = 'Retry';
}

// ─── API / Environment ───────────────────────────────────────────────────────
class AppConfig {
  AppConfig._();

  // ← change these per project
  static const baseUrl    = 'https://your-api.com/api';
  static const apiVersion = 'v1';
  static const timeout    = 30; // seconds

  static String get apiUrl => '$baseUrl/$apiVersion';
}

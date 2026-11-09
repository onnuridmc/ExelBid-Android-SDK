# AdMob 커스텀 이벤트(레거시 GMA) 샘플 R8/ProGuard 규칙

# Keep line numbers and source file names for debugging
-keepattributes SourceFile,LineNumberTable,InnerClasses,Signature,*Annotation*

# Generic Android optimizations
-optimizations !code/simplification/arithmetic,!code/simplification/cast,!field/*,!class/merging/*
-optimizationpasses 5
-allowaccessmodification
-dontpreverify

# ExelBid SDK (AdMob 커스텀 이벤트 어댑터 포함)
-keep class com.onnuridmc.exelbid.** { *; }

# Google Mobile Ads SDK
-keep class com.google.android.gms.ads.** { *; }

# GMA가 참조하지만 샘플의 compileSdk(34)에는 없는 Android 15(API 35) 클래스.
# R8 Missing class 오류 시 AGP가 생성하는 missing_rules.txt의 내용이다.
-dontwarn android.media.LoudnessCodecController$OnLoudnessCodecUpdateListener
-dontwarn android.media.LoudnessCodecController

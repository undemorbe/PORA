# Keep stack trace line numbers and source file info for Play Console and Crashlytics
-keepattributes SourceFile,LineNumberTable
-renamesourcefileattribute SourceFile

# Keep generic signatures and annotations used by reflection (Gson, Firebase, plugins)
-keepattributes *Annotation*,Signature,InnerClasses,EnclosingMethod

# Flutter wrapper and generated plugin registrant
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.embedding.**

# App native Android classes (MainActivity, PoraWidgetProvider, InterfaceSounds, PendingBought)
-keep class com.boris.pora.** { *; }

# flutter_local_notifications (scheduled notification serialization & ActionBroadcastReceiver)
-keep class com.dexterous.** { *; }
-keep class com.google.gson.reflect.TypeToken { *; }
-keep class * extends com.google.gson.reflect.TypeToken

# image_cropper (uCrop)
-keep class com.yalantis.ucrop.** { *; }
-dontwarn com.yalantis.ucrop**
-dontwarn okhttp3.**
-dontwarn okio.**

# home_widget
-keep class es.antonborri.home_widget.** { *; }

# in_app_purchase_android (Play Billing)
-keep class com.android.billingclient.** { *; }

# receive_sharing_intent
-keep class com.kasem.receive_sharing_intent.** { *; }

# flutter_secure_storage
-keep class com.it_nomads.fluttersecurestorage.** { *; }

# Firebase / Play Core optional classes
-dontwarn com.google.android.play.core.**
-dontwarn javax.annotation.**
-dontwarn com.google.errorprone.annotations.**

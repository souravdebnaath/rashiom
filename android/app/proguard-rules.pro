# Meta Audience Network references compile-time annotations that are not needed at runtime.
-dontwarn com.facebook.infer.annotation.Nullsafe
-dontwarn com.facebook.infer.annotation.Nullsafe$Mode

# ironSource / LevelPlay mediation
-keepclassmembers class com.ironsource.sdk.controller.IronSourceWebView$JSInterface {
    public *;
}
-keepclassmembers class * implements android.os.Parcelable {
    public static final android.os.Parcelable$Creator *;
}
-keep public class com.google.android.gms.ads.** {
    public *;
}
-keep public class com.google.ads.mediation.** {
    public *;
}
-dontwarn com.ironsource.**

# Room creates databases by reflection on the generated *_Impl class (used by
# WorkManager, which firebase_messaging and google_mobile_ads pull in). Without
# this, R8 strips it and the release build crashes at startup with
# "Failed to create an instance of androidx.work.impl.WorkDatabase".
-keep class * extends androidx.room.RoomDatabase { <init>(); }
-keep class androidx.work.impl.WorkDatabase_Impl { *; }

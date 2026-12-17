# Google Mobile Ads brings in WorkManager, whose Room database is created by
# reflection. Release R8 must keep the generated implementation and its
# no-argument constructor, or app startup fails in WorkManagerInitializer.
-keep class androidx.work.impl.WorkDatabase_Impl { *; }
-keep class * extends androidx.room.RoomDatabase {
    public <init>();
}

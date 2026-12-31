# Flutter shrinks release builds with R8 and reads this file automatically.
#
# The Newland, Caribe and Urovo jars only hold empty stub classes; the real classes
# are inside the handheld's Android system and are found by name. If R8 renames or
# removes the stubs, the hardware scanner stops working in release builds only.

# Newland
-keep class com.nlscan.android.scan.** { *; }

# Caribe (ScanDevice) and Urovo (ScanManager)
-keep class android.device.** { *; }

# Honeywell
-keep class com.honeywell.aidc.** { *; }

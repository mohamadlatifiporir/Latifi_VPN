# hev-socks5-tunnel binds its native methods to this class by name.
-keep class com.arman.firefoxvpn.Tun2Socks { *; }

# gomobile bridge and native method entrypoints must retain their names.
-keep class go.** { *; }
-keep class mobile.** { *; }
-keepclasseswithmembernames,includedescriptorclasses class * { native <methods>; }

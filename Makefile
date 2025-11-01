# This INCLUDE and LINK variables are so that we don't have to use ndk-build.
INCLUDE     = $(ANDROID_SDK_HOME)/ndk-bundle/toolchains/llvm/prebuilt/linux-x86_64/sysroot/usr/include
LINK        = $(ANDROID_SDK_HOME)/ndk-bundle/toolchains/llvm/prebuilt/linux-x86_64/sysroot/usr/lib/x86_64-linux-android/23
ANDROID_JAR = $(ANDROID_SDK_HOME)/platforms/android-23/android.jar

.PHONY: clean build install log

build: hello_signed.apk

install:
	# '-r' is for replacing existing app.
	adb install -r hello_signed.apk

log:
	adb logcat

clean:
	rm -r lib
	rm hello_*.apk
	rm hello_signed.apk*

hello_signed.apk: hello_unaligned.apk
	apksigner sign --ks hello_key --in hello_unaligned.apk --out hello_signed.apk

# This is for better compression, not really needed.
#hello_aligned.apk: hello_unaligned.apk
	# zipalign -v 4 hello_unaligned.apk hello_aligned.apk

hello_unaligned.apk: libhello.so AndroidManifest.xml
	aapt package -f -M AndroidManifest.xml -I $(ANDROID_JAR) -F hello_unaligned.apk
	# This is going to update hello_aigned.apk and put ibhello.so with it's directory structure preserved.
	zip -u hello_unaligned.apk lib/x86_64/libhello.so

libhello.so: hello.c
	# This file structure is needed for android to load our "library" correctly.
	mkdir -p lib/x86_64
	# Must be shared library.
	gcc -shared -I$(INCLUDE) hello.c -L$(LINK) -llog -landroid -o lib/x86_64/libhello.so

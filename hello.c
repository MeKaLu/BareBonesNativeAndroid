#include <stdarg.h>

#include <android/native_activity.h>
#include <android/log.h>

#include <jni.h>

#define LOG(...) ((void)__android_log_print(ANDROID_LOG_INFO, "libhello", __VA_ARGS__))

JNIEXPORT
void ANativeActivity_onCreate(ANativeActivity *activity, void *saved_state, size_t saved_state_size) {
    LOG("onCreate is called!");
}

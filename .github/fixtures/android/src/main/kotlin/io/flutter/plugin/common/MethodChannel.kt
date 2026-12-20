package io.flutter.plugin.common

class MethodCall(val method: String)

class MethodChannel(
    messenger: BinaryMessenger,
    name: String,
) {
    fun setMethodCallHandler(handler: MethodCallHandler?) = Unit

    fun interface MethodCallHandler {
        fun onMethodCall(call: MethodCall, result: Result)
    }

    interface Result {
        fun success(result: Any?)
        fun error(errorCode: String, errorMessage: String?, errorDetails: Any?)
        fun notImplemented()
    }
}

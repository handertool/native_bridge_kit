package io.flutter.plugin.common

class EventChannel(
    messenger: BinaryMessenger,
    name: String,
) {
    fun setStreamHandler(handler: StreamHandler?) = Unit

    interface StreamHandler {
        fun onListen(arguments: Any?, events: EventSink?)
        fun onCancel(arguments: Any?)
    }

    interface EventSink {
        fun success(event: Any?)
    }
}

package io.flutter.embedding.engine

import io.flutter.plugin.common.BinaryMessenger

class FlutterEngine {
    val dartExecutor = DartExecutor()
}

class DartExecutor {
    val binaryMessenger: BinaryMessenger = object : BinaryMessenger {}
}

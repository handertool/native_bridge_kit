@_exported import Foundation

public typealias FlutterResult = (Any?) -> Void
public typealias FlutterEventSink = (Any?) -> Void

public final class FlutterBinaryMessenger {
    public init() {}
}

public final class FlutterViewController {
    public let binaryMessenger = FlutterBinaryMessenger()

    public init() {}
}

public final class FlutterMethodCall {
    public let method: String

    public init(method: String) {
        self.method = method
    }
}

public typealias FlutterMethodCallHandler =
    (FlutterMethodCall, @escaping FlutterResult) -> Void

public final class FlutterMethodChannel {
    public init(name: String, binaryMessenger: FlutterBinaryMessenger) {}

    public func setMethodCallHandler(_ handler: FlutterMethodCallHandler?) {}
}

public protocol FlutterStreamHandler {
    func onListen(
        withArguments arguments: Any?,
        eventSink events: @escaping FlutterEventSink
    ) -> FlutterError?

    func onCancel(withArguments arguments: Any?) -> FlutterError?
}

public final class FlutterError {
    public init() {}
}

public final class FlutterEventChannel {
    public init(name: String, binaryMessenger: FlutterBinaryMessenger) {}

    public func setStreamHandler(_ handler: FlutterStreamHandler?) {}
}

public let FlutterMethodNotImplemented: Any = "FlutterMethodNotImplemented"

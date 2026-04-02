import Foundation
import CoreFoundation

// MARK: - MultitouchSupport private API types

public struct MTVector2 {
    public var x: Float
    public var y: Float

    public init(x: Float, y: Float) {
        self.x = x
        self.y = y
    }
}

public struct MTContact {
    public var frame: Int32
    public var timestamp: Double
    public var pathIndex: Int32
    public var state: Int32       // 4=makeTouch, 5=touching, 6=breaking, 7=lingering
    public var fingerID: Int32
    public var handID: Int32
    public var normalizedPosition: MTVector2
    public var zTotal: Float
    public var unknown1: Int32
    public var angle: Float
    public var majorAxis: Float
    public var minorAxis: Float
    public var absolutePosition: MTVector2
    public var unknown2: Int32
    public var unknown3: Int32
    public var zDensity: Float
    public var _padding0: Int32
    public var _padding1: Int32
    public var _padding2: Int32
    public var _padding3: Int32

    public init(
        frame: Int32 = 0, timestamp: Double = 0, pathIndex: Int32 = 0,
        state: Int32 = 0, fingerID: Int32 = 0, handID: Int32 = 0,
        normalizedPosition: MTVector2 = MTVector2(x: 0, y: 0),
        zTotal: Float = 0, unknown1: Int32 = 0, angle: Float = 0,
        majorAxis: Float = 0, minorAxis: Float = 0,
        absolutePosition: MTVector2 = MTVector2(x: 0, y: 0),
        unknown2: Int32 = 0, unknown3: Int32 = 0, zDensity: Float = 0
    ) {
        self.frame = frame
        self.timestamp = timestamp
        self.pathIndex = pathIndex
        self.state = state
        self.fingerID = fingerID
        self.handID = handID
        self.normalizedPosition = normalizedPosition
        self.zTotal = zTotal
        self.unknown1 = unknown1
        self.angle = angle
        self.majorAxis = majorAxis
        self.minorAxis = minorAxis
        self.absolutePosition = absolutePosition
        self.unknown2 = unknown2
        self.unknown3 = unknown3
        self.zDensity = zDensity
        self._padding0 = 0
        self._padding1 = 0
        self._padding2 = 0
        self._padding3 = 0
    }
}

// MARK: - Private framework function declarations

@_silgen_name("MTDeviceCreateList")
func MTDeviceCreateList() -> CFArray

@_silgen_name("MTRegisterContactFrameCallback")
func MTRegisterContactFrameCallback(_ device: OpaquePointer, _ callback: @convention(c) (OpaquePointer, UnsafeMutableRawPointer, Int32, Double, Int32) -> Void)

@_silgen_name("MTUnregisterContactFrameCallback")
func MTUnregisterContactFrameCallback(_ device: OpaquePointer, _ callback: @convention(c) (OpaquePointer, UnsafeMutableRawPointer, Int32, Double, Int32) -> Void)

@_silgen_name("MTDeviceStart")
func MTDeviceStart(_ device: OpaquePointer, _ mode: Int32)

@_silgen_name("MTDeviceStop")
func MTDeviceStop(_ device: OpaquePointer)

// MARK: - Callback

private func contactFrameCallback(
    device: OpaquePointer,
    rawContacts: UnsafeMutableRawPointer,
    numContacts: Int32,
    timestamp: Double,
    frame: Int32
) {
    let contacts = rawContacts.assumingMemoryBound(to: MTContact.self)
    let buffer = UnsafeBufferPointer(start: contacts, count: Int(numContacts))
    let arr = Array(buffer)
    let states = arr.map { "(\($0.pathIndex),s\($0.state))" }.joined(separator: " ")
    print("📍 n=\(numContacts) [\(states)]")
    TapDetector.shared.processFrame(contacts: arr, timestamp: timestamp)
}

// MARK: - MultitouchManager

class MultitouchManager {
    private var devices: [OpaquePointer] = []

    func start() {
        let cfList = MTDeviceCreateList()
        let count = CFArrayGetCount(cfList)
        devices = (0..<count).compactMap { i in
            CFArrayGetValueAtIndex(cfList, i).map { OpaquePointer($0) }
        }

        for device in devices {
            MTRegisterContactFrameCallback(device, contactFrameCallback)
            MTDeviceStart(device, 0)
        }

        print("✅ Tracking \(devices.count) multitouch device(s)")
    }

    func stop() {
        for device in devices {
            MTUnregisterContactFrameCallback(device, contactFrameCallback)
            MTDeviceStop(device)
        }
        devices.removeAll()
    }
}

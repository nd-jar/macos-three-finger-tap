import Foundation
@testable import ThreeFingerTapLib

// MARK: - Minimal test harness

var totalTests = 0
var passedTests = 0
var failedTests: [String] = []

func assert(_ condition: Bool, _ message: String, file: String = #file, line: Int = #line) {
    totalTests += 1
    if condition {
        passedTests += 1
        print("  ✓ \(message)")
    } else {
        failedTests.append("\(message) (\(file):\(line))")
        print("  ✗ \(message)")
    }
}

func assertEqual<T: Equatable>(_ a: T, _ b: T, _ message: String, file: String = #file, line: Int = #line) {
    totalTests += 1
    if a == b {
        passedTests += 1
        print("  ✓ \(message)")
    } else {
        failedTests.append("\(message): got \(a), expected \(b) (\(file):\(line))")
        print("  ✗ \(message): got \(a), expected \(b)")
    }
}

// MARK: - Helpers

func makeContact(pathIndex: Int32, state: Int32, x: Float = 0.5, y: Float = 0.5) -> MTContact {
    MTContact(
        pathIndex: pathIndex,
        state: state,
        normalizedPosition: MTVector2(x: x, y: y)
    )
}

func makeDetector() -> (TapDetector, () -> Int) {
    let detector = TapDetector()
    var tapCount = 0
    detector.onTapDetected = { tapCount += 1 }
    return (detector, { tapCount })
}

// MARK: - Tests

func testThreeFingerTapDetected() {
    print("\n📋 testThreeFingerTapDetected")
    let (detector, getTapCount) = makeDetector()
    let t = 1.0

    // 3 fingers touch down
    detector.processFrame(contacts: [
        makeContact(pathIndex: 1, state: 4, x: 0.3, y: 0.5),
        makeContact(pathIndex: 2, state: 4, x: 0.5, y: 0.5),
        makeContact(pathIndex: 3, state: 4, x: 0.7, y: 0.5),
    ], timestamp: t)
    assertEqual(getTapCount(), 0, "Тап не должен сработать пока пальцы касаются")

    // Fingers still touching
    detector.processFrame(contacts: [
        makeContact(pathIndex: 1, state: 5, x: 0.3, y: 0.5),
        makeContact(pathIndex: 2, state: 5, x: 0.5, y: 0.5),
        makeContact(pathIndex: 3, state: 5, x: 0.7, y: 0.5),
    ], timestamp: t + 0.02)
    assertEqual(getTapCount(), 0, "Всё ещё касаются — тапа нет")

    // Fingers releasing (state 6)
    detector.processFrame(contacts: [
        makeContact(pathIndex: 1, state: 6, x: 0.3, y: 0.5),
        makeContact(pathIndex: 2, state: 6, x: 0.5, y: 0.5),
        makeContact(pathIndex: 3, state: 6, x: 0.7, y: 0.5),
    ], timestamp: t + 0.05)
    assertEqual(getTapCount(), 1, "Тап тремя пальцами обнаружен")
}

func testTwoFingerTapNotDetected() {
    print("\n📋 testTwoFingerTapNotDetected")
    let (detector, getTapCount) = makeDetector()
    let t = 1.0

    detector.processFrame(contacts: [
        makeContact(pathIndex: 1, state: 4, x: 0.3, y: 0.5),
        makeContact(pathIndex: 2, state: 4, x: 0.7, y: 0.5),
    ], timestamp: t)

    detector.processFrame(contacts: [
        makeContact(pathIndex: 1, state: 6, x: 0.3, y: 0.5),
        makeContact(pathIndex: 2, state: 6, x: 0.7, y: 0.5),
    ], timestamp: t + 0.05)
    assertEqual(getTapCount(), 0, "Два пальца не вызывают тап")
}

func testFourFingerTapNotDetected() {
    print("\n📋 testFourFingerTapNotDetected")
    let (detector, getTapCount) = makeDetector()
    let t = 1.0

    detector.processFrame(contacts: [
        makeContact(pathIndex: 1, state: 4, x: 0.2, y: 0.5),
        makeContact(pathIndex: 2, state: 4, x: 0.4, y: 0.5),
        makeContact(pathIndex: 3, state: 4, x: 0.6, y: 0.5),
        makeContact(pathIndex: 4, state: 4, x: 0.8, y: 0.5),
    ], timestamp: t)

    detector.processFrame(contacts: [
        makeContact(pathIndex: 1, state: 6, x: 0.2, y: 0.5),
        makeContact(pathIndex: 2, state: 6, x: 0.4, y: 0.5),
        makeContact(pathIndex: 3, state: 6, x: 0.6, y: 0.5),
        makeContact(pathIndex: 4, state: 6, x: 0.8, y: 0.5),
    ], timestamp: t + 0.05)
    assertEqual(getTapCount(), 0, "4 пальца не вызывают тап")
}

func testSwipeCancelsTap() {
    print("\n📋 testSwipeCancelsTap")
    let (detector, getTapCount) = makeDetector()
    let t = 1.0

    detector.processFrame(contacts: [
        makeContact(pathIndex: 1, state: 4, x: 0.3, y: 0.5),
        makeContact(pathIndex: 2, state: 4, x: 0.5, y: 0.5),
        makeContact(pathIndex: 3, state: 4, x: 0.7, y: 0.5),
    ], timestamp: t)

    // Finger 1 moved significantly (swipe)
    detector.processFrame(contacts: [
        makeContact(pathIndex: 1, state: 5, x: 0.35, y: 0.5),
        makeContact(pathIndex: 2, state: 5, x: 0.5, y: 0.5),
        makeContact(pathIndex: 3, state: 5, x: 0.7, y: 0.5),
    ], timestamp: t + 0.02)

    detector.processFrame(contacts: [
        makeContact(pathIndex: 1, state: 6, x: 0.35, y: 0.5),
        makeContact(pathIndex: 2, state: 6, x: 0.5, y: 0.5),
        makeContact(pathIndex: 3, state: 6, x: 0.7, y: 0.5),
    ], timestamp: t + 0.05)
    assertEqual(getTapCount(), 0, "Свайп не вызывает тап")
}

func testSlowTapNotDetected() {
    print("\n📋 testSlowTapNotDetected")
    let (detector, getTapCount) = makeDetector()
    let t = 1.0

    detector.processFrame(contacts: [
        makeContact(pathIndex: 1, state: 4, x: 0.3, y: 0.5),
        makeContact(pathIndex: 2, state: 4, x: 0.5, y: 0.5),
        makeContact(pathIndex: 3, state: 4, x: 0.7, y: 0.5),
    ], timestamp: t)

    // Held too long
    detector.processFrame(contacts: [
        makeContact(pathIndex: 1, state: 5, x: 0.3, y: 0.5),
        makeContact(pathIndex: 2, state: 5, x: 0.5, y: 0.5),
        makeContact(pathIndex: 3, state: 5, x: 0.7, y: 0.5),
    ], timestamp: t + 0.35)

    detector.processFrame(contacts: [
        makeContact(pathIndex: 1, state: 6, x: 0.3, y: 0.5),
        makeContact(pathIndex: 2, state: 6, x: 0.5, y: 0.5),
        makeContact(pathIndex: 3, state: 6, x: 0.7, y: 0.5),
    ], timestamp: t + 0.40)
    assertEqual(getTapCount(), 0, "Долгое касание не вызывает тап")
}

func testDisabledDoesNotDetect() {
    print("\n📋 testDisabledDoesNotDetect")
    let (detector, getTapCount) = makeDetector()
    detector.isEnabled = false
    let t = 1.0

    detector.processFrame(contacts: [
        makeContact(pathIndex: 1, state: 4, x: 0.3, y: 0.5),
        makeContact(pathIndex: 2, state: 4, x: 0.5, y: 0.5),
        makeContact(pathIndex: 3, state: 4, x: 0.7, y: 0.5),
    ], timestamp: t)

    detector.processFrame(contacts: [
        makeContact(pathIndex: 1, state: 6, x: 0.3, y: 0.5),
        makeContact(pathIndex: 2, state: 6, x: 0.5, y: 0.5),
        makeContact(pathIndex: 3, state: 6, x: 0.7, y: 0.5),
    ], timestamp: t + 0.05)
    assertEqual(getTapCount(), 0, "Отключённый детектор не реагирует")
}

func testStaggeredFingerArrivalRejected() {
    print("\n📋 testStaggeredFingerArrivalRejected")
    let (detector, getTapCount) = makeDetector()
    let t = 1.0

    detector.processFrame(contacts: [
        makeContact(pathIndex: 1, state: 4),
    ], timestamp: t)

    detector.processFrame(contacts: [
        makeContact(pathIndex: 1, state: 5),
        makeContact(pathIndex: 2, state: 4),
    ], timestamp: t + 0.03)

    // Third finger at 100ms — exceeds 50ms spread
    detector.processFrame(contacts: [
        makeContact(pathIndex: 1, state: 5),
        makeContact(pathIndex: 2, state: 5),
        makeContact(pathIndex: 3, state: 4),
    ], timestamp: t + 0.10)

    detector.processFrame(contacts: [
        makeContact(pathIndex: 1, state: 6),
        makeContact(pathIndex: 2, state: 6),
        makeContact(pathIndex: 3, state: 6),
    ], timestamp: t + 0.15)
    assertEqual(getTapCount(), 0, "Разнесённые по времени пальцы не вызывают тап")
}

func testMultipleTapsInSequence() {
    print("\n📋 testMultipleTapsInSequence")
    let (detector, getTapCount) = makeDetector()
    let t = 1.0

    // First tap
    detector.processFrame(contacts: [
        makeContact(pathIndex: 1, state: 4, x: 0.3, y: 0.5),
        makeContact(pathIndex: 2, state: 4, x: 0.5, y: 0.5),
        makeContact(pathIndex: 3, state: 4, x: 0.7, y: 0.5),
    ], timestamp: t)
    detector.processFrame(contacts: [
        makeContact(pathIndex: 1, state: 6, x: 0.3, y: 0.5),
        makeContact(pathIndex: 2, state: 6, x: 0.5, y: 0.5),
        makeContact(pathIndex: 3, state: 6, x: 0.7, y: 0.5),
    ], timestamp: t + 0.05)
    assertEqual(getTapCount(), 1, "Первый тап обнаружен")

    // Gap
    detector.processFrame(contacts: [], timestamp: t + 0.5)

    // Second tap
    detector.processFrame(contacts: [
        makeContact(pathIndex: 4, state: 4, x: 0.3, y: 0.5),
        makeContact(pathIndex: 5, state: 4, x: 0.5, y: 0.5),
        makeContact(pathIndex: 6, state: 4, x: 0.7, y: 0.5),
    ], timestamp: t + 1.0)
    detector.processFrame(contacts: [
        makeContact(pathIndex: 4, state: 6, x: 0.3, y: 0.5),
        makeContact(pathIndex: 5, state: 6, x: 0.5, y: 0.5),
        makeContact(pathIndex: 6, state: 6, x: 0.7, y: 0.5),
    ], timestamp: t + 1.05)
    assertEqual(getTapCount(), 2, "Второй тап тоже обнаружен")
}

// MARK: - Run all tests

print("🧪 TapDetector Tests\n" + String(repeating: "=", count: 40))

testThreeFingerTapDetected()
testTwoFingerTapNotDetected()
testFourFingerTapNotDetected()
testSwipeCancelsTap()
testSlowTapNotDetected()
testDisabledDoesNotDetect()
testStaggeredFingerArrivalRejected()
testMultipleTapsInSequence()

print("\n" + String(repeating: "=", count: 40))
print("Результат: \(passedTests)/\(totalTests) тестов прошло")
if !failedTests.isEmpty {
    print("\n❌ Упавшие тесты:")
    for f in failedTests { print("  - \(f)") }
    exit(1)
} else {
    print("✅ Все тесты прошли!")
    exit(0)
}

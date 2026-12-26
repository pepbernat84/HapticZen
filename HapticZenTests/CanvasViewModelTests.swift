import CoreGraphics
import SwiftUI
import XCTest
@testable import HapticZen

final class CanvasViewModelTests: XCTestCase {
    @MainActor
    func testInitialState() {
        let viewModel = CanvasViewModel()
        XCTAssertFalse(viewModel.dragState.isDragging)
        XCTAssertEqual(viewModel.dragState.velocity, 0)
        XCTAssertTrue(viewModel.touchPoints.isEmpty)
        XCTAssertTrue(viewModel.activeRipplePoints.isEmpty)
        XCTAssertTrue(viewModel.activeParticles.isEmpty)
    }

    @MainActor
    func testOnDragEndedResetsState() {
        let viewModel = CanvasViewModel()
        viewModel.touchPoints.append(CGPoint(x: 100, y: 100))
        viewModel.dragState.update(to: CGPoint(x: 100, y: 100), timestamp: 100.0)

        viewModel.onDragEnded(texture: .bubbleWrap)

        XCTAssertFalse(viewModel.dragState.isDragging)
        XCTAssertEqual(viewModel.dragState.velocity, 0)
        XCTAssertTrue(viewModel.touchPoints.isEmpty)
    }

    @MainActor
    func testRippleAndParticleModels() {
        let now = Date().timeIntervalSinceReferenceDate
        let ripple = CanvasViewModel.RippleEffect(
            position: CGPoint(x: 50, y: 50),
            startTime: now,
            maxRadius: 80
        )
        XCTAssertEqual(ripple.position, CGPoint(x: 50, y: 50))
        XCTAssertEqual(ripple.maxRadius, 80)

        let particle = CanvasViewModel.ParticleEffect(
            position: CGPoint(x: 10, y: 20),
            velocity: CGVector(dx: 5, dy: -5),
            startTime: now,
            size: 6.0,
            color: .zenGlow
        )
        XCTAssertEqual(particle.position, CGPoint(x: 10, y: 20))
        XCTAssertEqual(particle.size, 6.0)
    }

    @MainActor
    func testRestingFingerDropsVelocityToZero() async throws {
        let viewModel = CanvasViewModel()
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "CanvasViewModelTests.\(UUID().uuidString)"))
        let preferences = UserPreferences(defaults: defaults)
        preferences.isAudioEnabled = false
        let size = CGSize(width: 400, height: 800)

        viewModel.handleDrag(to: CGPoint(x: 0, y: 0), canvasSize: size, texture: .kineticSand, preferences: preferences)
        try await Task.sleep(nanoseconds: 20_000_000)
        viewModel.handleDrag(to: CGPoint(x: 100, y: 0), canvasSize: size, texture: .kineticSand, preferences: preferences)
        XCTAssertGreaterThan(viewModel.dragState.velocity, 0)

        try await Task.sleep(nanoseconds: 400_000_000)
        XCTAssertEqual(viewModel.dragState.velocity, 0)
        XCTAssertTrue(viewModel.dragState.isDragging)
        viewModel.onDragEnded(texture: .kineticSand)
    }
}

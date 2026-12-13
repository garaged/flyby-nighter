#if canImport(SpriteKit)
import Foundation
import SpriteKit
import FlybyNighterCore
#if os(iOS) || os(tvOS)
import UIKit
#elseif os(macOS)
import AppKit
#endif

@available(iOS 15.0, macOS 12.0, tvOS 15.0, *)
public final class FlybyNighterScene: SKScene {
    private var routeSelection = RouteSelectionState()
    private var game = FlybyNighterGame(config: RouteCatalog.definition(for: .neonRift).config)
    private var input = GameInput()
    private var stepDriver = FixedStepDriver()
    #if os(iOS) || os(tvOS)
    private var touchInput = TouchCombatInput<ObjectIdentifier>()
    #endif
    private var lastUpdateTime: TimeInterval?
    private var titleMotion = TitleMotion()
    private var playerFlashRemaining: TimeInterval = 0
    private var hudPulseRemaining: TimeInterval = 0
    private var didSetNewBest = false

    private let playtestGuide = PlaytestGuide.current
    private(set) var flightSpace: FlightSpace = .compact
    private let highScoreStores = Dictionary(uniqueKeysWithValues: FlightSpace.allCases.map {
        ($0, UserDefaultsHighScoreStore(scoringVersion: $0.scoringVersion))
    })
    private var resizedRun = false
    private var pendingFlightSpace: FlightSpace?
    private let mixedScoreStore = UserDefaultsHighScoreStore(scoringVersion: FlightSpace.mixedScoringVersion)
    private var highScoreStore: UserDefaultsHighScoreStore {
        resizedRun ? mixedScoreStore : highScoreStores[flightSpace]!
    }
    private var scoreWidthLabel: String { resizedRun ? "Adaptive" : "\(Int(flightSpace.width))w" }
    private let audioPlayer = PlaceholderAudioPlayer()
    private let routeBackdropNode = RouteBackdropNode()
    private let playfieldLayer = SKNode()
    private let worldLayer = SKNode()
    private let flightCrop = SKCropNode()
    private let flightMask = SKShapeNode()
    private let feedbackLayer = ArcadeFeedbackLayer()
    private let caveFloor = SKShapeNode()
    private let caveCeiling = SKShapeNode()
    private let caveIslands = SKShapeNode()
    private let caveInlays = SKShapeNode()
    private let worldSolidLayer = SKNode()
    private let wardenCore = SKShapeNode(circleOfRadius: CGFloat(RelayWardenArena.coreRadius))
    private let wardenLane = SKShapeNode(rectOf: CGSize(width: CGFloat(RelayWardenArena.laneHalfWidth * 2), height: CGFloat(RelayWardenArena.laneHalfHeight * 2)))
    private var renderedWorldTerrain: WorldTerrain?
    private var worldTerrainMask: CGPath?
    private let terrainMaterialLayer = TerrainMaterialLayer()
    private let flightCueLayer = SKNode()
    private var flightCueNodes: [Int: SKShapeNode] = [:]
    private let flightDirectionNode = SKShapeNode()
    private let guardLabel = SKLabelNode(fontNamed: "Menlo-Bold")
    private let obstacleLayer = SKNode()
    private let giftLayer = SKNode()
    private let enemyLayer = SKNode()
    private let projectileLayer = SKNode()
    private let playerNode = ArcadeEntityArt.player(radius: CGFloat(GameConfig.m1.playerCollisionRadius))
    private lazy var enemyNodes = RetainedEntityNodes<SKNode>(parent: enemyLayer)
    private lazy var giftNodes = RetainedEntityNodes<SKNode>(parent: giftLayer)
    private lazy var obstacleNodes = RetainedEntityNodes<SKShapeNode>(parent: obstacleLayer)
    private lazy var projectileNodes = RetainedEntityNodes<SKNode>(parent: projectileLayer)
    private let hudBackplate = SKShapeNode()
    private let overlayBackplate = SKShapeNode()
    private let actionBackplate = SKShapeNode()
    private let soundControl = SKShapeNode()
    private let soundLabel = SKLabelNode(fontNamed: "HelveticaNeue-Bold")
    private let volumeControls = [SKShapeNode(), SKShapeNode()]
    private let volumeLabels = (0..<2).map { _ in SKLabelNode(fontNamed: "HelveticaNeue-Bold") }
    private let actionLabel = SKLabelNode(fontNamed: "HelveticaNeue-Bold")
    private let titleHero = TitleHeroNode()
    private let previewShip = ArcadeEntityArt.player(radius: 36)
    private let titleEyebrow = SKLabelNode(fontNamed: "HelveticaNeue-Medium")
    private let routeCard = SKShapeNode()
    private let streakLabel = SKLabelNode(fontNamed: "HelveticaNeue-Bold")
    private var layout: ArcadeLayout {
        ArcadeLayout(width: Double(size.width), height: Double(size.height), flightSpace: flightSpace)
    }
    private let hudLabel = SKLabelNode(fontNamed: "HelveticaNeue-Medium")
    private let powerLabel = SKLabelNode(fontNamed: "HelveticaNeue-Medium")
    private let progressLabel = SKLabelNode(fontNamed: "HelveticaNeue-Medium")
    private let segmentLabel = SKLabelNode(fontNamed: "HelveticaNeue-Bold")
    private let progressTrackNode = SKShapeNode(rect: CGRect(x: 0, y: 0, width: 220, height: 8), cornerRadius: 4)
    private let progressFillNode = SKShapeNode(rect: CGRect(x: 0, y: 0, width: 2, height: 8), cornerRadius: 4)
    private let titleLabel = SKLabelNode(fontNamed: "HelveticaNeue-Bold")
    private let routeLabel = SKLabelNode(fontNamed: "HelveticaNeue-Bold")
    private let resultLabel = SKLabelNode(fontNamed: "HelveticaNeue-Medium")
    private let instructionLabel = SKLabelNode(fontNamed: "HelveticaNeue-Medium")

    public var selectedRouteID: RouteID {
        routeSelection.selectedRouteID
    }

    public var selectedRouteDisplayName: String {
        routeSelection.selectedRoute.displayName
    }

    public var selectedRouteBestScore: Int {
        highScoreStore.bestScore(for: selectedRouteID)
    }

    public var isRouteSelectionAvailable: Bool {
        game.state.runState != .playing
    }

    public override init(size: CGSize) {
        super.init(size: size)
        scaleMode = .resizeFill
        backgroundColor = ArcadeColor.void.color
    }

    public required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        scaleMode = .resizeFill
        backgroundColor = ArcadeColor.void.color
    }

    public override func didMove(to view: SKView) {
        super.didMove(to: view)
        #if os(iOS)
        view.isMultipleTouchEnabled = true
        #endif
        configureSceneGraphIfNeeded()
        if game.state.runState == .title { flightSpace = layout.preferredFlightSpace }
        layoutScene()
        render()
    }

    public override func willMove(from view: SKView) {
        clearGameplayInput()
        audioPlayer.stopAll()
        super.willMove(from: view)
    }

    public override func didChangeSize(_ oldSize: CGSize) {
        super.didChangeSize(oldSize)
        let preferred = layout.preferredFlightSpace
        if game.state.runState == .title { flightSpace = preferred }
        if game.state.runState == .playing {
            pendingFlightSpace = preferred == flightSpace ? nil : preferred
            applyPendingFlightSpace()
        }
        clearGameplayInput()
        layoutScene()
        render()
    }

    public override func update(_ currentTime: TimeInterval) {
        let deltaTime = max(0, min(FixedStepDriver.maximumFrame, lastUpdateTime.map { currentTime - $0 } ?? 0))
        lastUpdateTime = currentTime
        if game.state.runState == .title {
            titleMotion.advance(deltaTime: deltaTime, reducedMotion: reducedMotion)
        }

        let previousPower = game.state.player.activePower?.kind
        let previousHP = game.state.player.hp
        let previousScore = game.state.score
        let defeatedBefore = Set(game.state.enemies.filter { $0.removalReason == .defeated }.map(\.id))
        #if os(iOS) || os(tvOS)
        input = touchInput.sample(player: game.state.player.position)
        #endif
        let events = stepDriver.advance(game: &game, frameDelta: deltaTime, input: input)
        handleGameEvents(events, initialPower: previousPower)
        audioPlayer.advanceAmbience(deltaTime: deltaTime)
        for enemy in game.state.enemies where enemy.removalReason == .defeated && !defeatedBefore.contains(enemy.id) {
            showPulse(at: Self.cgPoint(enemy.position), color: ArcadeColor.hostile.color, radius: CGFloat(enemy.collisionRadius), duration: 0.18)
        }

        if game.state.player.hp < previousHP {
            playerFlashRemaining = 0.22
        }
        if game.state.score > previousScore {
            hudPulseRemaining = 0.18
        }

        playerFlashRemaining = max(0, playerFlashRemaining - deltaTime)
        hudPulseRemaining = max(0, hudPulseRemaining - deltaTime)

        applyPendingFlightSpace()
        render()
    }

    private func applyPendingFlightSpace() {
        guard let preferred = pendingFlightSpace,
              game.resizeFlightSpace(to: preferred, route: selectedRouteID) else { return }
        flightSpace = preferred
        resizedRun = true
        pendingFlightSpace = nil
        clearGameplayInput()
        layoutScene()
    }

    public func setMovement(_ movement: Vector2) {
        input.movement = movement
    }

    public func setFiring(_ isFiring: Bool) {
        input.isFiring = isFiring
    }

    public func setAim(_ aim: FireDirection) {
        input.aim = aim
    }

    private func clearGameplayInput() {
        input = GameInput()
        stepDriver.reset()
        lastUpdateTime = nil
        #if os(iOS) || os(tvOS)
        touchInput.reset()
        #endif
    }

    public func setAudioEnabled(_ enabled: Bool) {
        audioPlayer.isEnabled = enabled
        render()
    }

    public var isAudioEnabled: Bool { audioPlayer.isEnabled }
    var audioMix: ArcadeAudioMix { audioPlayer.mix }

    public func toggleAudio() {
        setAudioEnabled(!audioPlayer.isEnabled)
    }

    /// Consumes the overlay sound control before route selection or play.
    public func handleSoundControl(at point: CGPoint) -> Bool {
        guard game.state.runState != .playing else { return false }
        let x = Double(point.x), y = Double(point.y)
        if layout.containsSoundControl(x: x, y: y) {
            toggleAudio()
            return true
        }
        if let channel = layout.volumeChannel(x: x, y: y) {
            audioPlayer.cycleVolume(channel)
            render()
            return true
        }
        return false
    }

    public func setLifecyclePaused(_ paused: Bool) {
        clearGameplayInput()
        audioPlayer.setLifecyclePaused(paused)
        isPaused = paused
        if !paused { render() }
    }

    @discardableResult
    public func selectNextRoute() -> Bool {
        guard isRouteSelectionAvailable else { return false }
        routeSelection.selectNext()
        resetForSelectedRoute()
        if playerNode.parent != nil { audioPlayer.play(.routeSelected) }
        return true
    }

    @discardableResult
    public func selectPreviousRoute() -> Bool {
        guard isRouteSelectionAvailable else { return false }
        routeSelection.selectPrevious()
        resetForSelectedRoute()
        if playerNode.parent != nil { audioPlayer.play(.routeSelected) }
        return true
    }

    @discardableResult
    public func handleRouteSelectionPointer(normalizedX: CGFloat) -> Bool {
        guard isRouteSelectionAvailable else { return false }

        if normalizedX < 0.34 {
            return selectPreviousRoute()
        }
        if normalizedX > 0.66 {
            return selectNextRoute()
        }
        return false
    }

    public func startOrRestartRun() {
        switch game.state.runState {
        case .title, .completed, .failed:
            clearGameplayInput()
            clearPresentation()
            didSetNewBest = false
            resizedRun = false
            pendingFlightSpace = nil
            flightSpace = layout.preferredFlightSpace
            game = FlybyNighterGame(config: M11Routes.configuration(for: selectedRouteID, flightSpace: flightSpace))
            layoutScene()
            let events = game.restartRun()
            handleGameEvents(events)
            playerFlashRemaining = 0
            hudPulseRemaining = 0
            lastUpdateTime = nil
        case .playing:
            break
        }
        render()
    }

    #if os(iOS) || os(tvOS)
    public override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        let ordered = touches.sorted {
            let a = $0.location(in: self)
            let b = $1.location(in: self)
            return a.x == b.x ? a.y < b.y : a.x < b.x
        }
        guard let first = ordered.first else { return }
        if game.state.runState != .playing {
            let location = first.location(in: self)
            if handleSoundControl(at: location) { return }
            let normalizedX = size.width > 0 ? location.x / size.width : 0.5
            if handleRouteSelectionPointer(normalizedX: normalizedX) { return }
            startOrRestartRun()
        }
        guard game.state.runState == .playing else { return }
        for touch in ordered {
            touchInput.begin(ObjectIdentifier(touch), at: touchPoint(touch))
        }
    }

    public override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard game.state.runState == .playing else { return }
        for touch in touches {
            touchInput.move(ObjectIdentifier(touch), to: touchPoint(touch))
        }
    }

    public override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches { touchInput.end(ObjectIdentifier(touch)) }
    }

    public override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        clearGameplayInput()
    }

    private func touchPoint(_ touch: UITouch) -> Vector2 {
        let point = touch.location(in: playfieldLayer)
        return Vector2(x: Double(point.x), y: Double(point.y))
    }
    #endif

    #if os(macOS)
    public override func mouseUp(with event: NSEvent) {
        let location = event.location(in: self)
        if handleSoundControl(at: location) { return }
        let normalizedX = size.width > 0 ? location.x / size.width : 0.5
        if !handleRouteSelectionPointer(normalizedX: normalizedX) {
            startOrRestartRun()
        }
    }
    #endif

    private func resetForSelectedRoute() {
        resizedRun = false
        pendingFlightSpace = nil
        flightSpace = layout.preferredFlightSpace
        game = FlybyNighterGame(config: M11Routes.configuration(for: selectedRouteID, flightSpace: flightSpace))
        layoutScene()
        didSetNewBest = false
        clearGameplayInput()
        playerFlashRemaining = 0
        hudPulseRemaining = 0
        clearPresentation()
        render()
    }

    private func clearPresentation() {
        // Preserve the current bed until render selects the next crossfade.
        audioPlayer.stopEffects()
        enemyNodes.clear()
        giftNodes.clear()
        obstacleNodes.clear()
        projectileNodes.clear()
        feedbackLayer.clear()
        guardLabel.removeAllActions()
        guardLabel.alpha = 0
        worldLayer.removeAction(forKey: "cameraImpulse")
        worldLayer.position = .zero
    }

    private func configureSceneGraphIfNeeded() {
        guard children.isEmpty else { return }

        addChild(routeBackdropNode)
        addChild(playfieldLayer)
        playfieldLayer.addChild(flightCrop)
        flightMask.fillColor = .white
        flightMask.strokeColor = .clear
        flightCrop.maskNode = flightMask
        flightCrop.addChild(worldLayer)
        for node in [caveFloor, caveCeiling, caveIslands] {
            node.fillColor = ArcadeColor.structure.color
            node.strokeColor = ArcadeColor.friendly.color
            node.lineWidth = 2
            // Opaque solid surfaces cover the portions of enemies and gates
            // embedded in terrain; the player remains above the walls.
            node.zPosition = 4.5
            worldLayer.addChild(node)
        }
        worldSolidLayer.zPosition = 4.5
        worldLayer.addChild(worldSolidLayer)
        wardenCore.position = Self.cgPoint(RelayWardenArena.core)
        wardenCore.zPosition = 3
        wardenLane.zPosition = 2
        worldLayer.addChild(wardenLane)
        worldLayer.addChild(wardenCore)
        flightCueLayer.zPosition = 5
        worldLayer.addChild(flightCueLayer)
        let arrow = CGMutablePath()
        arrow.move(to: CGPoint(x: -11, y: -10))
        arrow.addLine(to: CGPoint(x: 3, y: 0))
        arrow.addLine(to: CGPoint(x: -11, y: 10))
        arrow.move(to: CGPoint(x: 0, y: -10))
        arrow.addLine(to: CGPoint(x: 14, y: 0))
        arrow.addLine(to: CGPoint(x: 0, y: 10))
        flightDirectionNode.path = arrow
        flightDirectionNode.strokeColor = ArcadeColor.friendly.color
        flightDirectionNode.lineWidth = 2.5
        flightDirectionNode.zPosition = 5
        worldLayer.addChild(flightDirectionNode)
        guardLabel.text = "DEFLECTED"
        guardLabel.fontSize = 11
        guardLabel.fontColor = ArcadeColor.warning.color
        guardLabel.alpha = 0
        guardLabel.zPosition = 18
        worldLayer.addChild(guardLabel)
        terrainMaterialLayer.zPosition = 4.55
        terrainMaterialLayer.alpha = 0.88
        worldLayer.addChild(terrainMaterialLayer)
        caveInlays.strokeColor = ArcadeColor.hullShadow.color
        caveInlays.lineWidth = 4
        caveInlays.zPosition = 4.6
        worldLayer.addChild(caveInlays)
        worldLayer.addChild(obstacleLayer)
        worldLayer.addChild(giftLayer)
        worldLayer.addChild(enemyLayer)
        worldLayer.addChild(projectileLayer)
        obstacleLayer.zPosition = 1
        giftLayer.zPosition = 2
        enemyLayer.zPosition = 3
        projectileLayer.zPosition = 4
        playerNode.zPosition = 5
        worldLayer.addChild(playerNode)

        addChild(feedbackLayer)
        soundControl.fillColor = ArcadeColor.panel.color
        soundControl.strokeColor = ArcadeColor.secondary.color
        soundControl.zPosition = 30
        addChild(soundControl)
        soundLabel.fontColor = ArcadeColor.text.color
        soundLabel.fontSize = 12
        soundLabel.horizontalAlignmentMode = .center
        soundLabel.verticalAlignmentMode = .center
        soundLabel.zPosition = 31
        addChild(soundLabel)
        for (control, label) in zip(volumeControls, volumeLabels) {
            control.fillColor = ArcadeColor.panel.color
            control.strokeColor = ArcadeColor.secondary.color
            control.zPosition = 30
            addChild(control)
            label.fontColor = ArcadeColor.text.color
            label.fontSize = 12
            label.horizontalAlignmentMode = .center
            label.verticalAlignmentMode = .center
            label.zPosition = 31
            addChild(label)
        }
        hudBackplate.fillColor = ArcadeColor.panel.color
        hudBackplate.strokeColor = .clear
        hudBackplate.zPosition = 10
        addChild(hudBackplate)
        overlayBackplate.fillColor = ArcadeColor.panel.color
        overlayBackplate.strokeColor = ArcadeColor.hullShadow.color
        overlayBackplate.zPosition = 20
        addChild(overlayBackplate)

        configureHUDLabel(hudLabel, fontSize: 14)
        configureHUDLabel(powerLabel, fontSize: 13)
        configureHUDLabel(progressLabel, fontSize: 12)
        configureHUDLabel(segmentLabel, fontSize: 13)
        configureHUDLabel(streakLabel, fontSize: 12)
        streakLabel.fontColor = ArcadeColor.warning.color
        segmentLabel.fontColor = ArcadeColor.player.color

        progressTrackNode.fillColor = ArcadeColor.structure.color
        progressTrackNode.strokeColor = ArcadeColor.secondary.color
        progressTrackNode.lineWidth = 1
        addChild(progressTrackNode)

        progressFillNode.fillColor = ArcadeColor.player.color
        progressFillNode.strokeColor = .clear
        addChild(progressFillNode)

        titleLabel.fontSize = 28
        titleLabel.horizontalAlignmentMode = .center
        titleLabel.verticalAlignmentMode = .center
        titleLabel.fontColor = ArcadeColor.player.color
        addChild(titleLabel)

        routeLabel.fontSize = 17
        routeLabel.horizontalAlignmentMode = .center
        routeLabel.verticalAlignmentMode = .center
        routeLabel.fontColor = ArcadeColor.warning.color
        addChild(routeLabel)

        resultLabel.fontSize = 11
        resultLabel.horizontalAlignmentMode = .center
        resultLabel.verticalAlignmentMode = .top
        resultLabel.fontColor = ArcadeColor.text.color
        resultLabel.numberOfLines = 7
        addChild(resultLabel)

        instructionLabel.fontSize = 10
        instructionLabel.horizontalAlignmentMode = .center
        instructionLabel.verticalAlignmentMode = .top
        instructionLabel.fontColor = ArcadeColor.secondary.color
        instructionLabel.numberOfLines = 4
        addChild(instructionLabel)
        for label in [titleLabel, routeLabel, resultLabel, instructionLabel] { label.zPosition = 21 }
        actionBackplate.fillColor = ArcadeColor.player.color
        actionBackplate.strokeColor = .clear
        actionBackplate.zPosition = 22
        addChild(actionBackplate)
        actionLabel.fontColor = ArcadeColor.void.color
        actionLabel.fontSize = 15
        actionLabel.verticalAlignmentMode = .center
        actionLabel.zPosition = 23
        addChild(actionLabel)
        titleHero.zPosition = 21.5
        addChild(titleHero)
        previewShip.zPosition = 22
        previewShip.zRotation = 0.23
        addChild(previewShip)
        titleEyebrow.fontSize = 10
        titleEyebrow.fontColor = ArcadeColor.secondary.color
        titleEyebrow.zPosition = 22
        titleEyebrow.text = "NIGHT FLIGHT   /   ARCADE"
        addChild(titleEyebrow)
        routeCard.fillColor = ArcadeColor.void.color
        routeCard.strokeColor = ArcadeColor.hullShadow.color
        routeCard.lineWidth = 1
        routeCard.zPosition = 20.5
        addChild(routeCard)
        progressTrackNode.zPosition = 11
        progressFillNode.zPosition = 12
        routeBackdropNode.zPosition = -100
        feedbackLayer.zPosition = 5
    }

    private func configureHUDLabel(_ label: SKLabelNode, fontSize: CGFloat) {
        label.fontSize = fontSize
        label.horizontalAlignmentMode = .left
        label.verticalAlignmentMode = .top
        label.fontColor = ArcadeColor.text.color
        label.zPosition = 12
        addChild(label)
    }

    private func layoutScene() {
        guard !children.isEmpty else { return }

        let l = layout
        soundControl.path = CGPath(roundedRect: CGRect(x: CGFloat(l.soundControlX), y: CGFloat(l.soundControlY),
            width: CGFloat(l.soundControlWidth), height: CGFloat(l.soundControlHeight)), cornerWidth: 6, cornerHeight: 6, transform: nil)
        soundLabel.position = CGPoint(x: CGFloat(l.soundControlX + l.soundControlWidth / 2),
                                      y: CGFloat(l.soundControlY + l.soundControlHeight / 2))
        for (index, channel) in ArcadeAudioChannel.allCases.enumerated() {
            let x = l.volumeControlX(channel)
            volumeControls[index].path = CGPath(roundedRect: CGRect(x: CGFloat(x), y: CGFloat(l.soundControlY),
                width: CGFloat(l.soundControlWidth), height: CGFloat(l.soundControlHeight)), cornerWidth: 6, cornerHeight: 6, transform: nil)
            volumeLabels[index].position = CGPoint(x: CGFloat(x + l.soundControlWidth / 2),
                y: CGFloat(l.soundControlY + l.soundControlHeight / 2))
        }
        flightMask.path = CGPath(rect: CGRect(x: 0, y: 0, width: CGFloat(flightSpace.width),
                                              height: CGFloat(flightSpace.height)), transform: nil)
        playfieldLayer.setScale(CGFloat(l.fieldScale))
        playfieldLayer.position = CGPoint(x: CGFloat(l.fieldX), y: CGFloat(l.fieldY))
        let margin = CGFloat(l.margin)
        let top = size.height - 8
        hudBackplate.path = CGPath(rect: CGRect(x: 0, y: size.height - CGFloat(l.hudHeight),
                                                width: size.width, height: CGFloat(l.hudHeight)), transform: nil)
        let row = CGFloat(l.hudRow)
        hudLabel.position = CGPoint(x: margin, y: top)
        powerLabel.position = CGPoint(x: margin, y: top - row)
        segmentLabel.horizontalAlignmentMode = .right
        segmentLabel.position = CGPoint(x: size.width - margin, y: top)
        progressLabel.horizontalAlignmentMode = .right
        progressLabel.position = CGPoint(x: size.width - margin, y: top - row)
        streakLabel.position = CGPoint(x: margin, y: top - row * 2)
        for label in [hudLabel, powerLabel, progressLabel, segmentLabel, streakLabel] {
            label.fontSize = l.compact ? 11 : 14
        }
        progressTrackNode.position = CGPoint(x: margin, y: size.height - CGFloat(l.hudHeight) + 5)
        progressTrackNode.path = CGPath(roundedRect: CGRect(x: 0, y: 0, width: CGFloat(l.progressWidth), height: 4),
                                        cornerWidth: 2, cornerHeight: 2, transform: nil)
        progressFillNode.position = progressTrackNode.position
        let centerX = size.width / 2
        let centerY = size.height / 2
        let panelHeight = CGFloat(l.overlayHeight)
        let panelWidth = CGFloat(l.overlayWidth)
        overlayBackplate.position = CGPoint(x: centerX, y: centerY)
        overlayBackplate.path = CGPath(roundedRect: CGRect(x: -panelWidth / 2, y: -panelHeight / 2,
            width: panelWidth, height: panelHeight), cornerWidth: 14, cornerHeight: 14, transform: nil)
        titleLabel.fontSize = CGFloat(l.titleFont)
        titleLabel.position = CGPoint(x: centerX, y: centerY + CGFloat(l.titleY))
        previewShip.position = CGPoint(x: centerX, y: centerY + CGFloat(l.previewY))
        previewShip.setScale(l.compact ? 0.62 : 0.78)
        titleEyebrow.position = CGPoint(x: centerX, y: centerY + CGFloat(l.titleEyebrowY))
        routeCard.position = CGPoint(x: centerX, y: centerY)
        routeCard.path = CGPath(roundedRect: CGRect(x: -panelWidth * 0.44, y: CGFloat(l.titleCardBottom),
            width: panelWidth * 0.88, height: CGFloat(l.titleCardTop - l.titleCardBottom)), cornerWidth: 10, cornerHeight: 10, transform: nil)
        routeLabel.fontSize = l.compact ? 14 : 18
        routeLabel.position = CGPoint(x: centerX, y: centerY + CGFloat(l.routeY))
        resultLabel.position = CGPoint(x: centerX, y: centerY + CGFloat(l.detailsTop))
        resultLabel.fontSize = CGFloat(l.bodyFont)
        resultLabel.preferredMaxLayoutWidth = max(1, panelWidth - 28)
        actionBackplate.position = CGPoint(x: centerX, y: centerY + CGFloat(l.actionY))
        actionBackplate.path = CGPath(roundedRect: CGRect(x: -min(108, panelWidth * 0.25), y: -CGFloat(l.actionHeight) / 2, width: min(216, panelWidth * 0.50), height: CGFloat(l.actionHeight)), cornerWidth: 9, cornerHeight: 9, transform: nil)
        actionLabel.position = actionBackplate.position
        instructionLabel.position = CGPoint(x: centerX, y: centerY + CGFloat(l.instructionTop))
        instructionLabel.fontSize = l.compact ? 11 : 13
        instructionLabel.preferredMaxLayoutWidth = max(1, panelWidth - 28)
    }

    private func handleGameEvents(_ events: [GameEvent], initialPower: PowerKind? = nil) {
        var weapon = WeaponFeedbackState(power: initialPower)
        for event in events {

            switch event {
            case .routeCompleted(let score), .runFailed(let score):
                didSetNewBest = highScoreStore.record(score: score, for: selectedRouteID)
            default:
                break
            }

            guard let feedback = weapon.feedback(for: event), playerNode.parent != nil else { continue }

            if let audioCue = feedback.audioCue {
                audioPlayer.play(audioCue)
            }
            if let visualCue = feedback.visualCue {
                applyVisualFeedback(visualCue)
            }
        }
    }

    private func applyVisualFeedback(_ cue: VisualFeedbackCue) {
        switch cue {
        case .playerShot:
            showPulse(
                at: CGPoint(x: CGFloat(game.state.player.position.x + input.aim.vector.x * 24),
                            y: CGFloat(game.state.player.position.y + input.aim.vector.y * 24)),
                color: ArcadeColor.friendly.color,
                radius: 5,
                duration: 0.08
            )
        case .poweredShot(let kind):
            showPulse(
                at: CGPoint(x: CGFloat(game.state.player.position.x + input.aim.vector.x * 24),
                            y: CGFloat(game.state.player.position.y + input.aim.vector.y * 24)),
                color: kind == .rapid ? ArcadeColor.friendly.color : ArcadeColor.reward.color,
                radius: kind == .rapid ? 7 : 11,
                duration: kind == .rapid ? 0.08 : 0.12
            )
        case .runStarted:
            // Feedback is asynchronous presentation only; the first input
            // and simulation tick are never gated on a launch animation.
            flashOverlay(color: ArcadeColor.friendly.color, alpha: 0.08, duration: 0.24)
        case .enemyGuarded:
            guardLabel.position = CGPoint(x: CGFloat(game.state.player.position.x), y: CGFloat(game.state.player.position.y + 31))
            guardLabel.removeAllActions()
            guardLabel.alpha = 1
            guardLabel.run(.sequence([.wait(forDuration: 0.18), .fadeOut(withDuration: 0.22)]))
        case .enemyRemoved:
            // Defeat pulses are placed at the authoritative removed enemy position in update().
            break
        case .playerDamaged:
            showPulse(at: Self.cgPoint(game.state.player.position), color: ArcadeColor.danger.color, radius: 20, duration: 0.20)
            runCameraImpulse(magnitude: 3)
        case .giftCollected(let kind):
            let position = Self.cgPoint(game.state.player.position)
            switch kind {
            case .rapid:
                showPulse(at: position, color: ArcadeColor.friendly.color, radius: 12, duration: 0.12)
                showPulse(at: position, color: ArcadeColor.friendly.color, radius: 18, duration: 0.20)
            case .spread:
                showPulse(at: position, color: ArcadeColor.reward.color, radius: 25, duration: 0.24)
            case .shield:
                showPulse(at: position, color: ArcadeColor.shield.color, radius: 22, duration: 0.22)
            }
        case .shieldUsed:
            flashOverlay(color: .cyan, alpha: 0.15, duration: 0.18)
            showPulse(at: Self.cgPoint(game.state.player.position), color: ArcadeColor.shield.color, radius: 22, duration: 0.22)
        case .powerExpired(let kind):
            let color = kind == .rapid ? ArcadeColor.friendly.color : ArcadeColor.reward.color
            showPulse(at: Self.cgPoint(game.state.player.position), color: color, radius: 18, duration: 0.16)
        case .runCompleted:
            flashOverlay(color: .green, alpha: 0.18, duration: 0.36)
            runCameraImpulse(magnitude: 3)
        case .runFailed:
            flashOverlay(color: .red, alpha: 0.22, duration: 0.36)
            runCameraImpulse(magnitude: 5)
        }
    }

    private func flashOverlay(color: SKColor, alpha: CGFloat, duration: TimeInterval) {
        let node = SKShapeNode(rectOf: size)
        node.name = "flash"
        node.position = CGPoint(x: size.width / 2, y: size.height / 2)
        node.fillColor = color
        node.strokeColor = .clear
        node.alpha = reducedMotion ? min(alpha, 0.035) : min(alpha, 0.08)
        feedbackLayer.present(node, replacingNamed: true)
        node.run(.sequence([.fadeOut(withDuration: duration), .removeFromParent()]))
    }

    private func showPulse(
        at position: CGPoint,
        color: SKColor,
        radius: CGFloat,
        duration: TimeInterval
    ) {
        let node = SKShapeNode(circleOfRadius: radius)
        node.position = convert(position, from: worldLayer)
        node.setScale(playfieldLayer.xScale)
        node.fillColor = .clear
        node.strokeColor = color
        node.lineWidth = 2
        feedbackLayer.present(node)
        node.run(
            .sequence([
                .group([
                    .scale(by: reducedMotion ? 1.0 : 1.8, duration: duration),
                    .fadeOut(withDuration: duration)
                ]),
                .removeFromParent()
            ])
        )
    }

    private var reducedMotion: Bool {
        #if os(iOS) || os(tvOS)
        return UIAccessibility.isReduceMotionEnabled
        #elseif os(macOS)
        return NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
        #else
        return false
        #endif
    }

    private func runCameraImpulse(magnitude: CGFloat) {
        guard !reducedMotion else { return }
        worldLayer.removeAction(forKey: "cameraImpulse")
        worldLayer.position = .zero
        let half = magnitude * 0.5
        worldLayer.run(
            .sequence([
                .moveBy(x: magnitude, y: half, duration: 0.025),
                .moveBy(x: -magnitude * 1.7, y: -magnitude, duration: 0.035),
                .moveBy(x: magnitude * 0.7, y: half, duration: 0.035),
                .run { [weak self] in self?.worldLayer.position = .zero }
            ]),
            withKey: "cameraImpulse"
        )
    }

    private func render() {
        guard playerNode.parent != nil else { return }
        if !isPaused {
            audioPlayer.setAmbientBed(AmbientBed.select(runState: game.state.runState, route: selectedRouteID))
        }

        let worldX = game.state.routeProgress + game.state.player.position.x
        let opening = game.config.caveProfile?.opening(at: worldX)
        let verticalTravel = game.state.runState == .title ? 0 : (opening.map { ($0.floor + $0.ceiling) / 2 - 300 } ?? 0)
        let travel = game.state.runState == .title ? nil : game.config.routePath?.frame(at: game.state.routeProgress)?.origin
        routeBackdropNode.render(
            routeID: selectedRouteID,
            routeProgress: game.state.runState == .title ? titleMotion.backgroundProgress : game.state.routeProgress,
            routeLength: game.config.routeLength,
            sceneSize: size,
            visible: true,
            reducedMotion: reducedMotion,
            verticalTravel: travel?.y ?? verticalTravel,
            horizontalTravel: travel?.x
        )
        renderCave()
        renderWorldTerrain()
        renderRelayWarden()
        renderExpansionCues()
        renderHUD()
        renderPlayer()
        worldLayer.isHidden = game.state.runState == .title

        renderObstacles()
        renderGifts()
        renderEnemies()
        renderProjectiles()
        renderOverlay()
    }

    /// Uses the same world-space cross sections as the collision code.
    private func renderCave() {
        guard let cave = game.config.caveProfile else {
            caveFloor.path = nil
            caveCeiling.path = nil
            caveIslands.path = nil
            caveInlays.path = nil
            terrainMaterialLayer.clearMask()
            return
        }
        let progress = game.state.routeProgress
        let visible = cave.sections(from: progress, through: progress + flightSpace.width)
        guard let first = visible.first, let last = visible.last else {
            caveFloor.path = nil
            caveCeiling.path = nil
            caveIslands.path = nil
            caveInlays.path = nil
            terrainMaterialLayer.clearMask()
            return
        }
        let floor = CGMutablePath()
        floor.move(to: CGPoint(x: CGFloat(first.x - progress), y: 0))
        for section in visible { floor.addLine(to: CGPoint(x: CGFloat(section.x - progress), y: CGFloat(section.floor))) }
        floor.addLine(to: CGPoint(x: CGFloat(last.x - progress), y: 0))
        floor.closeSubpath()
        let ceiling = CGMutablePath()
        ceiling.move(to: CGPoint(x: CGFloat(first.x - progress), y: CGFloat(flightSpace.height)))
        for section in visible { ceiling.addLine(to: CGPoint(x: CGFloat(section.x - progress), y: CGFloat(section.ceiling))) }
        ceiling.addLine(to: CGPoint(x: CGFloat(last.x - progress), y: CGFloat(flightSpace.height)))
        ceiling.closeSubpath()
        caveFloor.path = floor
        caveCeiling.path = ceiling
        let islands = CGMutablePath()
        for island in cave.islands where island.maxX >= progress && island.minX <= progress + flightSpace.width {
            islands.addRect(CGRect(x: CGFloat(island.minX - progress), y: CGFloat(island.minY),
                                   width: CGFloat(island.maxX - island.minX), height: CGFloat(island.maxY - island.minY)))
        }
        caveIslands.path = islands
        let solidMask = CGMutablePath()
        solidMask.addPath(floor)
        solidMask.addPath(ceiling)
        solidMask.addPath(islands)
        terrainMaterialLayer.render(material: TerrainMaterial(route: selectedRouteID),
                                    width: flightSpace.width, height: flightSpace.height,
                                    progress: progress, path: solidMask)
        // Inlays are inset into the solid material, never additional collision edges.
        let inlays = CGMutablePath()
        for depth in [14.0, 34.0] {
            for (a, b) in zip(visible, visible.dropFirst()) {
                if min(a.floor, b.floor) > depth + 3 {
                    inlays.move(to: CGPoint(x: CGFloat(a.x - progress), y: CGFloat(a.floor - depth)))
                    inlays.addLine(to: CGPoint(x: CGFloat(b.x - progress), y: CGFloat(b.floor - depth)))
                }
                if max(a.ceiling, b.ceiling) < flightSpace.height - depth - 3 {
                    inlays.move(to: CGPoint(x: CGFloat(a.x - progress), y: CGFloat(a.ceiling + depth)))
                    inlays.addLine(to: CGPoint(x: CGFloat(b.x - progress), y: CGFloat(b.ceiling + depth)))
                }
            }
        }
        let glass = selectedRouteID == .glassTide
        for node in [caveFloor, caveCeiling, caveIslands] {
            node.fillColor = glass ? ArcadeColor.hullShadow.color : ArcadeColor.structure.color
        }
        caveInlays.strokeColor = (glass ? ArcadeColor.glass : ArcadeColor.hullShadow).color
        caveInlays.path = inlays
    }

    private func renderWorldTerrain() {
        let terrain = game.config.worldTerrain
        if renderedWorldTerrain != terrain {
            renderedWorldTerrain = terrain
            worldSolidLayer.removeAllChildren()
            let mask = CGMutablePath()
            for solid in terrain?.solids ?? [] {
                guard let first = solid.vertices.first else { continue }
                let path = CGMutablePath()
                path.move(to: Self.cgPoint(first))
                for vertex in solid.vertices.dropFirst() { path.addLine(to: Self.cgPoint(vertex)) }
                path.closeSubpath()
                mask.addPath(path)
                let surface = SKShapeNode(path: path)
                surface.fillColor = ArcadeColor.structure.color
                surface.strokeColor = ArcadeColor.reward.color
                surface.lineWidth = 2
                worldSolidLayer.addChild(surface)
            }
            worldTerrainMask = mask
        }
        guard terrain != nil,
              let frame = game.config.routePath?.frame(at: game.state.routeProgress) else {
            worldSolidLayer.isHidden = true
            return
        }
        worldSolidLayer.isHidden = false
        worldSolidLayer.position = CGPoint(x: CGFloat(-frame.origin.x), y: CGFloat(-frame.origin.y))
        var translation = CGAffineTransform(translationX: worldSolidLayer.position.x, y: worldSolidLayer.position.y)
        if let mask = worldTerrainMask?.copy(using: &translation) {
            terrainMaterialLayer.render(material: TerrainMaterial(route: selectedRouteID), width: flightSpace.width, height: flightSpace.height,
                                        progress: frame.origin.x, verticalProgress: frame.origin.y, path: mask)
        }
    }

    private func renderRelayWarden() {
        guard let warden = game.relayWarden, warden.phase != .defeated else {
            wardenCore.isHidden = true
            wardenLane.isHidden = true
            return
        }
        wardenCore.isHidden = false
        let arena = game.config.relayArenaStyle
        let lane = arena.lane(warden.lane)
        wardenCore.position = Self.cgPoint(arena.core)
        let width = CGFloat(lane.box.halfWidth), height = CGFloat(lane.box.halfHeight)
        wardenLane.path = CGPath(rect: CGRect(x: -width, y: -height, width: width * 2, height: height * 2), transform: nil)
        wardenCore.fillColor = ArcadeColor.structure.color
        wardenCore.strokeColor = (warden.phase == .vulnerable ? ArcadeColor.reward : ArcadeColor.hostile).color
        wardenCore.lineWidth = warden.phase == .vulnerable ? 5 : 2
        wardenLane.isHidden = warden.phase != .warning && warden.phase != .pulse
        wardenLane.position = Self.cgPoint(lane.center)
        wardenLane.strokeColor = ArcadeColor.hostile.color
        wardenLane.fillColor = warden.phase == .pulse ? ArcadeColor.hostile.color : .clear
        wardenLane.alpha = warden.phase == .pulse ? 0.75 : 0.5
    }

    private func renderExpansionCues() {
        let cues = game.state.runState == .playing ? game.flightThreatCues : []
        let liveIDs = Set(cues.map(\.id))
        for id in Array(flightCueNodes.keys) where !liveIDs.contains(id) {
            flightCueNodes.removeValue(forKey: id)?.removeFromParent()
        }
        for cue in cues {
            let node = flightCueNodes[cue.id] ?? SKShapeNode()
            if node.parent == nil {
                flightCueNodes[cue.id] = node
                flightCueLayer.addChild(node)
            }
            let path = CGMutablePath()
            let start = Self.cgPoint(cue.from), end = Self.cgPoint(cue.to)
            path.move(to: start)
            path.addLine(to: end)
            if cue.kind == .sluiceBloom {
                let side = CGPoint(x: (end.y - start.y) * 0.39, y: (start.x - end.x) * 0.39)
                for sign in [-1.0, 1.0] as [CGFloat] {
                    path.move(to: start)
                    path.addLine(to: CGPoint(x: end.x + sign * side.x, y: end.y + sign * side.y))
                }
            }
            let solid = cue.energized && cue.kind != .railWisp
            node.path = solid ? path : path.copy(dashingWithPhase: 0, lengths: [6, 5])
            node.strokeColor = (solid ? ArcadeColor.hostile : ArcadeColor.warning).color
            node.lineWidth = solid ? (cue.kind == .spindleLink ? 8 : 4) : 2
        }

        flightDirectionNode.isHidden = true
        if RouteID.flightExpansion.contains(selectedRouteID), game.state.runState == .playing,
           let path = game.config.routePath,
           let current = path.frame(at: game.state.routeProgress),
           let ahead = path.frame(at: min(path.length, game.state.routeProgress + 106)),
           game.relayWarden == nil || game.relayWarden?.phase == .defeated {
            let start = game.config.initialPlayerPosition
            flightDirectionNode.position = CGPoint(x: CGFloat(start.x + ahead.origin.x - current.origin.x),
                                                  y: CGFloat(start.y + ahead.origin.y - current.origin.y))
            flightDirectionNode.zRotation = CGFloat(atan2(ahead.tangent.y, ahead.tangent.x))
            flightDirectionNode.isHidden = false
        }
    }

    private func renderHUD() {
        hudLabel.text = "HP \(game.state.player.hp)/\(game.config.maxHP)  •  \(game.state.score) PTS"
        hudLabel.fontColor = hudPulseRemaining > 0 ? ArcadeColor.reward.color : ArcadeColor.text.color
        powerLabel.text = powerDisplayText
        streakLabel.text = game.state.streakCount > 1 ? "STREAK \(game.state.streakCount)" : ""

        let progress = routeProgressFraction
        let progressWidth = max(1, CGFloat(layout.progressWidth) * CGFloat(progress))
        progressFillNode.path = CGPath(
            roundedRect: CGRect(x: 0, y: 0, width: progressWidth, height: 4),
            cornerWidth: 2,
            cornerHeight: 2,
            transform: nil
        )
        progressFillNode.isHidden = game.state.runState != .playing
        progressTrackNode.isHidden = game.state.runState != .playing
        progressLabel.text = "\(Int(progress * 100))% / EXIT"
        progressLabel.isHidden = game.state.runState != .playing
        segmentLabel.text = routeSelection.segmentName(at: progress)
        segmentLabel.isHidden = game.state.runState != .playing
        let l = layout
        let font: CGFloat = l.compact ? 11 : 14
        for label in [hudLabel, powerLabel, streakLabel] {
            fit(label, font: font, width: CGFloat(l.hudLeftWidth), height: CGFloat(l.hudRow))
        }
        for label in [segmentLabel, progressLabel] {
            fit(label, font: font, width: CGFloat(l.hudRightWidth), height: CGFloat(l.hudRow))
        }
    }

    // The text remains authoritative; scale only the visual representation.
    private func fit(_ label: SKLabelNode, font: CGFloat, width: CGFloat, height: CGFloat) {
        label.fontSize = font
        label.setScale(1)
        let frame = label.frame
        let factor = min(1, min(width / max(1, frame.width), height / max(1, frame.height)))
        label.setScale(max(0.01, factor))
    }

    private func renderPlayer() {
        playerNode.position = Self.cgPoint(game.state.player.position)
        if let body = playerNode.childNode(withName: "body") as? SKShapeNode {
            body.fillColor = playerFlashRemaining > 0 ? ArcadeColor.text.color : ArcadeColor.hullShadow.color
        }
        playerNode.childNode(withName: "rapidIndicator")?.isHidden = game.state.player.activePower?.kind != .rapid
        playerNode.childNode(withName: "spreadIndicator")?.isHidden = game.state.player.activePower?.kind != .spread
        playerNode.childNode(withName: "shield")?.isHidden = game.state.player.shieldCharges == 0
        playerNode.childNode(withName: "recovery")?.isHidden = game.state.player.invulnerabilityRemaining <= 0
        playerNode.childNode(withName: "engine")?.alpha = input.movement == Vector2() ? 0.4 : 0.8
        let axis = input.aim.vector
        playerNode.zRotation = CGFloat(atan2(axis.y, axis.x))
    }

    private var powerDisplayText: String {
        var parts: [String] = []
        if game.state.player.shieldCharges > 0 {
            parts.append("Shield ×\(game.state.player.shieldCharges)")
        }
        if let activePower = game.state.player.activePower {
            let seconds = max(0, activePower.remainingTime)
            switch activePower.kind {
            case .rapid:
                parts.append(String(format: "Rapid %.1fs", seconds))
            case .spread:
                parts.append(String(format: "Spread %.1fs", seconds))
            }
        }
        if parts.isEmpty {
            return "Power: None"
        }
        return "Power: " + parts.joined(separator: " + ")
    }

    private var routeProgressFraction: Double {
        guard game.config.routeLength > 0 else { return 0 }
        return min(max(game.state.routeProgress / game.config.routeLength, 0), 1)
    }

    private var scoreBreakdown: ScoreBreakdown { game.state.scoreBreakdown }

    private var scoreBreakdownText: String {
        let breakdown = scoreBreakdown
        return "Enemies \(breakdown.enemyPoints)  •  Streak \(breakdown.streakBonus)\nGifts \(breakdown.giftPoints)  •  Clear \(breakdown.completionBonus)  •  HP \(breakdown.remainingHPBonus)"
    }

    private var bestMarker: String {
        didSetNewBest ? "  •  NEW BEST" : ""
    }

    private var glassShearObstacleIDs: Set<Int> {
        Set(routeSelection.selectedRoute.hazardFamilies.flatMap(\.obstacleIDs))
    }

    private var titleGuideText: String {
        let legacy = highScoreStore.legacyBestScore(for: selectedRouteID)
        // Compact play screen; full developer help remains available in the guide.
        let description: String
        switch selectedRouteID {
        case .neonRift: description = "Into the industrial spine"
        case .glassTide: description = "Through fractured glass structures"
        case .emberRelay: description = "Up through the geothermal relay"
        case .signalQuarry: description = "Cut stone • Cross-shaft sweeps"
        case .floodlockBasin: description = "Pump shafts • Switch sides before the fan"
        case .copperSwitchback: description = "Reverse the gallery • Flank the guard"
        case .prismFoundry: description = "Split channels • Break the link"
        case .nightglassCrown: description = "A two-axis finale • Find the opening"
        }
        return "\(description)\nBest (\(scoreWidthLabel)): \(selectedRouteBestScore)" + (legacy > 0 ? "  •  Legacy: \(legacy)" : "") + "\n\(playtestGuide.releaseIdentity.version)  /  \(playtestGuide.releaseIdentity.build)"
    }

    private var titleInstructionText: String {
        "Choose: sides / ← →   •   Play: center / Return\nMove: drag / WASD   •   Fire: hold / Space\nAim: second finger / IJKL\n--reset-high-scores  /  --mute-audio"
    }

    private func renderEnemies() {
        enemyNodes.reconcile(game.state.enemies.filter { $0.isActive && !$0.isRemoved },
                             id: { $0.id }, make: ArcadeEntityArt.enemy) { node, enemy in
            node.position = Self.cgPoint(enemy.position)
            let relayWarning = enemy.relayRole != nil && enemy.fireInterval != nil && enemy.fireCooldownRemaining <= 0.55
            node.childNode(withName: "warning")?.isHidden = !(enemy.isTelegraphing || relayWarning)
            if let threat = enemy.flightThreat, node.childNode(withName: "signature") == nil {
                let glyph = SKLabelNode(fontNamed: "Menlo-Bold")
                switch threat.kind {
                case .railWisp: glyph.text = "≫"
                case .sluiceBloom: glyph.text = "✳"
                case .mirrorKite: glyph.text = "◇"
                case .spindleLink, .spindleAnchor: glyph.text = "⊙"
                }
                glyph.name = "signature"
                glyph.fontColor = ArcadeColor.warning.color
                glyph.fontSize = 19
                glyph.position.y = 20
                node.addChild(glyph)
            }
            if enemy.relayRole == .screenCarrier {
                let shield: SKShapeNode
                if let existing = node.childNode(withName: "relayShield") as? SKShapeNode {
                    shield = existing
                } else {
                    shield = SKShapeNode(rectOf: CGSize(width: 4, height: CGFloat(enemy.collisionRadius * 2.5)))
                    shield.name = "relayShield"
                    shield.position.x = CGFloat(-enemy.collisionRadius - 4)
                    shield.fillColor = ArcadeColor.reward.color
                    shield.strokeColor = .clear
                    node.addChild(shield)
                }
                shield.isHidden = !FlybyNighterGame.relayShieldIsActive(at: game.state.elapsedTime)
            }
        }
    }

    private func renderGifts() {
        giftNodes.reconcile(game.state.gifts.filter { $0.isActive && !$0.isCollected && !$0.isExpired },
                            id: { $0.id }, make: ArcadeEntityArt.gift) { node, gift in
            node.position = Self.cgPoint(gift.position)
        }
    }

    private func renderObstacles() {
        let shearIDs = glassShearObstacleIDs
        let time = game.state.elapsedTime
        let material = TerrainMaterial(route: selectedRouteID)
        obstacleNodes.reconcile(game.state.obstacles.filter { $0.isActive },
                                id: { $0.id },
                                make: { TerrainTextureAtlas.obstacle($0, material: material) }) { node, obstacle in
            node.position = Self.cgPoint(obstacle.position)
            if obstacle.kind == .staticObstacle {
                node.fillColor = node.fillTexture == nil ? ArcadeColor.hullShadow.color : .white
                node.strokeColor = ArcadeColor.hostile.color
                node.lineWidth = 2
            } else {
                let phase = GateVisualPhase(obstacle: obstacle, elapsedTime: time)
                let dangerous = phase == .dangerous
                let warning = phase == .warning
                node.fillColor = dangerous ? ArcadeColor.danger.color.withAlphaComponent(0.48) : .clear
                node.strokeColor = dangerous ? ArcadeColor.danger.color :
                    (warning || shearIDs.contains(obstacle.id) ? ArcadeColor.warning.color : ArcadeColor.player.color)
                node.lineWidth = warning ? 4 : 2
                node.childNode(withName: "stripes")?.isHidden = !dangerous
                node.childNode(withName: "warning")?.isHidden = !warning
            }
        }
    }

    private func renderProjectiles() {
        projectileNodes.reconcile(game.state.projectiles, id: { $0.id },
                                  make: ArcadeEntityArt.projectile) { node, projectile in
            node.position = Self.cgPoint(projectile.position)
            node.zRotation = CGFloat(atan2(projectile.velocity.y, projectile.velocity.x))
        }
    }

    private func renderOverlay() {
        soundControl.isHidden = game.state.runState == .playing
        soundLabel.isHidden = soundControl.isHidden
        soundLabel.text = audioPlayer.isEnabled ? "Sound: On" : "Sound: Off"
        for (index, channel) in ArcadeAudioChannel.allCases.enumerated() {
            volumeControls[index].isHidden = soundControl.isHidden
            volumeLabels[index].isHidden = soundControl.isHidden
            let name = channel == .ambience ? "Music" : "SFX"
            volumeLabels[index].text = "\(name): \(audioPlayer.mix.level(for: channel))%"
        }
        switch game.state.runState {
        case .title:
            setOverlayHidden(false)
            previewShip.isHidden = false
            titleHero.isHidden = false
            titleEyebrow.isHidden = false
            routeCard.isHidden = false
            let accent = selectedRouteID == .neonRift ? ArcadeColor.player : ArcadeColor.warning
            routeLabel.fontColor = accent.color
            actionBackplate.fillColor = accent.color
            actionLabel.text = "PLAY ROUTE"
            let l = layout
            let center = size.height / 2
            previewShip.position.y = center + CGFloat(l.titleHeroY + titleMotion.shipOffset(reducedMotion: reducedMotion))
            previewShip.setScale(CGFloat(l.titleHeroScale))
            titleHero.position = CGPoint(x: size.width / 2, y: center + CGFloat(l.titleHeroY))
            titleHero.setScale(CGFloat(l.titleArtworkScale))
            titleHero.render(route: selectedRouteID, phase: titleMotion.backgroundProgress / 120, reducedMotion: reducedMotion)
            overlayBackplate.fillColor = ArcadeColor.void.color.withAlphaComponent(0.86)
            overlayBackplate.strokeColor = accent.color.withAlphaComponent(0.55)
            titleLabel.fontColor = ArcadeColor.friendly.color
            previewShip.childNode(withName: "engine")?.alpha = CGFloat(titleMotion.engineOpacity(reducedMotion: reducedMotion))
            titleLabel.position.y = center + CGFloat(l.titleWordmarkY)
            routeLabel.position.y = center + CGFloat(l.titleRouteY)
            resultLabel.position.y = center + CGFloat(l.titleDetailsTop)
            routeCard.strokeColor = accent.color.withAlphaComponent(0.45)
            titleLabel.text = playtestGuide.visualIdentity.appTitle
            routeLabel.text = "‹  \(selectedRouteDisplayName)  ›"
            resultLabel.text = titleGuideText
            instructionLabel.text = titleInstructionText
        case .playing:
            setOverlayHidden(true)
        case .completed:
            setOverlayHidden(false)
            previewShip.isHidden = true
            actionLabel.text = "REPLAY"
            titleLabel.text = "Route Complete"
            routeLabel.text = "‹  \(selectedRouteDisplayName)  ›"
            resultLabel.text = "Score \(game.state.score)  •  Best (\(scoreWidthLabel)): \(selectedRouteBestScore)\(bestMarker)\n\(scoreBreakdownText)"
            instructionLabel.text = "Side tap/click or ←/→: change route\nCenter tap/click or Return: replay"
        case .failed:
            setOverlayHidden(false)
            previewShip.isHidden = true
            actionLabel.text = "RETRY"
            titleLabel.text = "Run Failed"
            routeLabel.text = "‹  \(selectedRouteDisplayName)  ›"
            resultLabel.text = "Score \(game.state.score)  •  Best (\(scoreWidthLabel)): \(selectedRouteBestScore)\(bestMarker)\n\(scoreBreakdownText)"
            instructionLabel.text = "Side tap/click or ←/→: change route\nCenter tap/click or Return: retry"
        }
        if game.state.runState != .playing {
            let l = layout
            if game.state.runState != .title {
                overlayBackplate.fillColor = ArcadeColor.panel.color
                overlayBackplate.strokeColor = ArcadeColor.hullShadow.color
                titleLabel.fontColor = ArcadeColor.player.color
                titleLabel.position.y = size.height / 2 + CGFloat(l.titleY)
                routeLabel.position.y = size.height / 2 + CGFloat(l.routeY)
                resultLabel.position.y = size.height / 2 + CGFloat(l.detailsTop)
                routeLabel.fontColor = ArcadeColor.warning.color
                actionBackplate.fillColor = ArcadeColor.player.color
            }
            let isTitle = game.state.runState == .title
            fit(titleLabel, font: CGFloat(isTitle ? l.titleDisplayFont : l.titleFont), width: CGFloat(l.overlayWidth - 28), height: CGFloat(l.overlayHeight * (isTitle ? 0.115 : 0.09)))
            fit(routeLabel, font: l.compact ? 14 : 18, width: CGFloat(l.overlayWidth * 0.82), height: CGFloat(l.overlayHeight * 0.05))
            let detailsHeight = isTitle ? l.titleDetailsHeight : l.detailsHeight
            fit(resultLabel, font: CGFloat(l.bodyFont), width: CGFloat(l.overlayWidth - 28), height: CGFloat(detailsHeight))
            fit(instructionLabel, font: l.compact ? 11 : 13, width: CGFloat(l.overlayWidth - 28), height: CGFloat(l.instructionHeight))
        }
    }

    private func setOverlayHidden(_ hidden: Bool) {
        overlayBackplate.isHidden = hidden
        actionBackplate.isHidden = hidden
        actionLabel.isHidden = hidden
        previewShip.isHidden = hidden
        titleHero.isHidden = true
        titleEyebrow.isHidden = true
        routeCard.isHidden = true
        streakLabel.isHidden = !hidden
        hudBackplate.isHidden = !hidden
        hudLabel.isHidden = !hidden
        powerLabel.isHidden = !hidden
        titleLabel.isHidden = hidden
        routeLabel.isHidden = hidden
        resultLabel.isHidden = hidden
        instructionLabel.isHidden = hidden
    }

    private static func cgPoint(_ vector: Vector2) -> CGPoint {
        CGPoint(x: CGFloat(vector.x), y: CGFloat(vector.y))
    }


}
#else
public enum FlybyNighterSpriteKitUnavailable {}
#endif

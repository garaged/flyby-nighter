import Foundation

public struct Vector2: Equatable, Sendable {
    public var x: Double
    public var y: Double

    public init(x: Double = 0, y: Double = 0) {
        self.x = x
        self.y = y
    }

    public func clampedComponents(min minimum: Double, max maximum: Double) -> Vector2 {
        Vector2(
            x: Swift.min(Swift.max(x, minimum), maximum),
            y: Swift.min(Swift.max(y, minimum), maximum)
        )
    }

    public func distanceSquared(to other: Vector2) -> Double {
        let dx = x - other.x
        let dy = y - other.y
        return dx * dx + dy * dy
    }
}

public struct PlayableBounds: Equatable, Sendable {
    public var minX: Double
    public var maxX: Double
    public var minY: Double
    public var maxY: Double

    public init(minX: Double, maxX: Double, minY: Double, maxY: Double) {
        precondition(minX <= maxX, "minX must be <= maxX")
        precondition(minY <= maxY, "minY must be <= maxY")
        self.minX = minX
        self.maxX = maxX
        self.minY = minY
        self.maxY = maxY
    }

    public func clamp(_ point: Vector2) -> Vector2 {
        Vector2(
            x: Swift.min(Swift.max(point.x, minX), maxX),
            y: Swift.min(Swift.max(point.y, minY), maxY)
        )
    }
}

public struct CollisionBox: Equatable, Sendable {
    public var halfWidth: Double
    public var halfHeight: Double

    public init(halfWidth: Double, halfHeight: Double) {
        self.halfWidth = halfWidth
        self.halfHeight = halfHeight
    }

    public func contains(circleCenter: Vector2, circleRadius: Double, boxCenter: Vector2) -> Bool {
        let closestX = Swift.min(Swift.max(circleCenter.x, boxCenter.x - halfWidth), boxCenter.x + halfWidth)
        let closestY = Swift.min(Swift.max(circleCenter.y, boxCenter.y - halfHeight), boxCenter.y + halfHeight)
        let closestPoint = Vector2(x: closestX, y: closestY)
        return closestPoint.distanceSquared(to: circleCenter) <= circleRadius * circleRadius
    }
}

public enum RunState: Equatable, Sendable {
    case title
    case playing
    case completed
    case failed
}

public enum PowerKind: Equatable, Sendable {
    case rapid
    case spread
}

public enum GiftKind: Equatable, Sendable {
    case rapid
    case spread
    case shield
}

public enum ProjectileOwner: Equatable, Sendable {
    case player
    case enemy
}

public enum DamageSource: Equatable, Sendable {
    case enemyBullet
    case enemyCollision
    case staticObstacle
    case pulseGate
    case terrain
}

public enum EnemyRemovalReason: Equatable, Sendable {
    case defeated, escaped, collision
}

public enum EnemyKind: Equatable, Sendable {
    case drifter
    case needler
    case sentry
}

public enum ObstacleKind: Equatable, Sendable {
    case staticObstacle
    case pulseGate
}

public struct ActivePower: Equatable, Sendable {
    public var kind: PowerKind
    public var remainingTime: TimeInterval

    public init(kind: PowerKind, remainingTime: TimeInterval) {
        self.kind = kind
        self.remainingTime = remainingTime
    }
}

public struct PlayerState: Equatable, Sendable {
    public var position: Vector2
    public var hp: Int
    public var shieldCharges: Int
    public var invulnerabilityRemaining: TimeInterval
    public var activePower: ActivePower?

    public init(
        position: Vector2,
        hp: Int = 3,
        shieldCharges: Int = 0,
        invulnerabilityRemaining: TimeInterval = 0,
        activePower: ActivePower? = nil
    ) {
        self.position = position
        self.hp = hp
        self.shieldCharges = shieldCharges
        self.invulnerabilityRemaining = invulnerabilityRemaining
        self.activePower = activePower
    }
}

public struct ProjectileState: Equatable, Identifiable, Sendable {
    public var id: Int
    public var owner: ProjectileOwner
    public var position: Vector2
    public var velocity: Vector2
    public var damage: Int
    public var collisionRadius: Double

    public init(
        id: Int,
        owner: ProjectileOwner,
        position: Vector2,
        velocity: Vector2,
        damage: Int = 1,
        collisionRadius: Double = 4
    ) {
        self.id = id
        self.owner = owner
        self.position = position
        self.velocity = velocity
        self.damage = damage
        self.collisionRadius = collisionRadius
    }
}

public enum RelayEnemyRole: Equatable, Sendable {
    case wallSentry
    case shaftAmbusher
    case screenCarrier
}

public struct EnemyState: Equatable, Identifiable, Sendable {
    public var id: Int
    public var kind: EnemyKind
    public var spawnProgress: Double
    public var position: Vector2
    public var velocity: Vector2
    public var hp: Int
    public var collisionRadius: Double
    public var isActive: Bool
    public var isRemoved: Bool
    public var fireCooldownRemaining: TimeInterval
    public var fireInterval: TimeInterval?
    public var approachWarningRemaining: TimeInterval
    public var removalReason: EnemyRemovalReason?
    public var relayRole: RelayEnemyRole? = nil
    public var flightThreat: FlightThreat? = nil

    public init(
        id: Int,
        kind: EnemyKind,
        spawnProgress: Double,
        position: Vector2,
        velocity: Vector2,
        hp: Int,
        collisionRadius: Double,
        isActive: Bool = false,
        isRemoved: Bool = false,
        fireCooldownRemaining: TimeInterval = 0,
        fireInterval: TimeInterval? = nil,
        approachWarningRemaining: TimeInterval = 0,
        removalReason: EnemyRemovalReason? = nil
    ) {
        self.id = id
        self.kind = kind
        self.spawnProgress = spawnProgress
        self.position = position
        self.velocity = velocity
        self.hp = hp
        self.collisionRadius = collisionRadius
        self.isActive = isActive
        self.isRemoved = isRemoved
        self.fireCooldownRemaining = fireCooldownRemaining
        self.fireInterval = fireInterval
        self.approachWarningRemaining = approachWarningRemaining
        self.removalReason = removalReason
    }
}

public struct GiftState: Equatable, Identifiable, Sendable {
    public var id: Int
    public var kind: GiftKind
    public var spawnProgress: Double
    public var position: Vector2
    public var collisionRadius: Double
    public var isActive: Bool
    public var isCollected: Bool
    public var isExpired: Bool

    public init(
        id: Int,
        kind: GiftKind,
        spawnProgress: Double,
        position: Vector2,
        collisionRadius: Double = 16,
        isActive: Bool = false,
        isCollected: Bool = false,
        isExpired: Bool = false
    ) {
        self.id = id
        self.kind = kind
        self.spawnProgress = spawnProgress
        self.position = position
        self.collisionRadius = collisionRadius
        self.isActive = isActive
        self.isCollected = isCollected
        self.isExpired = isExpired
    }
}

public struct ObstacleState: Equatable, Identifiable, Sendable {
    public var id: Int
    public var kind: ObstacleKind
    public var spawnProgress: Double
    public var position: Vector2
    public var velocity: Vector2
    public var collisionBox: CollisionBox
    public var isActive: Bool
    public var isExpired: Bool
    public var pulsePeriod: TimeInterval
    public var pulseDangerDuration: TimeInterval
    public var pulsePhaseOffset: TimeInterval

    public init(
        id: Int,
        kind: ObstacleKind,
        spawnProgress: Double,
        position: Vector2,
        velocity: Vector2,
        collisionBox: CollisionBox,
        isActive: Bool = false,
        pulsePeriod: TimeInterval = 2.0,
        pulseDangerDuration: TimeInterval = 1.0,
        pulsePhaseOffset: TimeInterval = 0,
        isExpired: Bool = false
    ) {
        self.id = id
        self.kind = kind
        self.spawnProgress = spawnProgress
        self.position = position
        self.velocity = velocity
        self.collisionBox = collisionBox
        self.isActive = isActive
        self.pulsePeriod = pulsePeriod
        self.pulseDangerDuration = pulseDangerDuration
        self.pulsePhaseOffset = pulsePhaseOffset
        self.isExpired = isExpired
    }

    public func isDangerous(elapsedTime: TimeInterval) -> Bool {
        switch kind {
        case .staticObstacle:
            return true
        case .pulseGate:
            guard pulsePeriod > 0 else { return true }
            let phase = (elapsedTime + pulsePhaseOffset).truncatingRemainder(dividingBy: pulsePeriod)
            return phase >= 0 && phase < pulseDangerDuration
        }
    }
}

public struct GameContent: Equatable, Sendable {
    public var enemies: [EnemyState]
    public var gifts: [GiftState]
    public var obstacles: [ObstacleState]

    public init(enemies: [EnemyState] = [], gifts: [GiftState] = [], obstacles: [ObstacleState] = []) {
        self.enemies = enemies
        self.gifts = gifts
        self.obstacles = obstacles
    }

    public static let empty = GameContent()

    public static let neonRift = GameContent(
        enemies: [
            EnemyState(
                id: 1,
                kind: .drifter,
                spawnProgress: 260,
                position: Vector2(x: 360, y: 420),
                velocity: Vector2(x: -65, y: -12),
                hp: 1,
                collisionRadius: 18,
                fireCooldownRemaining: 0.8,
                fireInterval: 1.8
            ),
            EnemyState(
                id: 2,
                kind: .needler,
                spawnProgress: 720,
                position: Vector2(x: 365, y: 145),
                velocity: Vector2(x: -260, y: 85),
                hp: 1,
                collisionRadius: 14,
                fireInterval: nil
            ),
            EnemyState(
                id: 3,
                kind: .sentry,
                spawnProgress: 1_280,
                position: Vector2(x: 365, y: 300),
                velocity: Vector2(x: -120, y: 0),
                hp: 2,
                collisionRadius: 20,
                fireCooldownRemaining: 0.4,
                fireInterval: 1.2
            )
        ],
        gifts: [
            GiftState(id: 1, kind: .rapid, spawnProgress: 430, position: Vector2(x: 360, y: 245)),
            GiftState(id: 2, kind: .spread, spawnProgress: 970, position: Vector2(x: 360, y: 470)),
            GiftState(id: 3, kind: .shield, spawnProgress: 1_520, position: Vector2(x: 360, y: 180))
        ],
        obstacles: [
            ObstacleState(
                id: 1,
                kind: .staticObstacle,
                spawnProgress: 520,
                position: Vector2(x: 370, y: 520),
                velocity: Vector2(x: -120, y: 0),
                collisionBox: CollisionBox(halfWidth: 32, halfHeight: 42)
            ),
            ObstacleState(
                id: 2,
                kind: .staticObstacle,
                spawnProgress: 1_050,
                position: Vector2(x: 370, y: 80),
                velocity: Vector2(x: -120, y: 0),
                collisionBox: CollisionBox(halfWidth: 38, halfHeight: 48)
            ),
            ObstacleState(
                id: 3,
                kind: .pulseGate,
                spawnProgress: 1_760,
                position: Vector2(x: 370, y: 300),
                velocity: Vector2(x: -120, y: 0),
                collisionBox: CollisionBox(halfWidth: 14, halfHeight: 225),
                pulsePeriod: 2.0,
                pulseDangerDuration: 1.0,
                pulsePhaseOffset: 0
            )
        ]
    )
}

public struct GameInput: Equatable, Sendable {
    public var movement: Vector2
    public var isFiring: Bool
    public var aim: FireDirection

    public init(movement: Vector2 = Vector2(), isFiring: Bool = false, aim: FireDirection = .forward) {
        self.movement = movement
        self.isFiring = isFiring
        self.aim = aim
    }
}

public struct GameConfig: Equatable, Sendable {
    public var maxHP: Int
    public var initialPlayerPosition: Vector2
    public var playableBounds: PlayableBounds
    public var playerSpeed: Double
    public var routeLength: Double
    public var routeSpeed: Double
    public var baseFireCooldown: TimeInterval
    public var rapidFireCooldown: TimeInterval
    public var giftDuration: TimeInterval
    public var postHitInvulnerability: TimeInterval
    public var bulletSpeed: Double
    public var enemyBulletSpeed: Double
    public var offscreenProjectilePadding: Double
    public var playerCollisionRadius: Double
    public var enemyScore: Int
    public var giftScore: Int
    public var completionScore: Int
    public var remainingHPBonus: Int
    public var initialContent: GameContent
    public var encounterStarts: [Double]
    /// Optional world-space terrain; legacy routes remain unaffected when nil.
    public var caveProfile: CaveProfile?
    /// Experimental path-based movement; content, projectiles and rendering
    /// must be integrated before exposing a path-based route to players.
    public var routePath: RoutePath? = nil
    public var worldTerrain: WorldTerrain? = nil
    public var relayWardenProgress: Double? = nil
    public var relayArenaStyle: RelayArenaStyle = .ember
    /// Authoritative run viewport; legacy and synthetic configurations default to compact.
    public var flightSpace: FlightSpace = .compact

    public init(
        maxHP: Int = 3,
        initialPlayerPosition: Vector2 = Vector2(x: 160, y: 300),
        playableBounds: PlayableBounds = PlayableBounds(minX: 48, maxX: 320, minY: 48, maxY: 552),
        playerSpeed: Double = 260,
        routeLength: Double = 4_000,
        routeSpeed: Double = 120,
        baseFireCooldown: TimeInterval = 0.25,
        rapidFireCooldown: TimeInterval = 0.10,
        giftDuration: TimeInterval = 8,
        postHitInvulnerability: TimeInterval = 1,
        bulletSpeed: Double = 520,
        enemyBulletSpeed: Double = 190,
        offscreenProjectilePadding: Double = 420,
        playerCollisionRadius: Double = 14,
        enemyScore: Int = 100,
        giftScore: Int = 50,
        completionScore: Int = 1_000,
        remainingHPBonus: Int = 100,
        initialContent: GameContent = .neonRift,
        encounterStarts: [Double] = [],
        caveProfile: CaveProfile? = nil
    ) {
        self.maxHP = maxHP
        self.initialPlayerPosition = initialPlayerPosition
        self.playableBounds = playableBounds
        self.playerSpeed = playerSpeed
        self.routeLength = routeLength
        self.routeSpeed = routeSpeed
        self.baseFireCooldown = baseFireCooldown
        self.rapidFireCooldown = rapidFireCooldown
        self.giftDuration = giftDuration
        self.postHitInvulnerability = postHitInvulnerability
        self.bulletSpeed = bulletSpeed
        self.enemyBulletSpeed = enemyBulletSpeed
        self.offscreenProjectilePadding = offscreenProjectilePadding
        self.playerCollisionRadius = playerCollisionRadius
        self.enemyScore = enemyScore
        self.giftScore = giftScore
        self.completionScore = completionScore
        self.remainingHPBonus = remainingHPBonus
        self.initialContent = initialContent
        self.encounterStarts = encounterStarts
        self.caveProfile = caveProfile
    }

    public static let m0 = GameConfig()
}

public struct GameState: Equatable, Sendable {
    public var runState: RunState
    public var elapsedTime: TimeInterval
    public var routeProgress: Double
    public var score: Int
    public var scoreBreakdown: ScoreBreakdown
    public var streakCount: Int
    public var encounterIndex: Int?
    public var player: PlayerState
    public var projectiles: [ProjectileState]
    public var enemies: [EnemyState]
    public var gifts: [GiftState]
    public var obstacles: [ObstacleState]
    public var fireCooldownRemaining: TimeInterval
    public var nextProjectileID: Int

    public init(
        runState: RunState,
        elapsedTime: TimeInterval = 0,
        routeProgress: Double,
        score: Int,
        player: PlayerState,
        projectiles: [ProjectileState] = [],
        enemies: [EnemyState] = [],
        gifts: [GiftState] = [],
        obstacles: [ObstacleState] = [],
        fireCooldownRemaining: TimeInterval = 0,
        nextProjectileID: Int = 1,
        scoreBreakdown: ScoreBreakdown = ScoreBreakdown(),
        streakCount: Int = 0,
        encounterIndex: Int? = nil
    ) {
        self.runState = runState
        self.elapsedTime = elapsedTime
        self.routeProgress = routeProgress
        self.score = score
        self.scoreBreakdown = scoreBreakdown
        self.streakCount = streakCount
        self.encounterIndex = encounterIndex
        self.player = player
        self.projectiles = projectiles
        self.enemies = enemies
        self.gifts = gifts
        self.obstacles = obstacles
        self.fireCooldownRemaining = fireCooldownRemaining
        self.nextProjectileID = nextProjectileID
    }

    public static func title(config: GameConfig = .m0) -> GameState {
        GameState(
            runState: .title,
            routeProgress: 0,
            score: 0,
            player: PlayerState(position: config.initialPlayerPosition, hp: config.maxHP),
            enemies: config.initialContent.enemies,
            gifts: config.initialContent.gifts,
            obstacles: config.initialContent.obstacles
        )
    }

    public static func freshRun(config: GameConfig = .m0) -> GameState {
        GameState(
            runState: .playing,
            routeProgress: 0,
            score: 0,
            player: PlayerState(position: config.initialPlayerPosition, hp: config.maxHP),
            enemies: config.initialContent.enemies,
            gifts: config.initialContent.gifts,
            obstacles: config.initialContent.obstacles
        )
    }
}

public enum GameEvent: Equatable, Sendable {
    case runStarted
    case routeCompleted(score: Int)
    case runFailed(score: Int)
    case playerFired(projectileCount: Int)
    case enemyFired(enemyID: Int)
    case enemySpawned(EnemyKind)
    case giftSpawned(GiftKind)
    case obstacleSpawned(ObstacleKind)
    case giftCollected(GiftKind)
    case powerExpired(PowerKind)
    case shieldUsed
    case playerDamaged(remainingHP: Int)
    case damageIgnored
    case enemyRemoved(score: Int)
    case enemyGuarded
}

public struct FlybyNighterGame: Equatable, Sendable {
    public private(set) var state: GameState
    public private(set) var relayWarden: RelayWarden? = nil
    public var config: GameConfig

    public init(config: GameConfig = .m0) {
        self.config = config
        self.state = .title(config: config)
    }

    public mutating func startRun() -> [GameEvent] {
        state = .freshRun(config: config)
        relayWarden = nil
        return [.runStarted]
    }

    public mutating func restartRun() -> [GameEvent] {
        startRun()
    }

    /// Live viewport changes preserve all active world positions and run state.
    /// A narrower field is deferred until the player is within its legal bounds.
    /// Only never-spawned content is repositioned to the new entry edge.
    @discardableResult
    public mutating func resizeFlightSpace(to space: FlightSpace, route: RouteID) -> Bool {
        guard state.runState == .playing, space != config.flightSpace else { return false }
        if usesWorldPath {
            var bounds = config.playableBounds
            bounds.maxX += space.width - config.flightSpace.width
            guard bounds.maxX >= bounds.minX, bounds.clamp(state.player.position) == state.player.position else { return false }
            config.flightSpace = space
            config.playableBounds = bounds
            return true
        }
        guard config.caveProfile != nil else { return false }
        let next = M11Routes.configuration(for: route, flightSpace: space)
        guard next.caveProfile == config.caveProfile,
              next.playableBounds.clamp(state.player.position) == state.player.position else { return false }
        for i in state.enemies.indices where !state.enemies[i].isActive && !state.enemies[i].isRemoved {
            if let spawn = next.initialContent.enemies.first(where: { $0.id == state.enemies[i].id }) {
                state.enemies[i].position = spawn.position
            }
        }
        for i in state.gifts.indices where !state.gifts[i].isActive && !state.gifts[i].isCollected && !state.gifts[i].isExpired {
            if let spawn = next.initialContent.gifts.first(where: { $0.id == state.gifts[i].id }) {
                state.gifts[i].position = spawn.position
            }
        }
        for i in state.obstacles.indices where !state.obstacles[i].isActive && !state.obstacles[i].isExpired {
            if let spawn = next.initialContent.obstacles.first(where: { $0.id == state.obstacles[i].id }) {
                state.obstacles[i].position = spawn.position
            }
        }
        config.flightSpace = space
        config.playableBounds = next.playableBounds
        // Retain a coherent restart configuration as well.
        config.initialContent = next.initialContent
        config.initialPlayerPosition = next.initialPlayerPosition
        return true
    }

    @discardableResult
    public mutating func update(deltaTime rawDeltaTime: TimeInterval, input: GameInput = GameInput()) -> [GameEvent] {
        guard state.runState == .playing else { return [] }

        guard rawDeltaTime.isFinite, rawDeltaTime >= 0 else { return [] }
        let deltaTime = rawDeltaTime
        var events: [GameEvent] = []

        state.elapsedTime += deltaTime
        events.append(contentsOf: advanceTimers(deltaTime: deltaTime))
        let previousPlayer = state.player.position
        let previousProgress = state.routeProgress
        let previousEnemies = state.enemies.map(\.position)
        let previouslyActiveEnemies = usesWorldPath ? state.enemies.map(\.isActive) : []
        applyMovement(deltaTime: deltaTime, movement: input.movement)
        state.routeProgress = Swift.min(config.routeLength, state.routeProgress + config.routeSpeed * deltaTime)
        if let gate = config.relayWardenProgress, relayWarden?.phase != .defeated {
            state.routeProgress = min(state.routeProgress, gate)
        }
        events.append(contentsOf: resolveTerrainMovement(previousPlayer: previousPlayer, previousProgress: previousProgress))
        guard state.runState == .playing else { return events }
        events.append(contentsOf: advanceRelayWarden(deltaTime: deltaTime))
        guard state.runState == .playing else { return events }
        rebaseWorldContent(from: previousProgress, to: state.routeProgress)
        updateEncounter()
        events.append(contentsOf: spawnContent())
        advanceWorldContent(deltaTime: deltaTime, routeAdvance: state.routeProgress - previousProgress)
        let firstNewProjectileID = state.nextProjectileID
        if usesWorldPath { events.append(contentsOf: advanceFlightThreats(deltaTime: deltaTime)) }
        events.append(contentsOf: fireEnemies(deltaTime: deltaTime))

        if input.isFiring {
            events.append(contentsOf: fireIfReady(direction: input.aim))
        }

        advanceProjectiles(deltaTime: deltaTime)
        events.append(contentsOf: resolveCollisions(deltaTime: deltaTime, previousPlayer: previousPlayer, previousEnemies: previousEnemies, previousProgress: previousProgress, firstNewProjectileID: firstNewProjectileID, previouslyActiveEnemies: previouslyActiveEnemies))
        if usesWorldPath && state.runState == .playing { events.append(contentsOf: resolveFlightLinks()) }
        if config.caveProfile != nil || usesWorldPath { cullProjectiles() }

        if state.routeProgress >= config.routeLength, state.runState == .playing {
            state.runState = .completed
            state.scoreBreakdown.completionBonus = max(0, config.completionScore)
            state.scoreBreakdown.remainingHPBonus = ScoreBreakdown.multiply(state.player.hp, config.remainingHPBonus)
            state.score = state.scoreBreakdown.total
            events.append(.routeCompleted(score: state.score))
        }

        return events
    }

    @discardableResult
    public mutating func collectGift(_ gift: GiftKind) -> [GameEvent] {
        guard state.runState == .playing else { return [] }
        applyGiftEffect(gift)
        awardGift()
        return [.giftCollected(gift)]
    }

    @discardableResult
    public mutating func applyDamage(from source: DamageSource) -> [GameEvent] {
        guard state.runState == .playing else { return [.damageIgnored] }
        guard state.player.invulnerabilityRemaining <= 0 else { return [.damageIgnored] }

        if state.player.shieldCharges > 0 {
            state.player.shieldCharges -= 1
            state.player.invulnerabilityRemaining = config.postHitInvulnerability
            return [.shieldUsed]
        }

        state.streakCount = 0
        state.player.hp = Swift.max(0, state.player.hp - 1)
        state.player.invulnerabilityRemaining = config.postHitInvulnerability

        var events: [GameEvent] = [.playerDamaged(remainingHP: state.player.hp)]
        if state.player.hp == 0 {
            state.runState = .failed
            events.append(.runFailed(score: state.score))
        }
        return events
    }

    @discardableResult
    public mutating func recordEnemyRemoved() -> [GameEvent] {
        guard state.runState == .playing else { return [] }
        awardEnemy(encounter: state.encounterIndex)
        return [.enemyRemoved(score: state.score)]
    }

    private func encounterIndex(at progress: Double) -> Int? {
        config.encounterStarts.lastIndex { $0 <= progress }
    }

    private mutating func updateEncounter() {
        let next = encounterIndex(at: state.routeProgress)
        if next != state.encounterIndex {
            state.encounterIndex = next
            state.streakCount = 0
        }
    }

    private mutating func awardEnemy(encounter: Int?) {
        let base = max(0, config.enemyScore)
        state.scoreBreakdown.enemyPoints = ScoreBreakdown.add(state.scoreBreakdown.enemyPoints, base)
        if let encounter, encounter == state.encounterIndex {
            state.streakCount = min(4, state.streakCount + 1)
            let bonus: Int
            switch state.streakCount {
            case 2: bonus = base / 4
            case 3: bonus = base / 2
            case 4: bonus = base
            default: bonus = 0
            }
            state.scoreBreakdown.streakBonus = ScoreBreakdown.add(state.scoreBreakdown.streakBonus, bonus)
        }
        state.score = state.scoreBreakdown.total
    }

    private mutating func awardGift() {
        state.scoreBreakdown.giftPoints = ScoreBreakdown.add(state.scoreBreakdown.giftPoints, config.giftScore)
        state.score = state.scoreBreakdown.total
    }

    private mutating func advanceRelayWarden(deltaTime: TimeInterval) -> [GameEvent] {
        guard let gate = config.relayWardenProgress, state.routeProgress >= gate else { return [] }
        guard var warden = relayWarden else {
            let crown = config.relayArenaStyle.opensWithTwoPulses
            relayWarden = RelayWarden(health: crown ? 8 : 12, opensWithTwoPulses: crown)
            return []
        }
        warden.advance(deltaTime)
        relayWarden = warden
        let lane = config.relayArenaStyle.lane(warden.lane)
        if warden.phase == .pulse,
           lane.box.contains(circleCenter: state.player.position, circleRadius: config.playerCollisionRadius, boxCenter: lane.center) {
            return applyDamage(from: .pulseGate)
        }
        return []
    }

    private mutating func advanceTimers(deltaTime: TimeInterval) -> [GameEvent] {
        var events: [GameEvent] = []

        state.fireCooldownRemaining = Swift.max(0, state.fireCooldownRemaining - deltaTime)
        state.player.invulnerabilityRemaining = Swift.max(0, state.player.invulnerabilityRemaining - deltaTime)

        if var activePower = state.player.activePower {
            activePower.remainingTime -= deltaTime
            if activePower.remainingTime <= 0 {
                state.player.activePower = nil
                events.append(.powerExpired(activePower.kind))
            } else {
                state.player.activePower = activePower
            }
        }

        return events
    }

    private mutating func applyMovement(deltaTime: TimeInterval, movement rawMovement: Vector2) {
        let movement = rawMovement.clampedComponents(min: -1, max: 1)
        let nextPosition = Vector2(
            x: state.player.position.x + movement.x * config.playerSpeed * deltaTime,
            y: state.player.position.y + movement.y * config.playerSpeed * deltaTime
        )
        state.player.position = config.playableBounds.clamp(nextPosition)
    }

    /// Converts the accepted horizontal viewport frame to world coordinates.
    /// All terrain consumers use this seam; the legacy mapping stays exact.
    private func worldPosition(_ local: Vector2, at progress: Double) -> Vector2 {
        Vector2(x: progress + local.x, y: local.y)
    }

    /// Bridges screen-relative player positions into the authored route frame.
    /// On contact, stop both the scroll and the player's requested movement at
    /// the same time fraction. This keeps the ship inside its control bounds
    /// and leaves room to steer away before forward scrolling resumes.
    private mutating func resolveTerrainMovement(previousPlayer: Vector2, previousProgress: Double) -> [GameEvent] {
        if let path = config.routePath, let terrain = config.worldTerrain {
            let fraction: Double
            do {
                guard let hit = try terrain.firstContact(along: path, from: previousProgress,
                    through: state.routeProgress, localStart: previousPlayer,
                    localEnd: state.player.position, radius: config.playerCollisionRadius) else { return [] }
                let movement = hypot(state.player.position.x - previousPlayer.x,
                                     state.player.position.y - previousPlayer.y)
                let distance = state.routeProgress - previousProgress + movement
                fraction = max(0, hit - (distance > 0 ? 0.01 / distance : 0))
            } catch {
                // Invalid geometry or arithmetic must not silently permit passage.
                state.routeProgress = previousProgress
                state.player.position = previousPlayer
                return []
            }
            let attempted = state.player.position
            state.routeProgress = previousProgress + (state.routeProgress - previousProgress) * fraction
            state.player.position = Vector2(
                x: previousPlayer.x + (attempted.x - previousPlayer.x) * fraction,
                y: previousPlayer.y + (attempted.y - previousPlayer.y) * fraction)
            return applyDamage(from: .terrain)
        }
        guard let cave = config.caveProfile else { return [] }
        let start = worldPosition(previousPlayer, at: previousProgress)
        let end = worldPosition(state.player.position, at: state.routeProgress)
        guard cave.opening(at: start.x) != nil, cave.opening(at: end.x) != nil else {
            state.routeProgress = previousProgress
            state.player.position = previousPlayer
            return applyDamage(from: .terrain)
        }
        guard let contact = cave.firstContact(from: start, to: end, radius: config.playerCollisionRadius) else { return [] }
        let dx = end.x - start.x, dy = end.y - start.y
        let length = hypot(dx, dy)
        // Keep a small gap to allow steering away on the next tick.
        let fraction = max(0, contact.fraction - (length > 0 ? 0.01 / length : 0))
        let attemptedPlayer = state.player.position
        state.routeProgress = previousProgress + (state.routeProgress - previousProgress) * fraction
        state.player.position = Vector2(
            x: previousPlayer.x + (attemptedPlayer.x - previousPlayer.x) * fraction,
            y: previousPlayer.y + (attemptedPlayer.y - previousPlayer.y) * fraction
        )
        return applyDamage(from: .terrain)
    }

    private mutating func spawnContent() -> [GameEvent] {
        var events: [GameEvent] = []

        for index in state.enemies.indices where !state.enemies[index].isActive && !state.enemies[index].isRemoved {
            if state.routeProgress >= state.enemies[index].spawnProgress {
                state.enemies[index].isActive = true
                if !config.encounterStarts.isEmpty && state.enemies[index].kind == .needler {
                    state.enemies[index].approachWarningRemaining = 0.55
                }
                events.append(.enemySpawned(state.enemies[index].kind))
            }
        }

        for index in state.gifts.indices where !state.gifts[index].isActive && !state.gifts[index].isCollected && !state.gifts[index].isExpired {
            if state.routeProgress >= state.gifts[index].spawnProgress {
                state.gifts[index].isActive = true
                events.append(.giftSpawned(state.gifts[index].kind))
            }
        }

        for index in state.obstacles.indices where !state.obstacles[index].isActive && !state.obstacles[index].isExpired {
            if state.routeProgress >= state.obstacles[index].spawnProgress {
                state.obstacles[index].isActive = true
                events.append(.obstacleSpawned(state.obstacles[index].kind))
            }
        }

        return events
    }

    private var usesWorldPath: Bool { config.routePath != nil && config.worldTerrain != nil }

    private func pathCameraOrigin(at progress: Double) -> Vector2? {
        guard usesWorldPath else { return nil }
        return config.routePath?.frame(at: progress)?.origin
    }

    /// Active positions are held in the logical viewport. Preserve their
    /// world positions while the path-following camera moves, including turns.
    /// Pending authored content is already expressed in its spawn viewport.
    private mutating func rebaseWorldContent(from previous: Double, to current: Double) {
        guard let oldOrigin = pathCameraOrigin(at: previous),
              let newOrigin = pathCameraOrigin(at: current) else { return }
        let dx = newOrigin.x - oldOrigin.x
        let dy = newOrigin.y - oldOrigin.y
        for i in state.projectiles.indices {
            state.projectiles[i].position.x -= dx
            state.projectiles[i].position.y -= dy
        }
        for i in state.enemies.indices where state.enemies[i].isActive && !state.enemies[i].isRemoved {
            state.enemies[i].position.x -= dx
            state.enemies[i].position.y -= dy
        }
        for i in state.gifts.indices where state.gifts[i].isActive && !state.gifts[i].isCollected && !state.gifts[i].isExpired {
            state.gifts[i].position.x -= dx
            state.gifts[i].position.y -= dy
        }
        for i in state.obstacles.indices where state.obstacles[i].isActive && !state.obstacles[i].isExpired {
            state.obstacles[i].position.x -= dx
            state.obstacles[i].position.y -= dy
        }
    }

    private mutating func advanceWorldContent(deltaTime: TimeInterval, routeAdvance: Double) {
        for index in state.enemies.indices where state.enemies[index].isActive && !state.enemies[index].isRemoved {
            if state.enemies[index].approachWarningRemaining > 0 {
                state.enemies[index].approachWarningRemaining = max(0, state.enemies[index].approachWarningRemaining - deltaTime)
                continue
            }
            state.enemies[index].position.x += state.enemies[index].velocity.x * deltaTime
            state.enemies[index].position.y += state.enemies[index].velocity.y * deltaTime
        }

        for index in state.gifts.indices where state.gifts[index].isActive && !state.gifts[index].isCollected && !state.gifts[index].isExpired {
            if config.routePath == nil || config.worldTerrain == nil {
                state.gifts[index].position.x -= config.caveProfile == nil ? config.routeSpeed * deltaTime : routeAdvance
            }
        }

        for index in state.obstacles.indices where state.obstacles[index].isActive {
            state.obstacles[index].position.x += state.obstacles[index].velocity.x * deltaTime
            state.obstacles[index].position.y += state.obstacles[index].velocity.y * deltaTime
        }

        if usesWorldPath {
            retireUnreachableWorldContent()
            return
        }
        let minimumX = config.playableBounds.minX - config.offscreenProjectilePadding
        for index in state.enemies.indices where state.enemies[index].isActive && !state.enemies[index].isRemoved {
            if state.enemies[index].position.x < minimumX {
                state.enemies[index].isRemoved = true
                state.enemies[index].removalReason = .escaped
            }
        }
        for index in state.gifts.indices where state.gifts[index].isActive && !state.gifts[index].isCollected && !state.gifts[index].isExpired {
            if state.gifts[index].position.x < minimumX {
                if config.encounterStarts.isEmpty {
                    state.gifts[index].isCollected = true
                } else {
                    state.gifts[index].isExpired = true
                    state.gifts[index].isActive = false
                }
            }
        }
        if !config.encounterStarts.isEmpty {
            for index in state.obstacles.indices where state.obstacles[index].isActive {
                if state.obstacles[index].position.x + state.obstacles[index].collisionBox.halfWidth < 0 {
                    state.obstacles[index].isActive = false
                    state.obstacles[index].isExpired = true
                }
            }
        }
    }

    /// Cull stationary content only when no future viewport can reach it.
    /// The conservative union includes return bends and the current camera.
    private mutating func retireUnreachableWorldContent() {
        guard let path = config.routePath,
              let frames = path.frames(from: state.routeProgress, through: path.length),
              let origin = frames.first?.origin else { return }
        var minX = 0.0, maxX = 0.0, minY = 0.0, maxY = 0.0
        for frame in frames {
            let x = frame.origin.x - origin.x, y = frame.origin.y - origin.y
            minX = min(minX, x)
            maxX = max(maxX, x)
            minY = min(minY, y)
            maxY = max(maxY, y)
        }
        guard let reachable = WorldViewport(origin: Vector2(x: minX, y: minY),
            size: Vector2(x: maxX - minX + config.flightSpace.width,
                          y: maxY - minY + config.flightSpace.height)) else { return }
        let padding = config.offscreenProjectilePadding
        for i in state.enemies.indices {
            let enemy = state.enemies[i]
            if enemy.isActive && !enemy.isRemoved && enemy.velocity == Vector2(),
               !reachable.intersects(center: enemy.position, radius: enemy.collisionRadius, padding: padding) {
                state.enemies[i].isRemoved = true
                state.enemies[i].removalReason = .escaped
            }
        }
        for i in state.gifts.indices {
            let gift = state.gifts[i]
            if gift.isActive && !gift.isCollected && !gift.isExpired,
               !reachable.intersects(center: gift.position, radius: gift.collisionRadius, padding: padding) {
                state.gifts[i].isExpired = true
                state.gifts[i].isActive = false
            }
        }
        for i in state.obstacles.indices {
            let obstacle = state.obstacles[i]
            if obstacle.isActive && obstacle.velocity == Vector2(),
               !reachable.intersects(center: obstacle.position,
                    radius: hypot(obstacle.collisionBox.halfWidth, obstacle.collisionBox.halfHeight), padding: padding) {
                state.obstacles[i].isExpired = true
                state.obstacles[i].isActive = false
            }
        }
    }

    private func visibleThreatPoint(_ position: Vector2) -> Bool {
        let margin = 12.0
        return position.x >= margin && position.x <= config.flightSpace.width - margin &&
               position.y >= margin && position.y <= config.flightSpace.height - margin
    }

    private func flightPartner(of threat: FlightThreat) -> EnemyState? {
        guard let id = threat.partnerID else { return nil }
        return state.enemies.first { $0.id == id && $0.isActive && !$0.isRemoved }
    }

    private func unblockedThreatLine(_ from: Vector2, _ to: Vector2) -> Bool {
        guard let terrain = config.worldTerrain, let origin = pathCameraOrigin(at: state.routeProgress) else { return false }
        return terrain.firstContact(from: Vector2(x: from.x + origin.x, y: from.y + origin.y),
            to: Vector2(x: to.x + origin.x, y: to.y + origin.y), radius: 5) == nil
    }

    public var flightThreatCues: [FlightThreatCue] {
        state.enemies.compactMap { enemy in
            guard enemy.isActive, !enemy.isRemoved, let threat = enemy.flightThreat,
                  threat.phase != .recovery, visibleThreatPoint(enemy.position) else { return nil }
            let start = enemy.position
            let end: Vector2
            switch threat.kind {
            case .railWisp:
                end = Vector2(x: start.x + threat.vector.x * FlightThreat.wispDistance - threat.displacement.x,
                              y: start.y + threat.vector.y * FlightThreat.wispDistance - threat.displacement.y)
            case .sluiceBloom:
                end = Vector2(x: start.x + threat.vector.x * 58, y: start.y + threat.vector.y * 58)
            case .mirrorKite:
                let shield = Vector2(x: start.x + threat.vector.x * 20, y: start.y + threat.vector.y * 20)
                return FlightThreatCue(id: enemy.id, kind: threat.kind,
                    from: Vector2(x: shield.x - threat.vector.y * 21, y: shield.y + threat.vector.x * 21),
                    to: Vector2(x: shield.x + threat.vector.y * 21, y: shield.y - threat.vector.x * 21),
                    energized: threat.isGuarding)
            case .spindleLink:
                guard let partner = flightPartner(of: threat), visibleThreatPoint(partner.position),
                      unblockedThreatLine(start, partner.position) else { return nil }
                end = partner.position
            case .spindleAnchor: return nil
            }
            return FlightThreatCue(id: enemy.id, kind: threat.kind, from: start, to: end, energized: threat.phase == .active)
        }
    }

    private mutating func advanceFlightThreats(deltaTime: TimeInterval) -> [GameEvent] {
        var events: [GameEvent] = []
        for index in state.enemies.indices {
            let enemy = state.enemies[index]
            guard enemy.isActive, !enemy.isRemoved, var threat = enemy.flightThreat else { continue }
            let oldOffset = threat.displacement
            let anchor = Vector2(x: enemy.position.x - oldOffset.x, y: enemy.position.y - oldOffset.y)
            var visible = visibleThreatPoint(anchor) && unblockedThreatLine(anchor, anchor)
            if threat.kind == .spindleLink {
                if let partner = flightPartner(of: threat) {
                    visible = visible && visibleThreatPoint(partner.position) && unblockedThreatLine(anchor, partner.position)
                } else {
                    visible = false
                }
            }
            if threat.kind == .railWisp {
                let end = Vector2(x: anchor.x + threat.vector.x * FlightThreat.wispDistance,
                                  y: anchor.y + threat.vector.y * FlightThreat.wispDistance)
                visible = visible && visibleThreatPoint(end) && unblockedThreatLine(anchor, end)
            }
            let commit = threat.advance(deltaTime, visible: visible)
            state.enemies[index].flightThreat = threat
            let offset = threat.displacement
            state.enemies[index].position = Vector2(x: anchor.x + offset.x, y: anchor.y + offset.y)
            guard commit, threat.kind == .sluiceBloom else { continue }
            let axis = threat.vector
            let speed = config.enemyBulletSpeed * 0.78
            for spread in [-0.39, 0, 0.39] {
                let velocity = Vector2(x: (axis.x - axis.y * spread) * speed,
                                       y: (axis.y + axis.x * spread) * speed)
                state.projectiles.append(ProjectileState(id: state.nextProjectileID, owner: .enemy,
                    position: anchor, velocity: velocity, collisionRadius: 5))
                state.nextProjectileID += 1
            }
            events.append(.enemyFired(enemyID: enemy.id))
        }
        return events
    }

    private mutating func resolveFlightLinks() -> [GameEvent] {
        let active = Set(state.enemies.compactMap { $0.flightThreat?.kind == .spindleLink ? $0.id : nil })
        guard !active.isEmpty, flightThreatCues.contains(where: {
            active.contains($0.id) && $0.energized &&
                $0.reaches(state.player.position, radius: config.playerCollisionRadius)
        }) else { return [] }
        return applyDamage(from: .pulseGate)
    }

    private mutating func fireEnemies(deltaTime: TimeInterval) -> [GameEvent] {
        var events: [GameEvent] = []

        for index in state.enemies.indices where state.enemies[index].isActive && !state.enemies[index].isRemoved {
            if !config.encounterStarts.isEmpty || usesWorldPath {
                let position = state.enemies[index].position
                guard position.x >= 0, position.x <= config.flightSpace.width, position.y >= 0, position.y <= config.flightSpace.height else { continue }
            }
            // An enemy cannot spawn a projectile from solid or unknown terrain.
            if let terrain = config.worldTerrain, let path = config.routePath {
                guard let frame = path.frame(at: state.routeProgress) else { continue }
                let local = state.enemies[index].position
                let world = Vector2(x: frame.origin.x + local.x, y: frame.origin.y + local.y)
                guard world.x.isFinite, world.y.isFinite, !terrain.contains(world),
                      terrain.firstContact(from: world, to: world, radius: 5) == nil else { continue }
            }
            if let cave = config.caveProfile {
                let p = state.enemies[index].position
                let world = worldPosition(p, at: state.routeProgress)
                guard let opening = cave.opening(at: world.x),
                      world.y > opening.floor, world.y < opening.ceiling,
                      cave.firstContact(from: world, to: world, radius: 5) == nil else { continue }
            }
            guard let fireInterval = state.enemies[index].fireInterval, fireInterval > 0 else { continue }
            state.enemies[index].fireCooldownRemaining -= deltaTime
            guard state.enemies[index].fireCooldownRemaining <= 0 else { continue }

            state.enemies[index].fireCooldownRemaining = fireInterval
            let projectile = makeEnemyProjectile(from: state.enemies[index])
            state.projectiles.append(projectile)
            if state.enemies[index].relayRole == .shaftAmbusher {
                var second = projectile
                second.id = state.nextProjectileID
                state.nextProjectileID += 1
                second.velocity.y += config.enemyBulletSpeed * 0.22
                state.projectiles.append(second)
            }
            events.append(.enemyFired(enemyID: state.enemies[index].id))
        }

        return events
    }

    private mutating func makeEnemyProjectile(from enemy: EnemyState) -> ProjectileState {
        let velocity: Vector2
        switch enemy.kind {
        case .drifter:
            let dx = state.player.position.x - enemy.position.x
            let dy = state.player.position.y - enemy.position.y
            let length = Swift.max(1, sqrt(dx * dx + dy * dy))
            velocity = Vector2(x: dx / length * config.enemyBulletSpeed, y: dy / length * config.enemyBulletSpeed)
        case .needler:
            velocity = Vector2(x: -config.enemyBulletSpeed, y: 0)
        case .sentry:
            velocity = Vector2(x: -config.enemyBulletSpeed * 1.15, y: 0)
        }

        let projectile = ProjectileState(
            id: state.nextProjectileID,
            owner: .enemy,
            position: enemy.position,
            velocity: velocity,
            collisionRadius: 5
        )
        state.nextProjectileID += 1
        return projectile
    }

    private mutating func fireIfReady(direction: FireDirection) -> [GameEvent] {
        guard state.fireCooldownRemaining <= 0 else { return [] }

        let projectiles = makePlayerProjectiles(direction: direction)
        state.projectiles.append(contentsOf: projectiles)
        state.fireCooldownRemaining = currentFireCooldown
        return [.playerFired(projectileCount: projectiles.count)]
    }

    private var currentFireCooldown: TimeInterval {
        state.player.activePower?.kind == .rapid ? config.rapidFireCooldown : config.baseFireCooldown
    }

    private mutating func makePlayerProjectiles(direction: FireDirection) -> [ProjectileState] {
        let axis = direction.vector
        let origin = Vector2(x: state.player.position.x + axis.x * 24,
                             y: state.player.position.y + axis.y * 24)
        let velocities = direction.projectileVelocities(
            speed: config.bulletSpeed, spread: state.player.activePower?.kind == .spread)

        return velocities.map { velocity in
            let projectile = ProjectileState(
                id: state.nextProjectileID,
                owner: .player,
                position: origin,
                velocity: velocity
            )
            state.nextProjectileID += 1
            return projectile
        }
    }

    private mutating func advanceProjectiles(deltaTime: TimeInterval) {
        for index in state.projectiles.indices {
            state.projectiles[index].position.x += state.projectiles[index].velocity.x * deltaTime
            state.projectiles[index].position.y += state.projectiles[index].velocity.y * deltaTime
        }

        if config.caveProfile == nil && !usesWorldPath { cullProjectiles() }
    }

    private mutating func cullProjectiles() {
        if usesWorldPath, let viewport = WorldViewport(origin: Vector2(), size: config.flightSpace.size) {
            let padding = config.offscreenProjectilePadding
            state.projectiles.removeAll {
                !viewport.intersects(center: $0.position, radius: $0.collisionRadius, padding: padding)
            }
            return
        }
        let maxVisibleX = config.playableBounds.maxX + config.offscreenProjectilePadding
        let minVisibleX = config.playableBounds.minX - config.offscreenProjectilePadding
        let maxVisibleY = config.playableBounds.maxY + config.offscreenProjectilePadding
        let minVisibleY = config.playableBounds.minY - config.offscreenProjectilePadding

        state.projectiles.removeAll { projectile in
            projectile.position.x < minVisibleX ||
            projectile.position.x > maxVisibleX ||
            projectile.position.y < minVisibleY ||
            projectile.position.y > maxVisibleY
        }
    }

    private mutating func resolveCollisions(deltaTime: TimeInterval, previousPlayer: Vector2, previousEnemies: [Vector2], previousProgress: Double, firstNewProjectileID: Int, previouslyActiveEnemies: [Bool]) -> [GameEvent] {
        guard state.runState == .playing else { return [] }

        var events: [GameEvent] = []
        if config.caveProfile != nil || usesWorldPath {
            events.append(contentsOf: resolveTerrainProjectiles(deltaTime: deltaTime, previousPlayer: previousPlayer,
                previousEnemies: previousEnemies, previousProgress: previousProgress, firstNewProjectileID: firstNewProjectileID,
                previouslyActiveEnemies: previouslyActiveEnemies))
        } else {
            events.append(contentsOf: resolvePlayerProjectileHits(deltaTime: deltaTime, previousEnemies: previousEnemies, firstNewProjectileID: firstNewProjectileID))
            guard state.runState == .playing else { return events }
            events.append(contentsOf: resolveEnemyProjectileHits(deltaTime: deltaTime, previousPlayer: previousPlayer, firstNewProjectileID: firstNewProjectileID))
        }
        guard state.runState == .playing else { return events }
        events.append(contentsOf: resolveEnemyBodyHits(previousPlayer: previousPlayer, previousEnemies: previousEnemies))
        guard state.runState == .playing else { return events }
        events.append(contentsOf: resolveGiftPickups())
        guard state.runState == .playing else { return events }
        events.append(contentsOf: resolveObstacleHits())
        return events
    }

    /// Terrain-enabled projectiles resolve earliest physical contact; terrain
    /// wins ties. Legacy hit ordering is retained for configurations without caves.
    private mutating func resolveTerrainProjectiles(deltaTime: TimeInterval, previousPlayer: Vector2,
            previousEnemies: [Vector2], previousProgress: Double, firstNewProjectileID: Int,
            previouslyActiveEnemies: [Bool]) -> [GameEvent] {
        let camera = pathCameraOrigin(at: state.routeProgress)
        let priorCamera = pathCameraOrigin(at: previousProgress)
        let cave = config.caveProfile
        let terrain = camera == nil ? nil : config.worldTerrain
        func previousInCurrentViewport(_ local: Vector2) -> Vector2 {
            guard let camera, let priorCamera else { return local }
            return Vector2(x: local.x + priorCamera.x - camera.x,
                           y: local.y + priorCamera.y - camera.y)
        }
        var events: [GameEvent] = []
        var removed = Set<Int>()
        for projectile in state.projectiles where !removed.contains(projectile.id) {
            let isNew = projectile.id >= firstNewProjectileID
            let start = Vector2(x: projectile.position.x - projectile.velocity.x * deltaTime,
                                y: projectile.position.y - projectile.velocity.y * deltaTime)
            let wall: Double?
            if let terrain, let camera {
                // Existing shots were rebased before this tick's velocity was applied.
                // Both endpoints now use the current viewport's world origin.
                let worldStart = Vector2(x: start.x + camera.x, y: start.y + camera.y)
                let worldEnd = Vector2(x: projectile.position.x + camera.x, y: projectile.position.y + camera.y)
                wall = terrain.firstContact(from: worldStart, to: worldEnd, radius: projectile.collisionRadius)?.fraction
            } else if let cave {
                let worldStart = worldPosition(start, at: isNew ? state.routeProgress : previousProgress)
                let worldEnd = worldPosition(projectile.position, at: state.routeProgress)
                guard cave.containsPoint(worldStart) else {
                    removed.insert(projectile.id)
                    continue
                }
                wall = cave.firstContact(from: worldStart, to: worldEnd, radius: projectile.collisionRadius)?.fraction
            } else {
                wall = nil
            }
            var earliest: Double?
            var enemyIndex: Int?
            if projectile.owner == .player {
                for index in state.enemies.indices where state.enemies[index].isActive && !state.enemies[index].isRemoved {
                    let enemy = state.enemies[index]
                    let justSpawned = terrain != nil && !previouslyActiveEnemies[index]
                    let before = isNew || justSpawned ? enemy.position : previousInCurrentViewport(previousEnemies[index])
                    if let hit = Self.sweptHitFraction(from: start, to: projectile.position,
                            targetFrom: before, targetTo: enemy.position,
                            radius: projectile.collisionRadius + enemy.collisionRadius),
                       earliest == nil || hit < earliest! {
                        earliest = hit
                        enemyIndex = index
                    }
                }
            } else {
                earliest = Self.sweptHitFraction(from: start, to: projectile.position,
                    targetFrom: isNew ? state.player.position : previousInCurrentViewport(previousPlayer), targetTo: state.player.position,
                    radius: projectile.collisionRadius + config.playerCollisionRadius)
            }
            if projectile.owner == .player, let warden = relayWarden, warden.phase != .defeated,
               let core = Self.sweptHitFraction(from: start, to: projectile.position,
                   targetFrom: config.relayArenaStyle.core, targetTo: config.relayArenaStyle.core,
                   radius: projectile.collisionRadius + RelayWardenArena.coreRadius),
               (wall == nil || core < wall!), (earliest == nil || core < earliest!) {
                removed.insert(projectile.id)
                if relayWarden?.hit() == [.blocked] && config.relayArenaStyle == .crown { events.append(.enemyGuarded) }
                if relayWarden?.phase == .defeated {
                    for shot in state.projectiles where shot.owner == .enemy { removed.insert(shot.id) }
                    awardEnemy(encounter: nil)
                }
                continue
            }
            if let wall = wall, earliest == nil || wall <= earliest! {
                removed.insert(projectile.id)
            } else if earliest != nil {
                removed.insert(projectile.id)
                if let index = enemyIndex {
                    if state.enemies[index].relayRole == .screenCarrier,
                       Self.relayShieldIsActive(at: state.elapsedTime),
                       projectile.velocity.x > abs(projectile.velocity.y) { continue }
                    if state.enemies[index].flightThreat?.blocks(projectile.velocity) == true {
                        events.append(.enemyGuarded)
                        continue
                    }
                    state.enemies[index].hp -= projectile.damage
                    if state.enemies[index].hp <= 0 {
                        state.enemies[index].isRemoved = true
                        state.enemies[index].removalReason = .defeated
                        awardEnemy(encounter: encounterIndex(at: state.enemies[index].spawnProgress))
                        events.append(.enemyRemoved(score: state.score))
                    }
                } else if projectile.owner == .enemy {
                    events.append(contentsOf: applyDamage(from: .enemyBullet))
                    if state.runState != .playing { break }
                }
            }
        }
        state.projectiles.removeAll { removed.contains($0.id) }
        return events
    }

    public static func relayShieldIsActive(at time: TimeInterval) -> Bool {
        time.truncatingRemainder(dividingBy: 2.5) < 1.1
    }

    private static func sweptHitFraction(from start: Vector2, to end: Vector2,
            targetFrom targetStart: Vector2, targetTo targetEnd: Vector2, radius: Double) -> Double? {
        let x = start.x - targetStart.x, y = start.y - targetStart.y
        let vx = end.x - start.x - (targetEnd.x - targetStart.x)
        let vy = end.y - start.y - (targetEnd.y - targetStart.y)
        let c = x * x + y * y - radius * radius
        if c <= 0 { return 0 }
        let a = vx * vx + vy * vy
        guard a > 0, a.isFinite else { return nil }
        let b = x * vx + y * vy
        let discriminant = b * b - a * c
        guard discriminant.isFinite, discriminant >= 0 else { return nil }
        let t = (-b - sqrt(discriminant)) / a
        return t >= 0 && t <= 1 ? t : nil
    }

    private mutating func resolvePlayerProjectileHits(deltaTime: TimeInterval, previousEnemies: [Vector2], firstNewProjectileID: Int) -> [GameEvent] {
        var events: [GameEvent] = []
        var projectileIDsToRemove = Set<Int>()

        for projectile in state.projectiles where projectile.owner == .player {
            guard let enemyIndex = state.enemies.indices.first(where: { index in
                let enemy = state.enemies[index]
                guard enemy.isActive, !enemy.isRemoved else { return false }
                return projectileHit(projectile, target: enemy.position,
                    previousTarget: projectile.id >= firstNewProjectileID ? enemy.position : previousEnemies[index], radius: enemy.collisionRadius,
                    deltaTime: deltaTime)
            }) else { continue }

            projectileIDsToRemove.insert(projectile.id)
            state.enemies[enemyIndex].hp -= projectile.damage
            if state.enemies[enemyIndex].hp <= 0 {
                state.enemies[enemyIndex].isRemoved = true
                state.enemies[enemyIndex].removalReason = .defeated
                awardEnemy(encounter: encounterIndex(at: state.enemies[enemyIndex].spawnProgress))
                events.append(.enemyRemoved(score: state.score))
            }
        }

        if !projectileIDsToRemove.isEmpty {
            state.projectiles.removeAll { projectileIDsToRemove.contains($0.id) }
        }

        return events
    }

    private mutating func resolveEnemyProjectileHits(deltaTime: TimeInterval, previousPlayer: Vector2, firstNewProjectileID: Int) -> [GameEvent] {
        var events: [GameEvent] = []
        var projectileIDsToRemove = Set<Int>()

        for projectile in state.projectiles where projectile.owner == .enemy {
            let hitPlayer = projectileHit(projectile, target: state.player.position, previousTarget: projectile.id >= firstNewProjectileID ? state.player.position : previousPlayer, radius: config.playerCollisionRadius, deltaTime: deltaTime)
            guard hitPlayer else { continue }
            projectileIDsToRemove.insert(projectile.id)
            events.append(contentsOf: applyDamage(from: .enemyBullet))
            if state.runState != .playing { break }
        }

        if !projectileIDsToRemove.isEmpty {
            state.projectiles.removeAll { projectileIDsToRemove.contains($0.id) }
        }

        return events
    }

    private mutating func resolveEnemyBodyHits(previousPlayer: Vector2, previousEnemies: [Vector2]) -> [GameEvent] {
        var events: [GameEvent] = []

        for index in state.enemies.indices where state.enemies[index].isActive && !state.enemies[index].isRemoved {
            let enemy = state.enemies[index]
            if let cave = config.caveProfile {
                let p = worldPosition(state.player.position, at: state.routeProgress)
                let e = worldPosition(enemy.position, at: state.routeProgress)
                // Solid terrain occludes body contact as well as projectiles.
                guard cave.containsPoint(e), cave.firstContact(from: p, to: e, radius: 0) == nil else { continue }
            }
            if let terrain = config.worldTerrain, let origin = pathCameraOrigin(at: state.routeProgress) {
                let p = Vector2(x: origin.x + state.player.position.x, y: origin.y + state.player.position.y)
                let e = Vector2(x: origin.x + enemy.position.x, y: origin.y + enemy.position.y)
                guard !terrain.contains(e), terrain.firstContact(from: p, to: e, radius: 0) == nil else { continue }
            }
            let radius = enemy.collisionRadius + config.playerCollisionRadius
            let hitPlayer = config.encounterStarts.isEmpty
                ? enemy.position.distanceSquared(to: state.player.position) <= radius * radius
                : Vector2.sweptCircleHit(from: previousEnemies[index], to: enemy.position,
                    targetFrom: previousPlayer, targetTo: state.player.position, radius: radius)
            guard hitPlayer else { continue }
            state.enemies[index].isRemoved = true
            state.enemies[index].removalReason = .collision
            events.append(contentsOf: applyDamage(from: .enemyCollision))
            if state.runState != .playing { break }
        }

        return events
    }

    private func projectileHit(_ projectile: ProjectileState, target: Vector2,
                               previousTarget: Vector2, radius: Double,
                               deltaTime: TimeInterval) -> Bool {
        let combined = projectile.collisionRadius + radius
        guard !config.encounterStarts.isEmpty else {
            return projectile.position.distanceSquared(to: target) <= combined * combined
        }
        let start = Vector2(x: projectile.position.x - projectile.velocity.x * deltaTime,
                            y: projectile.position.y - projectile.velocity.y * deltaTime)
        return Vector2.sweptCircleHit(from: start, to: projectile.position,
                                     targetFrom: previousTarget, targetTo: target, radius: combined)
    }

    private mutating func resolveGiftPickups() -> [GameEvent] {
        var events: [GameEvent] = []

        for index in state.gifts.indices where state.gifts[index].isActive && !state.gifts[index].isCollected && !state.gifts[index].isExpired {
            let hitPlayer = state.gifts[index].position.distanceSquared(to: state.player.position) <= pow(state.gifts[index].collisionRadius + config.playerCollisionRadius, 2)
            guard hitPlayer else { continue }
            state.gifts[index].isCollected = true
            applyGiftEffect(state.gifts[index].kind)
            awardGift()
            events.append(.giftCollected(state.gifts[index].kind))
        }

        return events
    }

    private mutating func resolveObstacleHits() -> [GameEvent] {
        var events: [GameEvent] = []

        for obstacle in state.obstacles where obstacle.isActive {
            let hitPlayer = obstacle.collisionBox.contains(
                circleCenter: state.player.position,
                circleRadius: config.playerCollisionRadius,
                boxCenter: obstacle.position
            )
            guard hitPlayer else { continue }
            guard obstacle.isDangerous(elapsedTime: state.elapsedTime) else { continue }

            switch obstacle.kind {
            case .staticObstacle:
                events.append(contentsOf: applyDamage(from: .staticObstacle))
            case .pulseGate:
                events.append(contentsOf: applyDamage(from: .pulseGate))
            }

            if state.runState != .playing { break }
        }

        return events
    }

    private mutating func applyGiftEffect(_ gift: GiftKind) {
        switch gift {
        case .rapid:
            state.player.activePower = ActivePower(kind: .rapid, remainingTime: config.giftDuration)
        case .spread:
            state.player.activePower = ActivePower(kind: .spread, remainingTime: config.giftDuration)
        case .shield:
            state.player.shieldCharges = Swift.max(1, state.player.shieldCharges)
        }
    }
}

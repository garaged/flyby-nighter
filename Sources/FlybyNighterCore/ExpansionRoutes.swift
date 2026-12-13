import Foundation

/// SPEC-0057. All five maps use the same fixed world and upright viewport
/// as Ember Relay. Coordinates describe the ship's neutral flight line;
/// walls are joined around that line, then retained as authoritative solids.
enum ExpansionRoutes {
    private struct Map {
        let id: RouteID
        let name: String
        let summary: String
        let segments: [String]
        let waypoints: [Vector2]
        let halfWidths: [Double]
        let speed: Double
        let encounters: [Encounter]
        let islands: [WorldSolid]

        func compactConfiguration() -> GameConfig {
            let ship = Vector2(x: 160, y: 300)
            let path = try! RoutePath(points: waypoints.map { Vector2(x: $0.x - ship.x, y: $0.y - ship.y) })
            var distance: [Double] = [0]
            for (a, b) in zip(waypoints, waypoints.dropFirst()) {
                distance.append(distance.last! + hypot(b.x - a.x, b.y - a.y))
            }
            var config = GameConfig(initialPlayerPosition: ship,
                playableBounds: PlayableBounds(minX: 48, maxX: 320, minY: 48, maxY: 552),
                routeLength: path.length, routeSpeed: speed, initialContent: .empty)
            config.routePath = path
            config.worldTerrain = try! WorldTerrain(solids: ExpansionRoutes.walls(waypoints, halfWidths) + islands)
            if id == .nightglassCrown {
                config.relayWardenProgress = path.length - 410
                config.relayArenaStyle = .crown
            }
            let prefix = (RouteID.allCases.firstIndex(of: id)! + 1) * 100
            for (index, encounter) in encounters.enumerated() {
                let start = distance[encounter.segment]
                let progress = start + (distance[encounter.segment + 1] - start) * encounter.fraction
                let enemyID = prefix + index * 2
                var enemy = EnemyState(id: enemyID, kind: encounter.kind == .mirrorKite ? .sentry : .drifter,
                    spawnProgress: progress, position: encounter.position, velocity: Vector2(),
                    hp: encounter.kind == .mirrorKite ? 2 : 1, collisionRadius: 14)
                enemy.flightThreat = FlightThreat(encounter.kind, facing: encounter.facing,
                    partnerID: encounter.partner == nil ? nil : enemyID + 1)
                config.initialContent.enemies.append(enemy)
                if let partner = encounter.partner {
                    var anchor = EnemyState(id: enemyID + 1, kind: .sentry, spawnProgress: progress,
                        position: partner, velocity: Vector2(), hp: 1, collisionRadius: 14)
                    anchor.flightThreat = FlightThreat(.spindleAnchor, facing: .forward)
                    config.initialContent.enemies.append(anchor)
                }
            }
            return config
        }
    }

    private struct Encounter {
        let kind: FlightThreatKind
        let segment: Int
        let fraction: Double
        let position: Vector2
        let facing: FireDirection
        let partner: Vector2?

        init(_ kind: FlightThreatKind, _ segment: Int, _ fraction: Double,
             _ x: Double, _ y: Double, _ facing: FireDirection, partner: Vector2? = nil) {
            self.kind = kind
            self.segment = segment
            self.fraction = fraction
            self.position = Vector2(x: x, y: y)
            self.facing = facing
            self.partner = partner
        }
    }

    private static let compactConfigurations = maps.mapValues { $0.compactConfiguration() }
    private static let definitions = maps.mapValues { map in
        RouteDefinition(id: map.id, displayName: map.id.numberedTitle(map.name), summary: map.summary,
            segmentNames: map.segments, config: compactConfigurations[map.id]!)
    }

    static func configuration(for id: RouteID, flightSpace: FlightSpace) -> GameConfig? {
        guard var config = compactConfigurations[id] else { return nil }
        config.flightSpace = flightSpace
        config.playableBounds.maxX += flightSpace.width - FlightSpace.compact.width
        return config
    }

    static func definition(for id: RouteID) -> RouteDefinition {
        guard let definition = definitions[id] else { preconditionFailure("Missing expansion map for \(id)") }
        return definition
    }

    // Both walls share their inner miter vertices with the next segment.
    // The extended entry and exit avoid an open seam at panoramic width.
    private static func walls(_ points: [Vector2], _ widths: [Double]) -> [WorldSolid] {
        precondition(points.count == widths.count)
        let directions = zip(points, points.dropFirst()).map { a, b -> Vector2 in
            let length = hypot(b.x - a.x, b.y - a.y)
            return Vector2(x: (b.x - a.x) / length, y: (b.y - a.y) / length)
        }
        let normals = directions.map { Vector2(x: -$0.y, y: $0.x) }
        var extended = points
        // An eastbound entry only needs a small rear pad. A long pad here
        // can become a phantom wall when a later leg returns to the west.
        // A westbound entry must cover the extra positive-X viewport area.
        let entryPad = directions[0].x < 0 ? 1_700.0 : 300.0
        extended[0].x -= directions[0].x * entryPad
        extended[0].y -= directions[0].y * entryPad
        let tail = points.count - 1
        extended[tail].x += directions[tail - 1].x * 1_700
        extended[tail].y += directions[tail - 1].y * 1_700
        func rail(side: Double, thickness: Double) -> [Vector2] {
            points.indices.map { i in
                let a = normals[max(0, i - 1)], b = normals[min(tail - 1, i)]
                let scale = side * (widths[i] + thickness) / (1 + a.x * b.x + a.y * b.y)
                return Vector2(x: extended[i].x + (a.x + b.x) * scale,
                               y: extended[i].y + (a.y + b.y) * scale)
            }
        }
        return [1.0, -1.0].flatMap { side in
            let edge = rail(side: side, thickness: 0), back = rail(side: side, thickness: 160)
            return (0..<tail).map { i in
                WorldSolid(vertices: [edge[i], edge[i + 1], back[i + 1], back[i]])
            }
        }
    }

    private static func points(_ values: [(Double, Double)]) -> [Vector2] {
        values.map { Vector2(x: $0.0 + 160, y: $0.1 + 300) }
    }

    private static func island(_ x: Double, _ y: Double, _ halfX: Double, _ halfY: Double) -> WorldSolid {
        WorldSolid(vertices: points([(x-halfX,y-halfY),(x+halfX,y-halfY),
            (x+halfX,y+halfY),(x-halfX,y+halfY)]))
    }

    private static let maps: [RouteID: Map] = [
        .signalQuarry: Map(id: .signalQuarry, name: "Signal Quarry",
            summary: "Cut-stone galleries and a rail sweep in the quarry shaft.",
            segments: ["Stone Apron", "Rail Lesson", "Lower Ramp", "Quarry Shaft", "Cutaway", "High Gallery", "Daylight"],
            waypoints: points([(0,0),(1180,0),(1730,550),(1730,2030),(2320,2620),(3770,2620)]),
            halfWidths: [190,186,165,174,158,176], speed: 76,
            encounters: [Encounter(.railWisp,0,0.32,300,390,.backward),
                         Encounter(.railWisp,2,0.20,70,355,.forward),
                         Encounter(.railWisp,2,0.63,277,236,.backward),
                         Encounter(.railWisp,4,0.47,255,393,.backward)],
            islands: [island(1715, 1270, 31, 105)]),
        .floodlockBasin: Map(id: .floodlockBasin, name: "Floodlock Basin",
            summary: "Descend the pump shaft, cross the fan, then take the spillway.",
            segments: ["Pump Deck", "Flood Door", "First Drop", "Overflow", "Sluice", "Spillway", "Waterline"],
            waypoints: points([(0,0),(1200,0),(1770,-570),(1770,-1970),(2310,-2510),(3930,-2510)]),
            halfWidths: [190,176,156,173,155,162], speed: 80,
            encounters: [Encounter(.sluiceBloom,0,0.35,234,230,.up),
                         Encounter(.sluiceBloom,2,0.23,113,158,.up),
                         Encounter(.sluiceBloom,2,0.66,209,160,.up),
                         Encounter(.railWisp,4,0.38,285,385,.backward)],
            islands: [island(1797,-1240,27,118)]),
        .copperSwitchback: Map(id: .copperSwitchback, name: "Copper Switchback",
            summary: "Head left through the busways, then flank a directional guard.",
            segments: ["Westbound", "Guard Lesson", "Rising Bend", "Switchback", "Return Ramp", "Busway", "Copper Exit"],
            waypoints: points([(0,0),(-1370,0),(-1870,500),(-1870,1320),(-1300,1890),(930,1890)]),
            halfWidths: [183,172,150,166,154,176], speed: 85,
            encounters: [Encounter(.mirrorKite,0,0.30,78,352,.forward),
                         Encounter(.mirrorKite,2,0.42,233,420,.down),
                         Encounter(.railWisp,2,0.44,70,347,.forward),
                         Encounter(.mirrorKite,4,0.43,252,248,.backward)],
            islands: [island(-1830,940,24,93)]),
        .prismFoundry: Map(id: .prismFoundry, name: "Prism Foundry",
            summary: "Choose an offset channel or break a charged link between machines.",
            segments: ["Kiln Door", "Link Lesson", "Downshaft", "Split Channels", "Heat Baffle", "Climb", "Casting Deck"],
            waypoints: points([(0,0),(1450,0),(1970,-520),(1970,-1900),(2490,-2420),(3550,-2420),
                (4100,-1870),(5100,-1870)]),
            halfWidths: [174,171,168,189,163,172,158,176], speed: 89,
            encounters: [Encounter(.spindleLink,0,0.30,150,352,.forward,partner: Vector2(x: 292,y: 352)),
                         Encounter(.spindleLink,2,0.40,89,224,.forward,partner: Vector2(x: 229,y: 224)),
                         Encounter(.railWisp,2,0.43,280,346,.backward),
                         Encounter(.spindleLink,4,0.31,170,237,.forward,partner: Vector2(x: 292,y: 237)),
                         Encounter(.sluiceBloom,5,0.42,246,386,.down)],
            islands: [island(1995,-1350,36,178), island(1866,-1615,26,83)]),
        .nightglassCrown: Map(id: .nightglassCrown, name: "Nightglass Crown",
            summary: "Climb, reverse and descend to the Loom's two-axis patterns.",
            segments: ["Observatory", "North Rise", "Reverse Gallery", "Dark Diagonal", "Crossing", "Loom Chamber", "Starport"],
            waypoints: points([(0,0),(1050,0),(1580,530),(1580,1470),(990,2060),(-430,2060),
                (-1010,1480),(-1010,520),(-1590,-60),(-2900,-60)]),
            halfWidths: [176,162,159,171,160,174,162,175,175,220], speed: 95,
            encounters: [Encounter(.railWisp,0,0.42,76,373,.forward),
                         Encounter(.mirrorKite,2,0.46,230,427,.down),
                         Encounter(.spindleLink,4,0.31,70,362,.forward,partner: Vector2(x: 217,y: 362)),
                         Encounter(.sluiceBloom,4,0.40,96,223,.up),
                         Encounter(.mirrorKite,5,0.29,77,349,.forward),
                         Encounter(.sluiceBloom,6,0.47,226,162,.up)],
            islands: [island(1548,1050,29,121), island(-951,850,22,132)])
    ]
}

import XCTest
import FlybyNighterCore
@testable import FlybyNighterSpriteKit

final class TerrainMaterialTests: XCTestCase {
    func testDistinctMaterialsAndBoundedWorldAlignedTiles() {
        XCTAssertEqual(TerrainMaterial(route: .neonRift), .armoredDepot)
        XCTAssertEqual(TerrainMaterial(route: .glassTide), .crystalRock)
        for space in FlightSpace.allCases {
            let columns = TerrainMaterial.columns(width: space.width)
            let rows = TerrainMaterial.rows(height: space.height)
            XCTAssertLessThanOrEqual(columns * rows, 24)
            for progress in [0.0, 45, 255.99, 256, 270, 6600, 7350] {
                let phase = TerrainMaterial.phase(progress: progress)
                XCTAssertGreaterThanOrEqual(phase, 0)
                XCTAssertLessThan(phase, TerrainMaterial.tileSize)
                XCTAssertGreaterThanOrEqual(Double(columns) * TerrainMaterial.tileSize - phase, space.width)
                XCTAssertEqual(TerrainMaterial.phase(progress: progress + TerrainMaterial.tileSize), phase, accuracy: 1e-9)
            }
            XCTAssertGreaterThanOrEqual(Double(rows) * TerrainMaterial.tileSize, space.height)
        }
        XCTAssertEqual(TerrainMaterial.phase(progress: .infinity), 0)
        XCTAssertEqual(TerrainMaterial.columns(width: .nan), 0)
    }
}

#if canImport(SpriteKit)
import SpriteKit

final class TerrainTextureTests: XCTestCase {
    func testTexturesAreDistinctCachedAndTilesRetainedAcrossScroll() throws {
        let metal = try XCTUnwrap(TerrainTextureAtlas.texture(for: .armoredDepot))
        let rock = try XCTUnwrap(TerrainTextureAtlas.texture(for: .crystalRock))
        XCTAssertFalse(metal === rock)
        XCTAssertTrue(metal === TerrainTextureAtlas.texture(for: .armoredDepot))
        let layer = TerrainMaterialLayer()
        let mask = CGPath(rect: CGRect(x: 0, y: 0, width: 1600, height: 100), transform: nil)
        layer.render(material: .armoredDepot, width: 1600, height: 600, progress: 0, path: mask)
        let original = layer.children
        XCTAssertEqual(original.count, 24)
        for i in 1...120 {
            layer.render(material: .armoredDepot, width: 1600, height: 600, progress: Double(i * 10), path: mask)
            XCTAssertEqual(layer.children.count, original.count)
            for (a,b) in zip(layer.children, original) { XCTAssertTrue(a === b) }
        }
        layer.clearMask()
        XCTAssertTrue(layer.isHidden)
    }

    func testStaticObstacleTextureDoesNotReplaceGateWarnings() throws {
        for route in RouteCatalog.all {
            let config = route.config
            let material = TerrainMaterial(route: route.id)
            for obstacle in config.initialContent.obstacles {
                let node = TerrainTextureAtlas.obstacle(obstacle, material: material)
                if obstacle.kind == .staticObstacle {
                    XCTAssertNotNil(node.fillTexture)
                } else {
                    XCTAssertNil(node.fillTexture)
                    XCTAssertNotNil(node.childNode(withName: "warning"))
                    XCTAssertNotNil(node.childNode(withName: "stripes"))
                }
            }
        }
    }
}
#endif

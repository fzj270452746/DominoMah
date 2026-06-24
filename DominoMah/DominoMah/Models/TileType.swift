import Foundation
import CoreGraphics

enum TileCategory: Int, Codable, CaseIterable {
    case number = 0
    case honor = 1
    case flower = 2
}

enum TileSuit: Int, Codable {
    case man = 0
    case pin = 1
    case sou = 2
    case wind = 3
    case dragon = 4
    case flower = 5
    case season = 6
}

struct TileType: Codable, Equatable {
    let category: TileCategory
    let suit: TileSuit
    let value: Int

    var mass: CGFloat {
        switch category {
        case .number: return 1.0
        case .honor: return 2.5
        case .flower: return 0.8
        }
    }

    var friction: CGFloat {
        switch category {
        case .number: return 0.4
        case .honor: return 0.7
        case .flower: return 0.3
        }
    }

    var restitution: CGFloat {
        switch category {
        case .number: return 0.3
        case .honor: return 0.15
        case .flower: return 0.5
        }
    }

    var isExplosive: Bool { category == .flower }
    var isHeavy: Bool { category == .honor }

    var displayName: String {
        switch (suit, value) {
        case (.man, let v): return "\(v)M"
        case (.pin, let v): return "\(v)P"
        case (.sou, let v): return "\(v)S"
        case (.wind, 1): return "East"
        case (.wind, 2): return "South"
        case (.wind, 3): return "West"
        case (.wind, 4): return "North"
        case (.dragon, 1): return "Chun"
        case (.dragon, 2): return "Hatsu"
        case (.dragon, 3): return "Haku"
        case (.flower, 1): return "Plum"
        case (.flower, 2): return "Orchid"
        case (.flower, 3): return "Bamboo"
        case (.flower, 4): return "Mum"
        case (.season, 1): return "Spring"
        case (.season, 2): return "Summer"
        case (.season, 3): return "Autumn"
        case (.season, 4): return "Winter"
        default: return "?"
        }
    }

    var chineseChar: String {
        switch (suit, value) {
        case (.man, let v): return "\(v)万"
        case (.pin, let v): return "\(v)筒"
        case (.sou, let v): return "\(v)条"
        case (.wind, 1): return "东"
        case (.wind, 2): return "南"
        case (.wind, 3): return "西"
        case (.wind, 4): return "北"
        case (.dragon, 1): return "中"
        case (.dragon, 2): return "发"
        case (.dragon, 3): return "白"
        case (.flower, 1): return "梅"
        case (.flower, 2): return "兰"
        case (.flower, 3): return "竹"
        case (.flower, 4): return "菊"
        case (.season, 1): return "春"
        case (.season, 2): return "夏"
        case (.season, 3): return "秋"
        case (.season, 4): return "冬"
        default: return "?"
        }
    }

    static let man1 = TileType(category: .number, suit: .man, value: 1)
    static let man2 = TileType(category: .number, suit: .man, value: 2)
    static let man3 = TileType(category: .number, suit: .man, value: 3)
    static let man4 = TileType(category: .number, suit: .man, value: 4)
    static let man5 = TileType(category: .number, suit: .man, value: 5)
    static let man6 = TileType(category: .number, suit: .man, value: 6)
    static let man7 = TileType(category: .number, suit: .man, value: 7)
    static let man8 = TileType(category: .number, suit: .man, value: 8)
    static let man9 = TileType(category: .number, suit: .man, value: 9)

    static let pin1 = TileType(category: .number, suit: .pin, value: 1)
    static let pin2 = TileType(category: .number, suit: .pin, value: 2)
    static let pin3 = TileType(category: .number, suit: .pin, value: 3)
    static let pin4 = TileType(category: .number, suit: .pin, value: 4)
    static let pin5 = TileType(category: .number, suit: .pin, value: 5)
    static let pin6 = TileType(category: .number, suit: .pin, value: 6)
    static let pin7 = TileType(category: .number, suit: .pin, value: 7)
    static let pin8 = TileType(category: .number, suit: .pin, value: 8)
    static let pin9 = TileType(category: .number, suit: .pin, value: 9)

    static let sou1 = TileType(category: .number, suit: .sou, value: 1)
    static let sou2 = TileType(category: .number, suit: .sou, value: 2)
    static let sou3 = TileType(category: .number, suit: .sou, value: 3)
    static let sou4 = TileType(category: .number, suit: .sou, value: 4)
    static let sou5 = TileType(category: .number, suit: .sou, value: 5)
    static let sou6 = TileType(category: .number, suit: .sou, value: 6)
    static let sou7 = TileType(category: .number, suit: .sou, value: 7)
    static let sou8 = TileType(category: .number, suit: .sou, value: 8)
    static let sou9 = TileType(category: .number, suit: .sou, value: 9)

    static let east = TileType(category: .honor, suit: .wind, value: 1)
    static let south = TileType(category: .honor, suit: .wind, value: 2)
    static let west = TileType(category: .honor, suit: .wind, value: 3)
    static let north = TileType(category: .honor, suit: .wind, value: 4)
    static let chun = TileType(category: .honor, suit: .dragon, value: 1)
    static let hatsu = TileType(category: .honor, suit: .dragon, value: 2)
    static let haku = TileType(category: .honor, suit: .dragon, value: 3)

    static let plum = TileType(category: .flower, suit: .flower, value: 1)
    static let orchid = TileType(category: .flower, suit: .flower, value: 2)
    static let bambooFlower = TileType(category: .flower, suit: .flower, value: 3)
    static let mum = TileType(category: .flower, suit: .flower, value: 4)
    static let spring = TileType(category: .flower, suit: .season, value: 1)
    static let summer = TileType(category: .flower, suit: .season, value: 2)
    static let autumn = TileType(category: .flower, suit: .season, value: 3)
    static let winter = TileType(category: .flower, suit: .season, value: 4)
}

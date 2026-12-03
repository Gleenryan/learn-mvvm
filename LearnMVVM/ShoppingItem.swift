import Foundation

struct ShoppingItem: Identifiable, Codable {
    private(set) var id = UUID()
    let name: String
    var isPurchased = false
}

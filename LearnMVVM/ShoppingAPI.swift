import Foundation

struct ShoppingAPI {
    enum Scenario: String {
        case online, offline, fail
    }

    enum RequestError: Error {
        case invalidResponse
        case httpStatus(Int)
    }

    private let itemsURL: URL

    init(itemsURL: URL? = nil) {
        let host = Bundle.main.object(forInfoDictionaryKey: "ShoppingServerHost") as? String ?? "127.0.0.1"
        self.itemsURL = itemsURL ?? URL(string: "http://\(host):8765/items")!
    }

    func request(saving item: ShoppingItem? = nil, scenario: Scenario) async throws -> [ShoppingItem] {
        let url = item.map { itemsURL.appendingPathComponent($0.id.uuidString) } ?? itemsURL
        var request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 4)
        request.setValue(scenario.rawValue, forHTTPHeaderField: "X-Shopping-Scenario")

        if let item {
            request.httpMethod = "PUT"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = try JSONEncoder().encode(item)
        }

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let response = response as? HTTPURLResponse else {
            throw RequestError.invalidResponse
        }
        guard (200..<300).contains(response.statusCode) else {
            throw RequestError.httpStatus(response.statusCode)
        }
        return try JSONDecoder().decode([ShoppingItem].self, from: data)
    }
}

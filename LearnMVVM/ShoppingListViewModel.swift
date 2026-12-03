import Foundation
import Observation

@MainActor
@Observable
final class ShoppingListViewModel {
    var itemName = ""
    var isServerOnline = true
    var failNextRequest = false

    private(set) var items: [ShoppingItem] = []
    private(set) var errorMessage: String?
    private(set) var isLoading = false
    private(set) var hasLoaded = false

    private let api: ShoppingAPI
    private var failedOperation: Operation?

    private enum Operation {
        case load
        case add(ShoppingItem)
        case update(ShoppingItem)
    }

    var canRetry: Bool { failedOperation != nil }

    init(api: ShoppingAPI = ShoppingAPI()) {
        self.api = api
    }

    func loadItems() async {
        guard !canRetry else { return }
        await run(.load)
    }

    func addItem() async {
        guard !isLoading, !canRetry else { return }
        let name = itemName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else {
            errorMessage = "Enter an item name."
            return
        }

        await run(.add(ShoppingItem(name: name)))
    }

    func togglePurchased(id: ShoppingItem.ID) async {
        guard !canRetry, var item = items.first(where: { $0.id == id }) else { return }
        item.isPurchased.toggle()
        await run(.update(item))
    }

    func retry() async {
        guard let failedOperation else { return }
        await run(failedOperation)
    }

    private func run(_ operation: Operation) async {
        guard !isLoading else { return }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        let scenario: ShoppingAPI.Scenario
        if !isServerOnline {
            scenario = .offline
        } else if failNextRequest {
            scenario = .fail
            failNextRequest = false
        } else {
            scenario = .online
        }

        do {
            switch operation {
            case .load:
                items = try await api.request(scenario: scenario)
            case .add(let item):
                items = try await api.request(saving: item, scenario: scenario)
                itemName = ""
            case .update(let item):
                items = try await api.request(saving: item, scenario: scenario)
            }
            hasLoaded = true
            failedOperation = nil
        } catch {
            failedOperation = operation
            switch error {
            case ShoppingAPI.RequestError.httpStatus(503):
                errorMessage = "The server is offline (503)."
            case ShoppingAPI.RequestError.httpStatus(let status):
                errorMessage = "Request failed (HTTP \(status))."
            case let error as URLError where error.code == .timedOut:
                errorMessage = "The server took too long to respond."
            case is URLError:
                errorMessage = "Could not connect to the local server. Check Terminal."
            default:
                errorMessage = "Could not read the server response."
            }
        }
    }
}

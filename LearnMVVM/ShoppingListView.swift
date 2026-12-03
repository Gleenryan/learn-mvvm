import SwiftUI

struct ShoppingListView: View {
    @State private var viewModel = ShoppingListViewModel()

    var body: some View {
        NavigationStack {
            List {
                Section("Server simulation") {
                    Toggle("Server online", isOn: $viewModel.isServerOnline)
                    Button(viewModel.failNextRequest ? "Next request will fail" : "Fail next request") {
                        viewModel.failNextRequest = true
                    }
                    .disabled(!viewModel.isServerOnline || viewModel.failNextRequest)
                }
                .disabled(viewModel.isLoading)

                Section("New item") {
                    TextField("Item name", text: $viewModel.itemName)
                        .submitLabel(.done)
                        .onSubmit { Task { await viewModel.addItem() } }

                    Button("Add") {
                        Task { await viewModel.addItem() }
                    }
                }
                .disabled(viewModel.isLoading || viewModel.canRetry)

                Section("Request") {
                    if viewModel.isLoading {
                        ProgressView("Waiting for the server…")
                    }
                    if let errorMessage = viewModel.errorMessage {
                        Text(errorMessage)
                            .foregroundStyle(.red)
                    }
                    if viewModel.canRetry {
                        Button("Retry") {
                            Task { await viewModel.retry() }
                        }
                        .disabled(viewModel.isLoading)
                    } else {
                        Button("Reload list") {
                            Task { await viewModel.loadItems() }
                        }
                        .disabled(viewModel.isLoading)
                    }
                }

                Section("Items") {
                    if viewModel.hasLoaded && viewModel.items.isEmpty {
                        Text("Your list is empty.")
                            .foregroundStyle(.secondary)
                    }

                    ForEach(viewModel.items) { item in
                        Button {
                            Task { await viewModel.togglePurchased(id: item.id) }
                        } label: {
                            Label(item.name, systemImage: item.isPurchased ? "checkmark.circle.fill" : "circle")
                                .strikethrough(item.isPurchased)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityValue(item.isPurchased ? "Purchased" : "Not purchased")
                    }
                }
                .disabled(viewModel.isLoading || viewModel.canRetry)
            }
            .navigationTitle("Shopping List")
            .task { await viewModel.loadItems() }
        }
    }
}

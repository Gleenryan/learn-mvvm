# Learn MVVM with a shopping list

Learn how a SwiftUI view responds to loading, success, and failure in a ViewModel. The app uses a local HTTP server for a shopping list you can add to and check off.

You need Xcode, an iPhone or simulator running iOS 17 or later, and Node.js.

## Run in the simulator

1. From the project folder, run `node postman/mocks/shopping-list/default.js`. Keep the terminal open.
2. Open `LearnMVVM.xcodeproj` in Xcode.
3. Select the **LearnMVVM** scheme and an iPhone simulator, then press **Run** (⌘R).

## Run on an iPhone

1. Connect your Mac and iPhone to the same Wi-Fi network.
2. Run `scutil --get LocalHostName` on the Mac. Add `.local` to the output.
3. Create `LearnMVVM/Local.xcconfig` with the hostname and your Xcode signing team ID. Replace the example values.

   ```text
   SHOPPING_SERVER_HOST[sdk=iphoneos*] = My-Mac.local
   DEVELOPMENT_TEAM = YOUR_TEAM_ID
   ```

4. From the project folder, run `node postman/mocks/shopping-list/default.js --lan`.
5. Select your iPhone in Xcode and press **Run** (⌘R).
6. When iOS asks for local network access, choose **Allow**. Tap **Retry** if the initial request failed while you were granting access.

## Explore the request outcomes

- **Validation.** Tap **Add** with an empty field. The app shows an error before making a request.
- **Success.** Enter **Milk** and tap **Add**. The app shows a loading indicator, then adds the item to the list. Tap the item to mark it as purchased.
- **HTTP 500.** Tap **Fail next request**, then add an item. The server rejects one request. The app keeps the name you entered. Tap **Retry** to resend the same operation.
- **HTTP 503.** Turn off **Server online** and tap **Reload list**. The server simulates an outage. Turn the switch back on, then tap **Retry**.
- **Connection failure.** Stop the server with **Control+C** and tap **Reload list**. Restart the server before tapping **Retry**. Restarting clears the server's in-memory list.

## Trace the MVVM flow

`ShoppingListView` forwards user actions to `ShoppingListViewModel`. The ViewModel tracks loading, errors, and the operation to retry. `ShoppingAPI` sends the HTTP request, and the ViewModel updates the list of `ShoppingItem` values from the server response. SwiftUI observes those changes and updates the display.

A retry reuses the original item ID, so resending an add operation does not create a duplicate.

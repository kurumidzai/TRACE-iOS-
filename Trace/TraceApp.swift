import SwiftUI

@main
struct TraceApp: App {
    @StateObject private var store = PinStore()
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .preferredColorScheme(.dark)
        }
    }
}

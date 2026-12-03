// iPhone and iPad: five tabs (Today, Live, Health, More, Account). On iPad from iPadOS 18 the tabs become a sidebar,
// like the website's left menu.

#if os(iOS)
import SwiftUI

struct PhoneRoot: View {
    @Environment(Model.self) private var model
    // Screenshots: -tab trails (or any More item) opens that page inside More.
    @State private var tab = Demo.tab.map { MoreItem(rawValue: $0) != nil ? "more" : $0 } ?? "today"

    var body: some View {
        Group {
            if #available(iOS 18.0, *) {
                TabView(selection: $tab) {
                    Tab("Today", systemImage: "chart.xyaxis.line", value: "today") { screen("Today") { TodayContent(columns: 2) } }
                    Tab("Live", systemImage: "dot.radiowaves.left.and.right", value: "live") { screen("Live") { LiveContent() } }
                    Tab("Health", systemImage: "stethoscope", value: "health") { screen("Site Health") { HealthContent() } }
                    Tab("More", systemImage: "square.grid.2x2", value: "more") { MoreView() }
                    Tab("Account", systemImage: "person.crop.circle", value: "account") { AccountView() }
                }
                .tabViewStyle(.sidebarAdaptable)
            } else {
                TabView(selection: $tab) {
                    screen("Today") { TodayContent(columns: 2) }.tabItem { Label("Today", systemImage: "chart.xyaxis.line") }.tag("today")
                    screen("Live") { LiveContent() }.tabItem { Label("Live", systemImage: "dot.radiowaves.left.and.right") }.tag("live")
                    screen("Site Health") { HealthContent() }.tabItem { Label("Health", systemImage: "stethoscope") }.tag("health")
                    MoreView().tabItem { Label("More", systemImage: "square.grid.2x2") }.tag("more")
                    AccountView().tabItem { Label("Account", systemImage: "person.crop.circle") }.tag("account")
                }
            }
        }
        .task {
            await model.refresh()
            // The numbers refresh by themselves every 30 seconds while the app is open, as on the website.
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(30))
                await model.refresh()
            }
        }
    }

    private func screen<C: View>(_ title: String, @ViewBuilder _ content: @escaping () -> C) -> some View {
        NavigationStack {
            ScrollView {
                content().padding()
                    .frame(maxWidth: 760)
                    .frame(maxWidth: .infinity)
            }
            .refreshable { model.bumpReload(force: true); await model.refresh(); await model.loadLive(); await model.loadHealth() }
            .navigationTitle(title)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { SitePicker() } }
        }
    }
}

struct MoreView: View {
    @Environment(Model.self) private var model

    @State private var path: [MoreItem] = Demo.tab.flatMap { MoreItem(rawValue: $0) }.map { [$0] } ?? []

    var body: some View {
        NavigationStack(path: $path) {
            List {
                Section {
                    ForEach(MoreItem.allCases.filter { $0 != .earnings || model.showsEarnings }) { item in
                        NavigationLink(value: item) {
                            Label(item.title, systemImage: item.icon)
                        }
                    }
                }
                Section {
                    Link(destination: Shared.app) { Label("Open your stats on the website", systemImage: "safari") }
                } footer: {
                    Text("Adding a website, the tracking code, affiliate networks and API keys are on the website.")
                }
            }
            .navigationTitle("More")
            .navigationDestination(for: MoreItem.self) { item in
                ScrollView { item.content.padding().frame(maxWidth: 760).frame(maxWidth: .infinity) }
                    .navigationTitle(item.title)
                    .toolbar { ToolbarItem(placement: .topBarTrailing) { SitePicker() } }
            }
        }
    }
}

struct AccountView: View {
    var body: some View {
        NavigationStack {
            List { AccountSections() }
                .navigationTitle("Account")
        }
    }
}
#endif

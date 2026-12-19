import SwiftUI

enum ToolbeltTab: String, Hashable, CaseIterable {
    case settings

    var title: String { "Settings" }
    var icon: String { "gearshape" }
}

struct MainWindowView: View {
    @ObservedObject var state: ToolbeltAppState
    @State private var selectedTab: ToolbeltTab? = .settings
    @State private var columns: NavigationSplitViewVisibility = .all

    var body: some View {
        NavigationSplitView(columnVisibility: $columns) {
            List(ToolbeltTab.allCases, id: \.self, selection: $selectedTab) { tab in
                Label(tab.title, systemImage: tab.icon)
                    .tag(tab)
            }
            .listStyle(.sidebar)
            .navigationSplitViewColumnWidth(min: 144, ideal: 156, max: 200)
        } detail: {
            switch selectedTab ?? .settings {
            case .settings:
                SettingsTabView(state: state)
            }
        }
        .navigationSplitViewStyle(.balanced)
        .frame(minWidth: 640, idealWidth: 700, minHeight: 460, idealHeight: 490)
    }
}

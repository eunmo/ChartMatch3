//
//  ChartMatchApp.swift
//  ChartMatch
//
//  Created by Eunmo Yang on 2020/09/24.
//

import SwiftUI

@main
struct ChartMatchApp: App {
    @UIApplicationDelegateAdaptor private var appDelegate: AppDelegate
    
    var body: some Scene {
        WindowGroup {
            Group {
                #if DEBUG
                DemoRoot()
                #else
                ContentView()
                #endif
            }
            .tint(.red)
        }
    }
}

#if DEBUG
/// Simulator screenshots: `-demo singles|albums` opens that list and loads it.
struct DemoRoot: View {
    @StateObject private var singles = CurrentSongs(.current)
    @StateObject private var albums = CurrentAlbums()
    private var demo: String? {
        let a = ProcessInfo.processInfo.arguments
        guard let i = a.firstIndex(of: "-demo"), i + 1 < a.count else { return nil }
        return a[i + 1]
    }
    var body: some View {
        switch demo {
        case "singles":
            NavigationStack { SongListView(title: "Current Singles", canMakePlaylist: true) }
                .environmentObject(singles).onAppear { singles.refresh() }
        case "albums":
            NavigationStack { AlbumListView() }
                .environmentObject(albums).onAppear { albums.refresh() }
        default:
            ContentView()
        }
    }
}
#endif

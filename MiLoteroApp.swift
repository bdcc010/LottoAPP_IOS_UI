//
//  MiLoteroApp 2.swift
//  MiLotero
//
//  Created by Ivan Salimbene on 30/12/25.
//


//
//  MiLoteroApp.swift
//  MiLotero
//
//  Created by Ivan Salimbene on 29/12/25.
//

import SwiftUI

@main
struct MiLoteroApp: App {
    
    init() {
        // Configurar transparencias
        UIScrollView.appearance().backgroundColor = .clear
        UITableView.appearance().backgroundColor = .clear
        UITableView.appearance().separatorStyle = .none
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

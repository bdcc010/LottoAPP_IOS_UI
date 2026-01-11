//
//  ContentView 2.swift
//  MiLotero
//
//  Created by Ivan Salimbene on 30/12/25.
//


//
//  ContentView.swift
//  MiLotero
//
//  Created by Ivan Salimbene on 29/12/25.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = LotteryViewModel()
    @State private var selectedTab = 0
    
    var body: some View {
        ZStack {
            // Fondo dark blue elegante
            Color(red: 0.05, green: 0.08, blue: 0.15)
                .ignoresSafeArea()
            
            // Efecto de profundidad con círculos difuminados
            Circle()
                .fill(Color.blue.opacity(0.15))
                .frame(width: 400, height: 400)
                .blur(radius: 100)
                .offset(x: -150, y: -300)
            
            Circle()
                .fill(Color.cyan.opacity(0.1))
                .frame(width: 350, height: 350)
                .blur(radius: 80)
                .offset(x: 150, y: 400)
            
            VStack(spacing: 0) {
                // Header con glassmorphism centrado
                HStack(spacing: 6) {
                    Image(systemName: "sparkles")
                        .font(.title2)
                        .foregroundStyle(.cyan)
                    
                    Text("MiLotero")
                        .font(.title.weight(.bold))
                        .foregroundStyle(.white)
                    
                    Image(systemName: "sparkles")
                        .font(.title2)
                        .foregroundStyle(.cyan)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 60)
                .background(.ultraThinMaterial.opacity(0.5))
                
                // Contenido según tab seleccionado
                ZStack {
                    if selectedTab == 0 {
                        LotteryInputView(viewModel: viewModel)
                    } else if selectedTab == 1 {
                        PredictionsView(viewModel: viewModel)
                    } else {
                        HistoryView(viewModel: viewModel)
                    }
                }
                
                // Custom Tab Bar moderno - MÁS PEQUEÑO
                HStack(spacing: 0) {
                    TabButton(
                        icon: "number.square.fill",
                        title: "Números",
                        isSelected: selectedTab == 0
                    ) {
                        withAnimation(.spring(response: 0.3)) {
                            selectedTab = 0
                        }
                    }
                    
                    TabButton(
                        icon: "chart.bar.xaxis",
                        title: "Predicciones",
                        isSelected: selectedTab == 1
                    ) {
                        withAnimation(.spring(response: 0.3)) {
                            selectedTab = 1
                        }
                    }
                    
                    TabButton(
                        icon: "clock.arrow.circlepath",
                        title: "Historial",
                        isSelected: selectedTab == 2
                    ) {
                        withAnimation(.spring(response: 0.3)) {
                            selectedTab = 2
                        }
                    }
                }
                .frame(height: 65)
                .background(.ultraThinMaterial.opacity(0.8))
            }
        }
    }
}

struct TabButton: View {
    let icon: String
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                ZStack {
                    if isSelected {
                        Capsule()
                            .fill(.cyan.opacity(0.2))
                            .frame(width: 50, height: 30)
                    }
                    
                    Image(systemName: icon)
                        .font(.system(size: 20, weight: isSelected ? .semibold : .regular))
                        .symbolRenderingMode(.hierarchical)
                }
                
                Text(title)
                    .font(.caption2.weight(isSelected ? .semibold : .regular))
            }
            .foregroundStyle(isSelected ? .cyan : .gray)
            .frame(maxWidth: .infinity)
        }
    }
}

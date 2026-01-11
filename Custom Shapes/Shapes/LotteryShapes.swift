//
//  NumberProbabilityRing.swift
//  MiLotero
//
//  Created by Ivan Salimbene on 30/12/25.
//


//
//  LotteryShapes.swift
//  MiLotero
//
//  Created by Ivan Salimbene on 29/12/25.
//

import SwiftUI

struct NumberProbabilityRing: View {
    let progress: Double
    let number: Int
    
    var body: some View {
        ZStack {
            // Círculo de fondo
            Circle()
                .stroke(.white.opacity(0.1), lineWidth: 8)
            
            // Ring de progreso con gradiente cyan-blue
            Circle()
                .trim(from: 0, to: min(progress / 10, 1.0))
                .stroke(
                    LinearGradient(
                        colors: [.cyan, .blue],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    style: StrokeStyle(lineWidth: 8, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
            
            // Número en el centro
            Text("\(number)")
                .font(.title2.weight(.bold))
                .foregroundStyle(.white)
        }
        .frame(width: 80, height: 80)
    }
}

struct LotteryCard<Content: View>: View {
    let title: String
    let content: Content
    
    init(title: String, @ViewBuilder content: @escaping () -> Content) {
        self.title = title
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Título de la card centrado
            Text(title)
                .font(.headline.weight(.bold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, alignment: .center)
            
            // Contenido
            content
                .frame(maxWidth: .infinity)
        }
        .padding(20)
        .background {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(.white.opacity(0.05))
                .overlay {
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .strokeBorder(.white.opacity(0.1), lineWidth: 1)
                }
                .shadow(color: .black.opacity(0.3), radius: 20, x: 0, y: 10)
        }
    }
}

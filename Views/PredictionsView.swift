//
//  PredictionsView 2.swift
//  MiLotero
//
//  Created by Ivan Salimbene on 30/12/25.
//


//
//  PredictionsView.swift
//  MiLotero
//
//  Created by Ivan Salimbene on 29/12/25.
//

import SwiftUI

struct PredictionsView: View {
    @ObservedObject var viewModel: LotteryViewModel
    
    var body: some View {
        ScrollView {
            Color.clear.frame(height: 0)
            if viewModel.isLoading {
                ProgressView("Analizando...")
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 100)
            } else if let predictions = viewModel.predictions {
                VStack(spacing: 30) {
                    LotteryCard(title: "Mejores Combinaciones") {
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2)) {
                            ForEach(predictions.combinations.prefix(6), id: \.self) { combo in
                                Text(combo.map(String.init).joined(separator: " "))
                                    .font(.headline.monospaced())
                                    .multilineTextAlignment(.center)
                                    .padding()
                                    .background {
                                        Capsule()
                                            .fill(.ultraThinMaterial)
                                    }
                            }
                        }
                    }
                    
                    LotteryCard(title: "Números Top") {
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3)) {
                            ForEach(predictions.top_numbers.prefix(9)) { number in
                                VStack {
                                    NumberProbabilityRing(
                                        progress: viewModel.normalizedProbability(for: number.number),
                                        number: number.number
                                    )
                                    Text("\(number.number)")
                                        .font(.caption.weight(.bold))
                                        .foregroundStyle(.white)
                                }
                            }
                        }
                    }
                }
                .padding()
            } else {
                VStack(spacing: 20) {
                    Image(systemName: "number.circle")
                        .font(.system(size: 60))
                        .foregroundStyle(.cyan.opacity(0.6))
                    
                    Text("Introduce tus números favoritos")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(.white)
                    
                    Text("Analiza tu combinación para ver las predicciones")
                        .font(.subheadline)
                        .foregroundStyle(.gray.opacity(0.8))
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.top, 100)
                .padding(.horizontal)
            }
        }
        .scrollContentBackground(.hidden)
        .background(Color.clear)
    }
}

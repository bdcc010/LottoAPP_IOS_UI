//
//  HistoryView 2.swift
//  MiLotero
//
//  Created by Ivan Salimbene on 30/12/25.
//


//
//  HistoryView.swift
//  MiLotero
//
//  Created by Ivan Salimbene on 29/12/25.
//

import SwiftUI

struct HistoryView: View {
    @ObservedObject var viewModel: LotteryViewModel
    @State private var showDeleteAlert = false
    
    var body: some View {
        ScrollView {
            Color.clear.frame(height: 0)
            if viewModel.analysisHistory.isEmpty {
                emptyState
            } else {
                VStack(spacing: 16) {
                    ForEach(viewModel.analysisHistory) { analysis in
                        AnalysisCard(analysis: analysis)
                    }
                    
                    // Botón para borrar todo el historial
                    Button(role: .destructive) {
                        showDeleteAlert = true
                    } label: {
                        HStack {
                            Image(systemName: "trash.fill")
                            Text("Borrar Todo el Historial")
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background {
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(.red.opacity(0.1))
                        }
                        .foregroundStyle(.red)
                    }
                    .padding(.top, 8)
                }
                .padding()
            }
        }
        .scrollContentBackground(.hidden)
        .background(Color.clear)
        .alert("Borrar Historial", isPresented: $showDeleteAlert) {
            Button("Cancelar", role: .cancel) { }
            Button("Borrar", role: .destructive) {
                viewModel.clearHistory()
            }
        } message: {
            Text("¿Estás seguro de que quieres borrar todos los análisis? Esta acción no se puede deshacer.")
        }
    }
    
    private var emptyState: some View {
        VStack(spacing: 20) {
            Image(systemName: "clock.arrow.circlepath")
                .font(.system(size: 60))
                .foregroundStyle(.cyan.opacity(0.6))
            
            Text("Sin análisis previos")
                .font(.title2.weight(.semibold))
                .foregroundStyle(.white)
            
            Text("Tus combinaciones analizadas aparecerán aquí")
                .font(.subheadline)
                .foregroundStyle(.gray.opacity(0.8))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
        .padding(.top, 100)
    }
}

struct AnalysisCard: View {
    let analysis: AnalysisHistory
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(analysis.date, style: .date)
                    .font(.caption)
                    .foregroundStyle(.gray)
                
                Spacer()
                
                Text(analysis.date, style: .time)
                    .font(.caption)
                    .foregroundStyle(.gray)
            }
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Tus números")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white)
                
                HStack(spacing: 8) {
                    ForEach(analysis.numbers.filter { $0 > 0 }, id: \.self) { number in
                        Circle()
                            .fill(.cyan.opacity(0.2))
                            .frame(width: 32, height: 32)
                            .overlay {
                                Text("\(number)")
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(.cyan)
                            }
                    }
                    
                    Divider()
                        .frame(height: 32)
                    
                    Circle()
                        .fill(.orange.opacity(0.2))
                        .frame(width: 32, height: 32)
                        .overlay {
                            Text("\(analysis.reintegro)")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(.orange)
                        }
                }
            }
            
            if !analysis.topPredictions.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Top predicciones")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.white)
                    
                    HStack(spacing: 8) {
                        ForEach(analysis.topPredictions, id: \.self) { number in
                            Circle()
                                .fill(.green.opacity(0.2))
                                .frame(width: 32, height: 32)
                                .overlay {
                                    Text("\(number)")
                                        .font(.caption.weight(.bold))
                                        .foregroundStyle(.green)
                                }
                        }
                    }
                }
            }
        }
        .padding()
        .background {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(.ultraThinMaterial)
        }
    }
}

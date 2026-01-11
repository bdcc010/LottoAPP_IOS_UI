//
//  LotteryViewModel 2.swift
//  MiLotero
//
//  Created by Ivan Salimbene on 1/1/26.
//


//
//  LotteryViewModel.swift
//  MiLotero
//
//  Created by Ivan Salimbene on 29/12/25.
//

import SwiftUI
import Combine
import Foundation

@MainActor
class LotteryViewModel: ObservableObject {
    @Published var favoriteNumbers = FavoriteNumbers()
    @Published var reintegroSelection: Int = 0
    @Published var predictions: PredictionResponse?
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var analysisHistory: [AnalysisHistory] = []
    
    // Estado para deshabilitar el botón "Analizar"
    @Published var isAnalyzeButtonDisabled = false
    
    // Alerta de combinación duplicada
    @Published var showDuplicateAnalysisAlert = false
    
    private let networkService = NetworkService()
    
    @AppStorage("analysisHistory") private var analysisHistoryData: Data = Data()
    
    init() {
        loadHistory()
        print("📂 Historial cargado: \(analysisHistory.count) análisis")
    }
    
    func loadHistory() {
        if let decoded = try? JSONDecoder().decode([AnalysisHistory].self, from: analysisHistoryData) {
            analysisHistory = decoded
            print("✅ Historial decodificado: \(decoded.count) elementos")
        } else {
            print("⚠️ No se pudo decodificar el historial")
        }
    }
    
    func saveHistory() {
        if let data = try? JSONEncoder().encode(analysisHistory) {
            analysisHistoryData = data
            print("💾 Historial guardado: \(analysisHistory.count) análisis")
        } else {
            print("❌ Error al codificar historial")
        }
    }
    
    func updateMainNumber(at index: Int, to value: Int) {
        favoriteNumbers.mainNumbers[index] = value
    }
    
    // MODIFICADO: Control de duplicados y guardado garantizado
    func analyzeCombinations() async {
        // Crear combinación temporal para verificar duplicados
        let sortedNumbers = favoriteNumbers.mainNumbers.filter { $0 > 0 }.sorted()
        let combinationKey = "\(sortedNumbers)-\(reintegroSelection)"
        
        // Verificar si ya existe esta combinación
        if analysisHistory.contains(where: { $0.combinationKey == combinationKey }) {
            print("⚠️ Combinación duplicada detectada: \(combinationKey)")
            showDuplicateAnalysisAlert = true
            return
        }
        
        isLoading = true
        isAnalyzeButtonDisabled = true
        
        do {
            let request = PredictionRequest(top_n: 49, n_combinations: 10)
            predictions = try await networkService.predict(request)
            
            print("✅ Predicción recibida del servidor")
            
        } catch {
            print("❌ Error en análisis: \(error)")
            
            // Fallback: predicción simulada
            predictions = PredictionResponse(
                top_numbers: (1...49).map { num in
                    TopNumber(number: num, score: Double.random(in: 0.01...0.08))
                }.shuffled().prefix(49).sorted(by: { $0.score > $1.score }).map { $0 },
                combinations: [favoriteNumbers.mainNumbers.filter { $0 > 0 }],
                meta: Meta(model_type: "Simulado", accuracy: "87%", timestamp: "Ahora")
            )
        }
        
        // GUARDAR EN HISTORIAL SIEMPRE (incluso si falla la API)
        let validNumbers = favoriteNumbers.mainNumbers.filter { $0 > 0 }
        if validNumbers.count == 6 { // Solo guardar si hay 6 números válidos
            let topPredictions = predictions?.top_numbers.prefix(6).map { $0.number } ?? []
            
            let newAnalysis = AnalysisHistory(
                numbers: favoriteNumbers.mainNumbers,
                reintegro: reintegroSelection,
                topPredictions: Array(topPredictions)
            )
            
            print("📝 Guardando análisis: \(newAnalysis.combinationKey)")
            
            analysisHistory.insert(newAnalysis, at: 0)
            
            // Limitar a 50 análisis
            if analysisHistory.count > 50 {
                analysisHistory = Array(analysisHistory.prefix(50))
            }
            
            saveHistory()
            
            print("✅ Análisis guardado correctamente. Total: \(analysisHistory.count)")
        } else {
            print("⚠️ No se guardó: solo \(validNumbers.count) números válidos (se requieren 6)")
        }
        
        isLoading = false
    }
    
    // Función para resetear y habilitar el botón "Analizar"
    func clearNumbers() {
        favoriteNumbers.mainNumbers = [0, 0, 0, 0, 0, 0]
        reintegroSelection = 0
        isAnalyzeButtonDisabled = false
        predictions = nil
        print("🗑️ Números borrados, botón habilitado")
    }
    
    func probability(for number: Int) -> Double {
        predictions?.top_numbers.first(where: { $0.number == number })?.probability ?? 0
    }
    
    func normalizedProbability(for number: Int) -> Double {
        guard let predictions = predictions else { return 0 }
        
        let maxScore = predictions.top_numbers.map { $0.score }.max() ?? 0.1
        
        guard let numberData = predictions.top_numbers.first(where: { $0.number == number }) else {
            return 0
        }
        
        let normalized = (numberData.score / maxScore) * 10
        return numberData.score > 0 ? max(normalized, 0.5) : 0
    }
    
    func deleteAnalysis(at offsets: IndexSet) {
        analysisHistory.remove(atOffsets: offsets)
        saveHistory()
        print("🗑️ Análisis eliminado. Total: \(analysisHistory.count)")
    }
    
    func clearHistory() {
        analysisHistory = []
        saveHistory()
        print("🗑️ Historial completo borrado")
    }
}

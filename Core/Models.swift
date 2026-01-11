//
//  FavoriteNumbers.swift
//  MiLotero
//
//  Created by Ivan Salimbene on 1/1/26.
//


//
//  Models.swift
//  MiLotero
//
//  Created by Ivan Salimbene on 29/12/25.
//

import Foundation

struct FavoriteNumbers: Codable {
    var mainNumbers: [Int] = [0, 0, 0, 0, 0, 0] // ✅ CAMBIADO: 8 → 6 números
    
    var isComplete: Bool {
        mainNumbers.filter { $0 > 0 }.count == 6 // ✅ CAMBIADO: 8 → 6
    }
}

struct PredictionRequest: Codable {
    let top_n: Int
    let n_combinations: Int
}

struct PredictionResponse: Codable {
    let top_numbers: [TopNumber]
    let combinations: [[Int]]
    let meta: Meta
}

struct TopNumber: Codable, Identifiable {
    let number: Int
    let score: Double
    
    var id: Int { number }
    
    var probability: Double {
        return score / 10.0
    }
}

struct Meta: Codable {
    let model_type: String
    let accuracy: String
    let timestamp: String
}

struct AnalysisHistory: Codable, Identifiable {
    let id: UUID
    let date: Date
    let numbers: [Int]
    let reintegro: Int
    let topPredictions: [Int]
    
    init(id: UUID = UUID(), date: Date = Date(), numbers: [Int], reintegro: Int, topPredictions: [Int]) {
        self.id = id
        self.date = date
        self.numbers = numbers
        self.reintegro = reintegro
        self.topPredictions = topPredictions
    }
    
    // ✅ NUEVO: Identificador único basado en la combinación de números + reintegro
    var combinationKey: String {
        let sortedNumbers = numbers.filter { $0 > 0 }.sorted()
        return "\(sortedNumbers)-\(reintegro)"
    }
}

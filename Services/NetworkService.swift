//
//  NetworkService.swift
//  MiLotero
//
//  Created by Ivan Salimbene on 29/12/25.
//

import Foundation

@MainActor
class NetworkService {
    private let baseURL = "https://web-production-09cd3.up.railway.app/user/predict"
    
    func predict(_ request: PredictionRequest) async throws -> PredictionResponse {
        var urlRequest = URLRequest(url: URL(string: baseURL)!)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.httpBody = try JSONEncoder().encode(request)
        
        let (data, _) = try await URLSession.shared.data(for: urlRequest)
        return try JSONDecoder().decode(PredictionResponse.self, from: data)
    }
}

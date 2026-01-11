//
//  LotteryInputView 2.swift
//  MiLotero
//
//  Created by Ivan Salimbene on 1/1/26.
//


//
//  LotteryInputView.swift
//  MiLotero
//
//  Created by Ivan Salimbene on 29/12/25.
//

import SwiftUI

struct LotteryInputView: View {
    @ObservedObject var viewModel: LotteryViewModel
    @State private var numberTexts: [String] = Array(repeating: "", count: 6) // ✅ CAMBIADO: 8 → 6
    @State private var showDuplicateAlert = false
    @State private var duplicateNumber = 0
    @FocusState private var focusedField: Int?
    
    var body: some View {
        ScrollView {
            VStack(spacing: 25) {
                numbersSection
                reintegroSection
                
                VStack(spacing: 12) {
                    analyzeButton
                    clearButton
                }
            }
            .padding()
        }
        .onAppear {
            syncNumberTexts()
        }
        .alert("Número Duplicado", isPresented: $showDuplicateAlert) {
            Button("Entendido", role: .cancel) { }
        } message: {
            Text("El número \(duplicateNumber) ya está en uso. En La Primitiva todos los números deben ser diferentes.")
        }
        // ✅ NUEVO: Alerta de combinación ya analizada
        .alert("Combinación Ya Analizada", isPresented: $viewModel.showDuplicateAnalysisAlert) {
            Button("Entendido", role: .cancel) { }
        } message: {
            Text("Ya has analizado esta combinación anteriormente. Revisa tu historial.")
        }
    }
    
    private func syncNumberTexts() {
        numberTexts = viewModel.favoriteNumbers.mainNumbers.map { num in
            num == 0 ? "" : String(num)
        }
    }
    
    // MARK: - Números Favoritos
    private var numbersSection: some View {
        LotteryCard(title: "6 Números Favoritos") { // ✅ CAMBIADO: 8 → 6
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 16) { // ✅ CAMBIADO: 4 → 3 columnas
                ForEach(0..<6, id: \.self) { index in // ✅ CAMBIADO: 8 → 6
                    numberCell(at: index)
                }
            }
        }
    }
    
    private func numberCell(at index: Int) -> some View {
        let currentNumber = viewModel.favoriteNumbers.mainNumbers[index]
        let probability = viewModel.normalizedProbability(for: currentNumber)
        
        return ZStack {
            Circle()
                .fill(Color.white.opacity(0.05))
                .frame(width: 70, height: 70)
            
            if currentNumber > 0 {
                Circle()
                    .trim(from: 0, to: probability)
                    .stroke(
                        LinearGradient(
                            colors: [.cyan, .blue],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        style: StrokeStyle(lineWidth: 4, lineCap: .round)
                    )
                    .frame(width: 70, height: 70)
                    .rotationEffect(.degrees(-90))
            } else {
                Circle()
                    .stroke(.white.opacity(0.1), lineWidth: 4)
                    .frame(width: 70, height: 70)
            }
            
            if numberTexts[index].isEmpty {
                Text("Nº")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.gray.opacity(0.5))
            }
            
            TextField("", text: $numberTexts[index])
                .multilineTextAlignment(.center)
                .font(.title2.weight(.bold))
                .keyboardType(.numberPad)
                .frame(width: 60, height: 60)
                .background(Color.clear)
                .foregroundStyle(.white)
                .focused($focusedField, equals: index)
                .onChange(of: numberTexts[index]) { _, newValue in
                    handleNumberInputImmediate(newValue, at: index)
                }
                .onChange(of: focusedField) { oldValue, newValue in
                    if let oldIndex = oldValue, oldIndex == index {
                        validateFinalNumber(at: index)
                    }
                }
        }
    }
    
    private func handleNumberInputImmediate(_ text: String, at index: Int) {
        let filtered = text.filter { $0.isNumber }
        
        if filtered.isEmpty {
            numberTexts[index] = ""
            viewModel.updateMainNumber(at: index, to: 0)
            return
        }
        
        if filtered.count > 2 {
            numberTexts[index] = String(filtered.prefix(2))
            return
        }
        
        numberTexts[index] = filtered
        
        if filtered.count == 2 {
            validateFinalNumber(at: index)
        }
    }
    
    private func validateFinalNumber(at index: Int) {
        let text = numberTexts[index]
        
        guard !text.isEmpty, let number = Int(text) else {
            return
        }
        
        if number < 1 {
            numberTexts[index] = "1"
            viewModel.updateMainNumber(at: index, to: 1)
            focusedField = nil
            return
        }
        
        if number > 49 {
            numberTexts[index] = "49"
            viewModel.updateMainNumber(at: index, to: 49)
            focusedField = nil
            return
        }
        
        let existingIndices = viewModel.favoriteNumbers.mainNumbers.enumerated()
            .filter { $0.element == number && $0.offset != index }
        
        if !existingIndices.isEmpty {
            duplicateNumber = number
            showDuplicateAlert = true
            
            let previousValue = viewModel.favoriteNumbers.mainNumbers[index]
            numberTexts[index] = previousValue == 0 ? "" : String(previousValue)
            focusedField = nil
            return
        }
        
        viewModel.updateMainNumber(at: index, to: number)
        focusedField = nil
    }
    
    // MARK: - Reintegro
    private var reintegroSection: some View {
        LotteryCard(title: "Reintegro Favorito") {
            VStack(spacing: 14) {
                HStack(spacing: 14) {
                    ForEach(0..<5, id: \.self) { number in
                        CustomToggle(
                            isOn: viewModel.reintegroSelection == number,
                            number: number
                        )
                        .onTapGesture {
                            withAnimation(.spring(response: 0.3)) {
                                viewModel.reintegroSelection = number
                            }
                        }
                    }
                }
                
                HStack(spacing: 14) {
                    ForEach(5..<10, id: \.self) { number in
                        CustomToggle(
                            isOn: viewModel.reintegroSelection == number,
                            number: number
                        )
                        .onTapGesture {
                            withAnimation(.spring(response: 0.3)) {
                                viewModel.reintegroSelection = number
                            }
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Buttons
    private var analyzeButton: some View {
        Button(action: {
            focusedField = nil
            Task { await viewModel.analyzeCombinations() }
        }) {
            HStack {
                Image(systemName: "wand.and.stars")
                Text("Analizar Combinación")
            }
            .font(.headline.weight(.semibold))
            .frame(maxWidth: .infinity)
            .frame(height: 55)
            .background {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(
                        viewModel.isAnalyzeButtonDisabled // ✅ NUEVO: Cambia color cuando está deshabilitado
                            ? LinearGradient(colors: [.gray.opacity(0.3)], startPoint: .leading, endPoint: .trailing)
                            : LinearGradient(colors: [.cyan, .blue], startPoint: .leading, endPoint: .trailing)
                    )
            }
            .foregroundStyle(viewModel.isAnalyzeButtonDisabled ? .gray : .white) // ✅ NUEVO: Texto gris cuando está deshabilitado
        }
        .disabled(viewModel.isAnalyzeButtonDisabled) // ✅ NUEVO: Deshabilitar botón
    }
    
    private var clearButton: some View {
        Button(action: {
            viewModel.clearNumbers() // ✅ MODIFICADO: Usa la nueva función que habilita el botón
            numberTexts = Array(repeating: "", count: 6) // ✅ CAMBIADO: 8 → 6
            focusedField = nil
        }) {
            HStack {
                Image(systemName: "trash.fill")
                Text("Borrar Todo")
            }
            .font(.headline)
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(.red.opacity(0.15))
                    .overlay {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .strokeBorder(.red.opacity(0.3), lineWidth: 1)
                    }
            }
            .foregroundStyle(.red)
        }
    }
}

// MARK: - Custom Toggle
struct CustomToggle: View {
    let isOn: Bool
    let number: Int
    
    var body: some View {
        VStack(spacing: 6) {
            Circle()
                .fill(isOn ? 
                    LinearGradient(colors: [.cyan, .blue], startPoint: .topLeading, endPoint: .bottomTrailing) :
                    LinearGradient(colors: [.white.opacity(0.05)], startPoint: .top, endPoint: .bottom)
                )
                .frame(width: 50, height: 50)
                .overlay {
                    Text("\(number)")
                        .font(.title3.weight(.bold))
                        .foregroundStyle(isOn ? .white : .gray)
                }
                .overlay {
                    Circle()
                        .strokeBorder(.white.opacity(isOn ? 0.3 : 0.1), lineWidth: 1)
                }
            
            Text("\(Int.random(in: 5...15))%")
                .font(.caption2)
                .foregroundStyle(.gray)
        }
    }
}

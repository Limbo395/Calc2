//
//  EmissionCalculatorViewModel.swift
//  Calc2
//
//  ViewModel для калькулятора валових викидів
//

import Foundation
import SwiftUI
import Combine

/// Режим розрахунку
/// Calculation mode
enum CalculationMode: String, CaseIterable, Identifiable {
    case controlExample = "control"  // Контрольний приклад
    case variant6 = "variant6"       // Варіант №6
    case custom = "custom"           // Свій варіант
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .controlExample: return "Контрольний приклад"
        case .variant6:       return "Варіант 6"
        case .custom:         return "Свій варіант"
        }
    }
}

// MARK: - Control Example Data (Section 2.2.1)

/// Дані контрольного прикладу (розділ 2.2.1)
/// Control example data from the assignment
struct ControlExampleData {
    /// Витрата вугілля за звітний період, тонни
    /// B_coal_control = 1 096 363 т
    static let coalAmount: Double = 1_096_363
    
    /// Витрата мазуту за звітний період, тонни
    /// B_mazut_control = 70 945 т
    static let mazutAmount: Double = 70_945
    
    /// Витрата природного газу за звітний період, тис. м³
    /// V_gas_control = 84 762 тис. м³
    static let gasAmount: Double = 84_762
    
    // MARK: - Expected Results (Section 2.2.2)
    
    /// Очікуваний результат для вугілля: E_coal_control = 3366 т
    static let expectedCoalEmission: Double = 3366
    
    /// Очікуваний результат для мазуту: E_mazut_control = 1.60 т
    static let expectedMazutEmission: Double = 1.60
    
    /// Очікуваний результат для газу: E_gas_control = 0 т
    static let expectedGasEmission: Double = 0
}

// MARK: - Variant 6 Data (Table 2.4, Row 6)

/// Дані варіанту №6 (таблиця 2.4, рядок 6)
/// Variant 6 data from table 2.4
struct Variant6Data {
    /// Витрата вугілля (Донецьке газове вугілля, марка ГР)
    /// B_coal_var6 = 526 603.46 т
    static let coalAmount: Double = 526_603.46
    
    /// Витрата мазуту 40
    /// B_mazut_var6 = 140 032.85 т
    static let mazutAmount: Double = 140_032.85
    
    /// Витрата природного газу (газопровід Уренгой-Ужгород)
    /// V_gas_var6 = 158 540.08 м³
    /// Примітка: в таблиці вказано м³, але для узгодженості з контрольним прикладом
    /// використовуємо значення як є (якщо це тис. м³, результат буде відповідним)
    static let gasAmount: Double = 158_540.08
}

// MARK: - ViewModel

/// ViewModel для калькулятора валових викидів твердих частинок
@MainActor
class EmissionCalculatorViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    /// Поточний режим розрахунку
    @Published var mode: CalculationMode = .controlExample {
        didSet {
            applyModeData()
        }
    }
    
    /// Вхідні дані для вугілля
    @Published var coalInput: FuelInput
    
    /// Вхідні дані для мазуту
    @Published var mazutInput: FuelInput
    
    /// Вхідні дані для природного газу
    @Published var gasInput: FuelInput
    
    // MARK: - Text Binding Properties
    
    /// Текстове значення для витрати вугілля (для TextField)
    @Published var coalAmountText: String = ""
    
    /// Текстове значення для витрати мазуту (для TextField)
    @Published var mazutAmountText: String = ""
    
    /// Текстове значення для витрати газу (для TextField)
    @Published var gasAmountText: String = ""
    
    // MARK: - Initialization
    
    init() {
        // Ініціалізація з контрольним прикладом за замовчуванням
        self.coalInput = FuelInput(type: .coal, amount: ControlExampleData.coalAmount)
        self.mazutInput = FuelInput(type: .mazut, amount: ControlExampleData.mazutAmount)
        self.gasInput = FuelInput(type: .gas, amount: ControlExampleData.gasAmount)
        
        // Встановлення текстових значень
        updateTextFields()
    }
    
    // MARK: - Computed Properties (Results)
    
    /// Результат розрахунку для вугілля
    var coalResult: EmissionResult {
        EmissionCalculator.emission(for: coalInput)
    }
    
    /// Результат розрахунку для мазуту
    var mazutResult: EmissionResult {
        EmissionCalculator.emission(for: mazutInput)
    }
    
    /// Результат розрахунку для газу
    var gasResult: EmissionResult {
        EmissionCalculator.emission(for: gasInput)
    }
    
    /// Загальний валовий викид твердих частинок
    var totalEmission: Double {
        coalResult.emissionTonnes + mazutResult.emissionTonnes + gasResult.emissionTonnes
    }
    
    /// Усі вхідні дані як масив
    var allInputs: [FuelInput] {
        [coalInput, mazutInput, gasInput]
    }
    
    /// Усі результати як масив
    var allResults: [EmissionResult] {
        [coalResult, mazutResult, gasResult]
    }
    
    // MARK: - Mode Data Application
    
    /// Застосування даних відповідно до обраного режиму
    private func applyModeData() {
        switch mode {
        case .controlExample:
            coalInput.amount = ControlExampleData.coalAmount
            mazutInput.amount = ControlExampleData.mazutAmount
            gasInput.amount = ControlExampleData.gasAmount
            
        case .variant6:
            coalInput.amount = Variant6Data.coalAmount
            mazutInput.amount = Variant6Data.mazutAmount
            gasInput.amount = Variant6Data.gasAmount
            
        case .custom:
            // Залишаємо поточні значення без змін
            break
        }
        
        updateTextFields()
    }
    
    /// Оновлення текстових полів з числових значень
    private func updateTextFields() {
        coalAmountText = formatAmountForTextField(coalInput.amount)
        mazutAmountText = formatAmountForTextField(mazutInput.amount)
        gasAmountText = formatAmountForTextField(gasInput.amount)
    }
    
    /// Форматування числа для текстового поля
    private func formatAmountForTextField(_ value: Double) -> String {
        if value == 0 {
            return ""
        }
        // Якщо число ціле, показуємо без десяткових знаків
        if value.truncatingRemainder(dividingBy: 1) == 0 {
            return String(format: "%.0f", value)
        }
        return String(format: "%.2f", value)
    }
    
    // MARK: - Text Field Binding Updates
    
    /// Оновлення значення вугілля з текстового поля
    func updateCoalAmount() {
        coalInput.amount = parseAmount(coalAmountText)
    }
    
    /// Оновлення значення мазуту з текстового поля
    func updateMazutAmount() {
        mazutInput.amount = parseAmount(mazutAmountText)
    }
    
    /// Оновлення значення газу з текстового поля
    func updateGasAmount() {
        gasInput.amount = parseAmount(gasAmountText)
    }
    
    /// Парсинг числа з тексту
    private func parseAmount(_ text: String) -> Double {
        // Замінюємо кому на крапку для підтримки різних форматів
        let normalizedText = text.replacingOccurrences(of: ",", with: ".")
        return Double(normalizedText) ?? 0.0
    }
    
    // MARK: - Formatting Helpers
    
    /// Форматування результату до 2 знаків після коми
    func formatResult(_ value: Double) -> String {
        EmissionCalculator.format(value, decimals: 2)
    }
    
    /// Форматування великого числа з роздільником
    func formatLargeNumber(_ value: Double) -> String {
        EmissionCalculator.formatWithSeparator(value, decimals: 2)
    }
}


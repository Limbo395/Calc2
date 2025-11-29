//
//  EmissionCalculator.swift
//  Calc2
//
//  Калькулятор валових викидів твердих частинок
//  Calculator for gross emissions of solid particles
//
//  Формули з методичних вказівок:
//
//  1. Валовий викид забруднюючої речовини j за період P:
//     Ej = Σ_i (Eji)  [тонни]
//     де Eji - валовий викид речовини j від палива i за період P
//
//  2. Енергія від спалювання палива i:
//     Energy_i [ГДж] = B_i [т] × Qр,i [МДж/кг]
//     (1 т = 1000 кг, 1 ГДж = 1000 МДж, тому коефіцієнти скорочуються)
//
//  3. Валовий викид твердих частинок від палива i:
//     E_i [т] = kтв,i [г/ГДж] × Energy_i [ГДж] / 1 000 000
//            = kтв,i × Qр,i × B_i / 1 000 000
//
//  4. Загальний викид:
//     E_загальне = E_вугілля + E_мазут + E_газ  [т]
//

import Foundation

/// Калькулятор валових викидів (чиста логіка, без UI)
/// Pure emission calculation logic, UI-agnostic
struct EmissionCalculator {
    
    // MARK: - Single Fuel Calculation
    
    /// Розрахунок викидів для одного типу палива
    /// Calculate emissions for a single fuel input
    ///
    /// - Parameter fuel: Вхідні дані палива
    /// - Returns: Результат розрахунку викидів
    ///
    /// Формула:
    /// - Energy [ГДж] = B [т] × Qр [МДж/кг]
    /// - E [т] = kтв [г/ГДж] × Energy [ГДж] / 1 000 000
    ///
    /// Для природного газу (kтв = 0): E = 0 незалежно від об'єму споживання
    static func emission(for fuel: FuelInput) -> EmissionResult {
        // Якщо паливо не має викидів твердих частинок (газ), повертаємо 0
        guard fuel.type.hasSolidParticles else {
            return EmissionResult(
                fuelType: fuel.type,
                energyGJ: fuel.amount * fuel.lowerHeatingValue,
                emissionTonnes: 0.0
            )
        }
        
        // Розрахунок енергії: Energy [ГДж] = B [т] × Qр [МДж/кг]
        // Для газу: amount в тис. м³, тому множимо на 1000 для переведення в м³
        // Але для вугілля та мазуту amount в тоннах
        let energyGJ: Double
        if fuel.type == .gas {
            // Газ: amount в тис. м³, lowerHeatingValue в МДж/м³
            // Energy [ГДж] = amount [тис. м³] × 1000 [м³/тис. м³] × Qр [МДж/м³] / 1000 [МДж/ГДж]
            // = amount × Qр
            energyGJ = fuel.amount * fuel.lowerHeatingValue
        } else {
            // Вугілля, мазут: amount в тоннах, lowerHeatingValue в МДж/кг
            // Energy [ГДж] = B [т] × 1000 [кг/т] × Qр [МДж/кг] / 1000 [МДж/ГДж]
            // = B × Qр
            energyGJ = fuel.amount * fuel.lowerHeatingValue
        }
        
        // Розрахунок викидів: E [т] = kтв [г/ГДж] × Energy [ГДж] / 1 000 000
        let emissionTonnes = fuel.kTv * energyGJ / 1_000_000.0
        
        return EmissionResult(
            fuelType: fuel.type,
            energyGJ: energyGJ,
            emissionTonnes: emissionTonnes
        )
    }
    
    // MARK: - Total Emission Calculation
    
    /// Розрахунок загального викиду твердих частинок від всіх видів палива
    /// Calculate total solid particle emission from all fuel types
    ///
    /// Формула: E_загальне = Σ E_i = E_вугілля + E_мазут + E_газ
    ///
    /// - Parameter fuels: Масив вхідних даних для різних видів палива
    /// - Returns: Загальний викид у тоннах
    static func totalEmission(for fuels: [FuelInput]) -> Double {
        fuels.reduce(0) { total, fuel in
            total + emission(for: fuel).emissionTonnes
        }
    }
    
    // MARK: - All Results Calculation
    
    /// Розрахунок викидів для всіх видів палива
    /// Calculate emissions for all fuel types
    ///
    /// - Parameter fuels: Масив вхідних даних
    /// - Returns: Масив результатів розрахунку
    static func allEmissions(for fuels: [FuelInput]) -> [EmissionResult] {
        fuels.map { emission(for: $0) }
    }
}

// MARK: - Formatting Helpers

extension EmissionCalculator {
    /// Форматування числа до 2 знаків після коми
    /// Format number to 2 decimal places
    static func format(_ value: Double, decimals: Int = 2) -> String {
        String(format: "%.\(decimals)f", value)
    }
    
    /// Форматування великого числа з роздільником тисяч
    /// Format large number with thousands separator
    static func formatWithSeparator(_ value: Double, decimals: Int = 2) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = decimals
        formatter.maximumFractionDigits = decimals
        formatter.groupingSeparator = " "
        formatter.decimalSeparator = "."
        return formatter.string(from: NSNumber(value: value)) ?? format(value, decimals: decimals)
    }
}




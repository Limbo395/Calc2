//
//  EmissionResult.swift
//  Calc2
//
//  Результат розрахунку валових викидів
//

import Foundation

/// Результат розрахунку викидів для одного типу палива
/// Emission calculation result for a single fuel type
struct EmissionResult: Identifiable {
    let id = UUID()
    
    /// Тип палива
    let fuelType: FuelType
    
    /// Енергія, вивільнена при згорянні палива, ГДж
    /// Energy released from fuel combustion, GJ
    ///
    /// Формула: Energy [ГДж] = B [т] × Qр [МДж/кг]
    /// Пояснення: 1 т = 1000 кг, 1 ГДж = 1000 МДж, тому 1000 скорочується
    let energyGJ: Double
    
    /// Валовий викид твердих частинок, тонни
    /// Gross emission of solid particles, tonnes
    ///
    /// Формула: E [т] = kтв [г/ГДж] × Energy [ГДж] / 1 000 000
    ///        = kтв × Qр × B / 1 000 000
    let emissionTonnes: Double
}




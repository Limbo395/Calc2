//
//  FuelInput.swift
//  Calc2
//
//  Вхідні дані для розрахунку викидів від палива
//

import Foundation

/// Вхідні дані для одного типу палива
/// Input data for a single fuel type
struct FuelInput: Identifiable {
    let id = UUID()
    
    /// Тип палива
    var type: FuelType
    
    /// Витрата палива за звітний період
    /// - Для вугілля та мазуту: тонни (т)
    /// - Для природного газу: тисячі кубічних метрів (тис. м³)
    var amount: Double
    
    /// Показник емісії твердих частинок (можливість налаштування в розширеному режимі)
    /// За замовчуванням використовується константа з FuelType
    var kTv: Double
    
    /// Нижча теплота згоряння (можливість налаштування в розширеному режимі)
    /// За замовчуванням використовується константа з FuelType
    var lowerHeatingValue: Double
    
    /// Ініціалізація зі значеннями за замовчуванням з типу палива
    init(type: FuelType, amount: Double = 0) {
        self.type = type
        self.amount = amount
        self.kTv = type.kTv
        self.lowerHeatingValue = type.lowerHeatingValue
    }
    
    /// Ініціалізація з можливістю налаштування всіх параметрів
    init(type: FuelType, amount: Double, kTv: Double, lowerHeatingValue: Double) {
        self.type = type
        self.amount = amount
        self.kTv = kTv
        self.lowerHeatingValue = lowerHeatingValue
    }
}




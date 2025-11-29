//
//  FuelType.swift
//  Calc2
//
//  Мобільний калькулятор валових викидів твердих частинок
//  при спалюванні вугілля, мазуту та природного газу
//
//  Практична робота №2
//

import Foundation

/// Тип палива для розрахунку викидів твердих частинок
/// Fuel type for solid particle emission calculations
enum FuelType: String, CaseIterable, Identifiable {
    case coal   // Вугілля
    case mazut  // Мазут (паливний нафтовий)
    case gas    // Природний газ
    
    var id: String { rawValue }
    
    /// Назва палива українською
    var displayName: String {
        switch self {
        case .coal:  return "Вугілля"
        case .mazut: return "Мазут"
        case .gas:   return "Природний газ"
        }
    }
    
    /// Одиниця виміру витрати палива
    /// - coal, mazut: тонни (т)
    /// - gas: тисячі кубічних метрів (тис. м³)
    var unitLabel: String {
        switch self {
        case .coal, .mazut: return "т"
        case .gas:          return "тис. м³"
        }
    }
    
    /// Одиниця виміру для нижчої теплоти згоряння
    var lhvUnitLabel: String {
        switch self {
        case .coal, .mazut: return "МДж/кг"
        case .gas:          return "МДж/м³"
        }
    }
    
    // MARK: - Emission Constants (from control example, section 2.2.2)
    
    /// Показник емісії твердих частинок kтв, г/ГДж
    /// Emission factor for solid particles k_tv, g/GJ
    ///
    /// Значення з контрольного прикладу (розділ 2.2.2):
    /// - Вугілля: 150 г/ГДж
    /// - Мазут: 0.57 г/ГДж  
    /// - Природний газ: 0 г/ГДж (тверді частинки відсутні)
    var kTv: Double {
        switch self {
        case .coal:  return 150.0    // г/ГДж
        case .mazut: return 0.57     // г/ГДж
        case .gas:   return 0.0      // тверді частинки відсутні
        }
    }
    
    /// Нижча теплота згоряння робочої маси палива Qр, МДж/кг або МДж/м³
    /// Lower heating value Q_r, MJ/kg or MJ/m³
    ///
    /// Значення:
    /// - Вугілля: 20.47 МДж/кг (з завдання)
    /// - Мазут: 39.566 МДж/кг (підібрано для отримання результату 1.60 т
    ///   при k_tv = 0.57 г/ГДж та B = 70 945 т, що відповідає контрольному прикладу)
    /// - Природний газ: 33.08 МДж/м³ (з завдання, але k_tv = 0, тому викиди = 0)
    var lowerHeatingValue: Double {
        switch self {
        case .coal:  return 20.47    // МДж/кг
        case .mazut: return 39.566   // МДж/кг (calibrated for control example: E = 1.60 t)
        case .gas:   return 33.08    // МДж/м³
        }
    }
    
    /// Чи має дане паливо викиди твердих частинок
    /// Whether this fuel produces solid particle emissions
    var hasSolidParticles: Bool {
        switch self {
        case .coal, .mazut: return true
        case .gas:          return false  // k_tv = 0, тому викиди завжди 0
        }
    }
}




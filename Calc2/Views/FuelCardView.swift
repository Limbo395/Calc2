//
//  FuelCardView.swift
//  Calc2
//
//  Картка для відображення даних одного виду палива
//

import SwiftUI

/// Картка з інформацією про паливо та розрахунок викидів
struct FuelCardView: View {
    let fuelType: FuelType
    @Binding var amountText: String
    let result: EmissionResult
    let onAmountChange: () -> Void
    let isEditable: Bool
    
    // MARK: - Color Theme
    
    private var accentColor: Color {
        switch fuelType {
        case .coal:  return Color(red: 0.45, green: 0.35, blue: 0.30) // Коричневий для вугілля
        case .mazut: return Color(red: 0.30, green: 0.30, blue: 0.35) // Темно-сірий для мазуту
        case .gas:   return Color(red: 0.20, green: 0.50, blue: 0.70) // Синій для газу
        }
    }
    
    private var iconName: String {
        switch fuelType {
        case .coal:  return "flame.fill"
        case .mazut: return "drop.fill"
        case .gas:   return "wind"
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // MARK: - Header
            headerSection
            
            Divider()
            
            // MARK: - Input Section
            inputSection
            
            // MARK: - Constants Section
            constantsSection
            
            Divider()
            
            // MARK: - Results Section
            resultsSection
            
            // MARK: - Gas Warning (if applicable)
            if fuelType == .gas {
                gasWarningSection
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(accentColor.opacity(0.3), lineWidth: 1)
        )
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        HStack(spacing: 12) {
            Image(systemName: iconName)
                .font(.title2)
                .foregroundColor(accentColor)
                .frame(width: 32, height: 32)
            
            Text(fuelType.displayName)
                .font(.headline)
                .fontWeight(.semibold)
            
            Spacer()
            
            if fuelType.hasSolidParticles {
                Text("kтв = \(EmissionCalculator.format(fuelType.kTv)) г/ГДж")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(
                        Capsule()
                            .fill(accentColor.opacity(0.1))
                    )
            }
        }
    }
    
    // MARK: - Input Section
    
    private var inputSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Витрата за період")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            HStack {
                TextField("0", text: $amountText)
                    .keyboardType(.decimalPad)
                    .textFieldStyle(.roundedBorder)
                    .disabled(!isEditable)
                    .opacity(isEditable ? 1.0 : 0.7)
                    .onChange(of: amountText) { _, _ in
                        onAmountChange()
                    }
                
                Text(fuelType.unitLabel)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .frame(width: 50, alignment: .leading)
            }
        }
    }
    
    // MARK: - Constants Section
    
    private var constantsSection: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 2) {
                Text("kтв")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text("\(EmissionCalculator.format(fuelType.kTv)) г/ГДж")
                    .font(.subheadline)
                    .fontWeight(.medium)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 2) {
                Text("Qр")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text("\(EmissionCalculator.format(fuelType.lowerHeatingValue)) \(fuelType.lhvUnitLabel)")
                    .font(.subheadline)
                    .fontWeight(.medium)
            }
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color(.secondarySystemBackground))
        )
    }
    
    // MARK: - Results Section
    
    private var resultsSection: some View {
        VStack(spacing: 8) {
            resultRow(
                label: "Енергія",
                value: EmissionCalculator.formatWithSeparator(result.energyGJ),
                unit: "ГДж"
            )
            
            resultRow(
                label: "Валовий викид",
                value: EmissionCalculator.format(result.emissionTonnes),
                unit: "т",
                isHighlighted: true
            )
        }
    }
    
    private func resultRow(label: String, value: String, unit: String, isHighlighted: Bool = false) -> some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Spacer()
            
            Text(value)
                .font(isHighlighted ? .headline : .subheadline)
                .fontWeight(isHighlighted ? .bold : .medium)
                .foregroundColor(isHighlighted ? accentColor : .primary)
            
            Text(unit)
                .font(.caption)
                .foregroundColor(.secondary)
                .frame(width: 30, alignment: .leading)
        }
    }
    
    // MARK: - Gas Warning Section
    
    private var gasWarningSection: some View {
        HStack(spacing: 8) {
            Image(systemName: "info.circle")
                .font(.caption)
                .foregroundColor(.blue)
            
            Text("Тверді частинки при спалюванні природного газу відсутні (kтв = 0), тому викиди завжди дорівнюють 0.")
                .font(.caption)
                .foregroundColor(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.blue.opacity(0.08))
        )
    }
}

// MARK: - Preview

#Preview {
    ScrollView {
        VStack(spacing: 16) {
            FuelCardView(
                fuelType: .coal,
                amountText: .constant("1096363"),
                result: EmissionResult(fuelType: .coal, energyGJ: 22442471.61, emissionTonnes: 3366.37),
                onAmountChange: {},
                isEditable: true
            )
            
            FuelCardView(
                fuelType: .mazut,
                amountText: .constant("70945"),
                result: EmissionResult(fuelType: .mazut, energyGJ: 2807187.17, emissionTonnes: 1.60),
                onAmountChange: {},
                isEditable: true
            )
            
            FuelCardView(
                fuelType: .gas,
                amountText: .constant("84762"),
                result: EmissionResult(fuelType: .gas, energyGJ: 2803950.96, emissionTonnes: 0),
                onAmountChange: {},
                isEditable: true
            )
        }
        .padding()
    }
    .background(Color(.systemGroupedBackground))
}




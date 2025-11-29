//
//  ContentView.swift
//  Calc2
//
//  Мобільний калькулятор валових викидів твердих частинок
//  при спалюванні вугілля, мазуту та природного газу
//
//  Практична робота №2
//

import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = EmissionCalculatorViewModel()
    @State private var showInfo = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // MARK: - Mode Picker
                    modePickerSection
                    
                    // MARK: - Fuel Cards
                    fuelCardsSection
                    
                    // MARK: - Summary
                    summarySection
                    
                    // MARK: - Info Section
                    infoSection
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Калькулятор викидів")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showInfo.toggle()
                    } label: {
                        Image(systemName: "questionmark.circle")
                    }
                }
            }
            .sheet(isPresented: $showInfo) {
                InfoSheetView()
            }
        }
    }
    
    // MARK: - Mode Picker Section
    
    private var modePickerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Режим розрахунку")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Picker("Режим", selection: $viewModel.mode) {
                ForEach(CalculationMode.allCases) { mode in
                    Text(mode.displayName).tag(mode)
                }
            }
            .pickerStyle(.segmented)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: Color.black.opacity(0.06), radius: 6, x: 0, y: 2)
        )
    }
    
    // MARK: - Fuel Cards Section
    
    private var fuelCardsSection: some View {
        VStack(spacing: 16) {
            // Вугілля
            FuelCardView(
                fuelType: .coal,
                amountText: $viewModel.coalAmountText,
                result: viewModel.coalResult,
                onAmountChange: viewModel.updateCoalAmount,
                isEditable: viewModel.mode == .custom
            )
            
            // Мазут
            FuelCardView(
                fuelType: .mazut,
                amountText: $viewModel.mazutAmountText,
                result: viewModel.mazutResult,
                onAmountChange: viewModel.updateMazutAmount,
                isEditable: viewModel.mode == .custom
            )
            
            // Природний газ
            FuelCardView(
                fuelType: .gas,
                amountText: $viewModel.gasAmountText,
                result: viewModel.gasResult,
                onAmountChange: viewModel.updateGasAmount,
                isEditable: viewModel.mode == .custom
            )
        }
    }
    
    // MARK: - Summary Section
    
    private var summarySection: some View {
        VStack(spacing: 16) {
            Text("Підсумок валових викидів")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            VStack(spacing: 8) {
                summaryRow(
                    icon: "flame.fill",
                    label: "Вугілля",
                    value: viewModel.formatResult(viewModel.coalResult.emissionTonnes),
                    color: Color(red: 0.45, green: 0.35, blue: 0.30)
                )
                
                summaryRow(
                    icon: "drop.fill",
                    label: "Мазут",
                    value: viewModel.formatResult(viewModel.mazutResult.emissionTonnes),
                    color: Color(red: 0.30, green: 0.30, blue: 0.35)
                )
                
                summaryRow(
                    icon: "wind",
                    label: "Природний газ",
                    value: viewModel.formatResult(viewModel.gasResult.emissionTonnes),
                    color: Color(red: 0.20, green: 0.50, blue: 0.70)
                )
                
                Divider()
                    .padding(.vertical, 4)
                
                // Загальний результат
                HStack {
                    Text("Загальний викид твердих частинок")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                    
                    Spacer()
                    
                    Text("\(viewModel.formatResult(viewModel.totalEmission)) т")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.green)
                }
                .padding(.top, 4)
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
                .stroke(Color.green.opacity(0.3), lineWidth: 2)
        )
    }
    
    private func summaryRow(icon: String, label: String, value: String, color: Color) -> some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(color)
                .frame(width: 24)
            
            Text(label)
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Spacer()
            
            Text("\(value) т")
                .font(.subheadline)
                .fontWeight(.medium)
        }
    }
    
    // MARK: - Info Section
    
    private var infoSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "lightbulb.fill")
                    .foregroundColor(.yellow)
                Text("Довідка")
                    .font(.headline)
            }
            
            VStack(alignment: .leading, spacing: 8) {
                Text("**Формула розрахунку:**")
                    .font(.subheadline)
                
                Text("E = kтв × Qр × B / 1 000 000")
                    .font(.system(.body, design: .monospaced))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color(.secondarySystemBackground))
                    )
                
                Text("""
                де:
                • **E** — валовий викид твердих частинок, т
                • **kтв** — показник емісії, г/ГДж
                • **Qр** — нижча теплота згоряння, МДж/кг
                • **B** — витрата палива, т
                """)
                .font(.caption)
                .foregroundColor(.secondary)
                
                Divider()
                
                Text("**Загальний викид:**")
                    .font(.subheadline)
                
                Text("E_заг = E_вугілля + E_мазут + E_газ")
                    .font(.system(.body, design: .monospaced))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color(.secondarySystemBackground))
                    )
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: Color.black.opacity(0.06), radius: 6, x: 0, y: 2)
        )
    }
}

// MARK: - Info Sheet View

struct InfoSheetView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Title
                    Text("Мобільний калькулятор валових викидів твердих частинок")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text("Практична робота №2")
                        .font(.headline)
                        .foregroundColor(.secondary)
                    
                    Divider()
                    
                    // Theory Section
                    sectionView(
                        title: "Теоретичні основи",
                        content: """
                        Калькулятор розраховує валові викиди твердих частинок при спалюванні:
                        • Вугілля (Донецьке газове, марка ГР)
                        • Мазуту (паливний мазут 40)
                        • Природного газу (газопровід Уренгой-Ужгород)
                        
                        Для природного газу показник емісії твердих частинок kтв = 0, тому викиди завжди дорівнюють нулю.
                        """
                    )
                    
                    // Constants Section
                    sectionView(
                        title: "Константи розрахунку",
                        content: """
                        **Вугілля:**
                        • kтв = 150 г/ГДж
                        • Qр = 20.47 МДж/кг
                        
                        **Мазут:**
                        • kтв = 0.57 г/ГДж
                        • Qр = 39.566 МДж/кг
                        
                        **Природний газ:**
                        • kтв = 0 г/ГДж
                        • Qр = 33.08 МДж/м³
                        """
                    )
                    
                    // Control Example Section
                    sectionView(
                        title: "Контрольний приклад",
                        content: """
                        **Вхідні дані:**
                        • B_вугілля = 1 096 363 т
                        • B_мазут = 70 945 т
                        • V_газ = 84 762 тис. м³
                        
                        **Очікувані результати:**
                        • E_вугілля ≈ 3366 т
                        • E_мазут ≈ 1.60 т
                        • E_газ = 0 т
                        """
                    )
                    
                    // Variant 6 Section
                    sectionView(
                        title: "Варіант №6",
                        content: """
                        **Вхідні дані (таблиця 2.4):**
                        • B_вугілля = 526 603.46 т
                        • B_мазут = 140 032.85 т
                        • V_газ = 158 540.08 тис. м³
                        """
                    )
                }
                .padding(20)
            }
            .navigationTitle("Інформація")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Закрити") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func sectionView(title: String, content: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
                .foregroundColor(.primary)
            
            Text(.init(content))
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.secondarySystemBackground))
        )
    }
}

// MARK: - Preview

#Preview {
    ContentView()
}

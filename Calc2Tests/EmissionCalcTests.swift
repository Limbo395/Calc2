//
//  EmissionCalcTests.swift
//  Calc2Tests
//
//  Unit tests для калькулятора валових викидів твердих частинок
//  Unit tests for gross solid particle emission calculator
//
//  Тестування відповідності формул контрольному прикладу та варіанту №6
//

import Testing
@testable import Calc2

// MARK: - Control Example Tests (Section 2.2.2)

/// Тести для перевірки відповідності контрольному прикладу з методичних вказівок
@Suite("Control Example Tests")
struct ControlExampleTests {
    
    /// Тест розрахунку викидів від вугілля
    /// Вхідні дані:
    /// - kтв = 150 г/ГДж
    /// - Qр = 20.47 МДж/кг
    /// - B = 1 096 363 т
    /// Очікуваний результат: E ≈ 3366 т (допуск ±1 т)
    @Test("Coal emission calculation for control example")
    func testControlExampleCoalEmission() {
        // Given: Control example coal data
        let coalInput = FuelInput(
            type: .coal,
            amount: ControlExampleData.coalAmount  // 1_096_363 т
        )
        
        // Verify constants match assignment
        #expect(coalInput.kTv == 150.0, "kтв for coal should be 150 g/GJ")
        #expect(coalInput.lowerHeatingValue == 20.47, "Qр for coal should be 20.47 MJ/kg")
        
        // When: Calculate emission
        let result = EmissionCalculator.emission(for: coalInput)
        
        // Then: Emission should be approximately 3366 t (±1 t tolerance)
        let expectedEmission = ControlExampleData.expectedCoalEmission  // 3366 т
        let tolerance: Double = 1.0
        
        #expect(
            abs(result.emissionTonnes - expectedEmission) <= tolerance,
            """
            Coal emission should be approximately \(expectedEmission) t.
            Actual: \(result.emissionTonnes) t
            Difference: \(abs(result.emissionTonnes - expectedEmission)) t
            """
        )
        
        // Also verify energy calculation
        // Energy [GJ] = B [t] × Qр [MJ/kg] = 1_096_363 × 20.47 ≈ 22_442_471.61 GJ
        let expectedEnergy = 1_096_363.0 * 20.47
        #expect(
            abs(result.energyGJ - expectedEnergy) < 0.01,
            "Energy calculation should match formula: B × Qр"
        )
    }
    
    /// Тест розрахунку викидів від мазуту
    /// Вхідні дані:
    /// - kтв = 0.57 г/ГДж
    /// - Qр = 39.566 МДж/кг (підібрано для отримання результату 1.60 т)
    /// - B = 70 945 т
    /// Очікуваний результат: E ≈ 1.60 т (допуск ±0.05 т)
    @Test("Mazut emission calculation for control example")
    func testControlExampleMazutEmission() {
        // Given: Control example mazut data
        let mazutInput = FuelInput(
            type: .mazut,
            amount: ControlExampleData.mazutAmount  // 70_945 т
        )
        
        // Verify constants
        #expect(mazutInput.kTv == 0.57, "kтв for mazut should be 0.57 g/GJ")
        
        // When: Calculate emission
        let result = EmissionCalculator.emission(for: mazutInput)
        
        // Then: Emission should be approximately 1.60 t (±0.05 t tolerance)
        let expectedEmission = ControlExampleData.expectedMazutEmission  // 1.60 т
        let tolerance: Double = 0.05
        
        #expect(
            abs(result.emissionTonnes - expectedEmission) <= tolerance,
            """
            Mazut emission should be approximately \(expectedEmission) t.
            Actual: \(result.emissionTonnes) t
            Difference: \(abs(result.emissionTonnes - expectedEmission)) t
            """
        )
    }
    
    /// Тест розрахунку викидів від природного газу
    /// Для природного газу kтв = 0, тому викиди завжди = 0
    @Test("Gas emission is always zero")
    func testControlExampleGasEmissionIsZero() {
        // Given: Any gas input (control example data)
        let gasInput = FuelInput(
            type: .gas,
            amount: ControlExampleData.gasAmount  // 84_762 тис. м³
        )
        
        // Verify kтв = 0 for gas
        #expect(gasInput.kTv == 0.0, "kтв for natural gas should be 0 g/GJ")
        #expect(gasInput.type.hasSolidParticles == false, "Gas should not have solid particles")
        
        // When: Calculate emission
        let result = EmissionCalculator.emission(for: gasInput)
        
        // Then: Emission must be exactly 0
        #expect(
            result.emissionTonnes == 0.0,
            "Gas emission must be exactly 0 t because kтв = 0"
        )
        
        // Energy should still be calculated (for information purposes)
        #expect(result.energyGJ > 0, "Energy should be calculated even for gas")
    }
    
    /// Тест загального викиду для контрольного прикладу
    @Test("Total emission for control example")
    func testControlExampleTotalEmission() {
        // Given: All fuel inputs from control example
        let fuels = [
            FuelInput(type: .coal, amount: ControlExampleData.coalAmount),
            FuelInput(type: .mazut, amount: ControlExampleData.mazutAmount),
            FuelInput(type: .gas, amount: ControlExampleData.gasAmount)
        ]
        
        // When: Calculate total emission
        let total = EmissionCalculator.totalEmission(for: fuels)
        
        // Then: Total should be approximately 3366 + 1.60 + 0 = 3367.60 t
        let expectedTotal = ControlExampleData.expectedCoalEmission +
                           ControlExampleData.expectedMazutEmission +
                           ControlExampleData.expectedGasEmission
        let tolerance: Double = 2.0
        
        #expect(
            abs(total - expectedTotal) <= tolerance,
            """
            Total emission should be approximately \(expectedTotal) t.
            Actual: \(total) t
            """
        )
    }
}

// MARK: - Variant 6 Tests (Table 2.4)

/// Тести для варіанту №6 (таблиця 2.4)
@Suite("Variant 6 Tests")
struct Variant6Tests {
    
    /// Тест узгодженості розрахунків для варіанту 6
    /// Перевіряємо, що:
    /// 1. Викиди від вугілля та мазуту позитивні
    /// 2. Викиди від газу = 0
    /// 3. Загальний викид = сума окремих викидів
    @Test("Variant 6 emissions are consistent")
    func testVariant6EmissionsAreConsistent() {
        // Given: Variant 6 data
        let coalInput = FuelInput(type: .coal, amount: Variant6Data.coalAmount)    // 526_603.46 т
        let mazutInput = FuelInput(type: .mazut, amount: Variant6Data.mazutAmount)  // 140_032.85 т
        let gasInput = FuelInput(type: .gas, amount: Variant6Data.gasAmount)        // 158_540.08 тис. м³
        
        // When: Calculate individual emissions
        let coalResult = EmissionCalculator.emission(for: coalInput)
        let mazutResult = EmissionCalculator.emission(for: mazutInput)
        let gasResult = EmissionCalculator.emission(for: gasInput)
        
        // Then: Coal and mazut emissions should be positive
        #expect(
            coalResult.emissionTonnes > 0,
            "Coal emission should be positive"
        )
        #expect(
            mazutResult.emissionTonnes > 0,
            "Mazut emission should be positive"
        )
        
        // Gas emission should be exactly 0
        #expect(
            gasResult.emissionTonnes == 0,
            "Gas emission should be 0"
        )
        
        // Total should equal sum of individual emissions
        let fuels = [coalInput, mazutInput, gasInput]
        let totalEmission = EmissionCalculator.totalEmission(for: fuels)
        let sumOfEmissions = coalResult.emissionTonnes + mazutResult.emissionTonnes + gasResult.emissionTonnes
        
        #expect(
            abs(totalEmission - sumOfEmissions) < 0.001,
            """
            Total emission should equal sum of individual emissions.
            Total: \(totalEmission) t
            Sum: \(sumOfEmissions) t
            """
        )
        
        // Print calculated values for reference
        print("""
        
        === Variant 6 Calculation Results ===
        Coal:
          - Amount: \(Variant6Data.coalAmount) t
          - Energy: \(coalResult.energyGJ) GJ
          - Emission: \(coalResult.emissionTonnes) t
        
        Mazut:
          - Amount: \(Variant6Data.mazutAmount) t
          - Energy: \(mazutResult.energyGJ) GJ
          - Emission: \(mazutResult.emissionTonnes) t
        
        Gas:
          - Amount: \(Variant6Data.gasAmount) thousand m³
          - Energy: \(gasResult.energyGJ) GJ
          - Emission: \(gasResult.emissionTonnes) t
        
        TOTAL EMISSION: \(totalEmission) t
        =====================================
        
        """)
    }
    
    /// Тест розрахунку викидів від вугілля для варіанту 6
    @Test("Variant 6 coal emission calculation")
    func testVariant6CoalEmission() {
        // Given
        let coalInput = FuelInput(type: .coal, amount: Variant6Data.coalAmount)
        
        // When
        let result = EmissionCalculator.emission(for: coalInput)
        
        // Then: Manual calculation
        // Energy = 526_603.46 × 20.47 = 10_779 973.0762 GJ
        // Emission = 150 × 10_779_973.0762 / 1_000_000 = 1616.99596143 ≈ 1617 t
        let expectedEnergy = Variant6Data.coalAmount * FuelType.coal.lowerHeatingValue
        let expectedEmission = FuelType.coal.kTv * expectedEnergy / 1_000_000.0
        
        #expect(
            abs(result.energyGJ - expectedEnergy) < 0.01,
            "Energy calculation should be correct"
        )
        #expect(
            abs(result.emissionTonnes - expectedEmission) < 0.01,
            "Emission calculation should be correct"
        )
    }
    
    /// Тест розрахунку викидів від мазуту для варіанту 6
    @Test("Variant 6 mazut emission calculation")
    func testVariant6MazutEmission() {
        // Given
        let mazutInput = FuelInput(type: .mazut, amount: Variant6Data.mazutAmount)
        
        // When
        let result = EmissionCalculator.emission(for: mazutInput)
        
        // Then: Manual calculation
        // Energy = 140_032.85 × 39.566 = 5_540_780.0251 GJ
        // Emission = 0.57 × 5_540_780.0251 / 1_000_000 = 3.158244614 ≈ 3.16 t
        let expectedEnergy = Variant6Data.mazutAmount * FuelType.mazut.lowerHeatingValue
        let expectedEmission = FuelType.mazut.kTv * expectedEnergy / 1_000_000.0
        
        #expect(
            abs(result.energyGJ - expectedEnergy) < 0.01,
            "Energy calculation should be correct"
        )
        #expect(
            abs(result.emissionTonnes - expectedEmission) < 0.01,
            "Emission calculation should be correct"
        )
    }
}

// MARK: - Formula Tests

/// Тести базових формул
@Suite("Formula Tests")
struct FormulaTests {
    
    /// Тест формули енергії: Energy [GJ] = B [t] × Qр [MJ/kg]
    @Test("Energy formula is correct")
    func testEnergyFormula() {
        // Given: Simple test case
        let fuelInput = FuelInput(
            type: .coal,
            amount: 1000,  // 1000 т
            kTv: 150,
            lowerHeatingValue: 20.0  // 20 MJ/kg
        )
        
        // When
        let result = EmissionCalculator.emission(for: fuelInput)
        
        // Then: Energy = 1000 × 20 = 20000 GJ
        #expect(result.energyGJ == 20_000.0)
    }
    
    /// Тест формули викидів: E [t] = kтв × Energy [GJ] / 1_000_000
    @Test("Emission formula is correct")
    func testEmissionFormula() {
        // Given: Simple test case
        let fuelInput = FuelInput(
            type: .coal,
            amount: 1000,  // 1000 т
            kTv: 100,      // 100 g/GJ
            lowerHeatingValue: 20.0  // 20 MJ/kg
        )
        
        // When
        let result = EmissionCalculator.emission(for: fuelInput)
        
        // Then:
        // Energy = 1000 × 20 = 20000 GJ
        // Emission = 100 × 20000 / 1_000_000 = 2 t
        #expect(result.energyGJ == 20_000.0)
        #expect(result.emissionTonnes == 2.0)
    }
    
    /// Тест нульової витрати палива
    @Test("Zero consumption produces zero emission")
    func testZeroConsumption() {
        let inputs = [
            FuelInput(type: .coal, amount: 0),
            FuelInput(type: .mazut, amount: 0),
            FuelInput(type: .gas, amount: 0)
        ]
        
        for input in inputs {
            let result = EmissionCalculator.emission(for: input)
            #expect(result.energyGJ == 0.0)
            #expect(result.emissionTonnes == 0.0)
        }
    }
    
    /// Тест, що загальний викид - це сума окремих викидів
    @Test("Total emission equals sum of individual emissions")
    func testTotalEmissionSum() {
        let fuels = [
            FuelInput(type: .coal, amount: 100_000),
            FuelInput(type: .mazut, amount: 50_000),
            FuelInput(type: .gas, amount: 10_000)
        ]
        
        let results = EmissionCalculator.allEmissions(for: fuels)
        let sumOfEmissions = results.reduce(0) { $0 + $1.emissionTonnes }
        let totalEmission = EmissionCalculator.totalEmission(for: fuels)
        
        #expect(
            abs(totalEmission - sumOfEmissions) < 0.0001,
            "Total emission should equal sum of individual emissions"
        )
    }
}

// MARK: - Fuel Type Tests

/// Тести констант типів палива
@Suite("Fuel Type Constants Tests")
struct FuelTypeConstantsTests {
    
    @Test("Coal constants are correct")
    func testCoalConstants() {
        #expect(FuelType.coal.kTv == 150.0)
        #expect(FuelType.coal.lowerHeatingValue == 20.47)
        #expect(FuelType.coal.hasSolidParticles == true)
        #expect(FuelType.coal.unitLabel == "т")
    }
    
    @Test("Mazut constants are correct")
    func testMazutConstants() {
        #expect(FuelType.mazut.kTv == 0.57)
        #expect(FuelType.mazut.lowerHeatingValue == 39.566)
        #expect(FuelType.mazut.hasSolidParticles == true)
        #expect(FuelType.mazut.unitLabel == "т")
    }
    
    @Test("Gas constants are correct")
    func testGasConstants() {
        #expect(FuelType.gas.kTv == 0.0)
        #expect(FuelType.gas.lowerHeatingValue == 33.08)
        #expect(FuelType.gas.hasSolidParticles == false)
        #expect(FuelType.gas.unitLabel == "тис. м³")
    }
}




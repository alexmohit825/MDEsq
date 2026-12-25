import Foundation
import SwiftUI

enum StarkComplianceState: String {
    case undercompensated = "UNDERCOMPENSATED (<P25)"
    case commercialNorm = "FMV COMPLIANT (P25–P75)"
    case premiumDefensible = "PREMIUM TIER (P75–P90)"
    case starkAuditZone = "STARK AUDIT ZONE (>P90)"
}

@MainActor
final class FMVCalculatorViewModel: ObservableObject {
    private static let specKey = "mdesq_fmv_specialty_id"
    private static let baseKey = "mdesq_fmv_base_salary"
    private static let thresholdKey = "mdesq_fmv_wrvu_threshold"
    private static let projectedKey = "mdesq_fmv_wrvu_projected"
    private static let cfKey = "mdesq_fmv_conv_factor"
    private static let callDaysKey = "mdesq_fmv_call_days"
    private static let callStipendKey = "mdesq_fmv_call_stipend"

    @Published var selectedSpecialty: SpecialtyBenchmark { didSet { persist() } }
    @Published var offeredBaseSalary: Double { didSet { persist() } }
    @Published var offeredWrvuTarget: Double { didSet { persist() } }
    @Published var projectedAnnualWrvus: Double { didSet { persist() } }
    @Published var offeredConversionFactor: Double { didSet { persist() } }
    @Published var unassignedCallDaysPerMonth: Double = 6 { didSet { persist() } }
    @Published var offeredCallStipendPerShift: Double = 0 { didSet { persist() } }
    @Published var copiedToast: String? = nil

    private var isHydrating = true

    init() {
        let defaults = UserDefaults.standard
        let savedSpecID = defaults.string(forKey: Self.specKey)
        let defaultSpec = SpecialtyDatabase.allSpecialties.first(where: { $0.id == savedSpecID }) ?? SpecialtyDatabase.allSpecialties[0]

        self.selectedSpecialty = defaultSpec
        self.offeredBaseSalary = defaults.object(forKey: Self.baseKey) as? Double ?? Double(defaultSpec.compP50)
        self.offeredWrvuTarget = defaults.object(forKey: Self.thresholdKey) as? Double ?? Double(defaultSpec.wrvuP50)
        self.projectedAnnualWrvus = defaults.object(forKey: Self.projectedKey) as? Double ?? Double(defaultSpec.wrvuP50)
        self.offeredConversionFactor = defaults.object(forKey: Self.cfKey) as? Double ?? defaultSpec.conversionFactorMedian
        self.unassignedCallDaysPerMonth = defaults.object(forKey: Self.callDaysKey) as? Double ?? 6
        self.offeredCallStipendPerShift = defaults.object(forKey: Self.callStipendKey) as? Double ?? 0
        self.isHydrating = false
    }

    private func persist() {
        guard !isHydrating else { return }
        let defaults = UserDefaults.standard
        defaults.set(selectedSpecialty.id, forKey: Self.specKey)
        defaults.set(offeredBaseSalary, forKey: Self.baseKey)
        defaults.set(offeredWrvuTarget, forKey: Self.thresholdKey)
        defaults.set(projectedAnnualWrvus, forKey: Self.projectedKey)
        defaults.set(offeredConversionFactor, forKey: Self.cfKey)
        defaults.set(unassignedCallDaysPerMonth, forKey: Self.callDaysKey)
        defaults.set(offeredCallStipendPerShift, forKey: Self.callStipendKey)
    }

    func selectSpecialty(_ spec: SpecialtyBenchmark) {
        MDEsqHaptics.selection()
        isHydrating = true
        selectedSpecialty = spec
        offeredBaseSalary = Double(spec.compP50)
        offeredWrvuTarget = Double(spec.wrvuP50)
        projectedAnnualWrvus = Double(spec.wrvuP50)
        offeredConversionFactor = spec.conversionFactorMedian
        isHydrating = false
        persist()
    }

    // MARK: - Quantitative FMV, wRVU Productivity Bonus & Call Burden Metrics
    var bonusWrvus: Double {
        max(0, projectedAnnualWrvus - offeredWrvuTarget)
    }

    var annualProductivityBonus: Int {
        Int((bonusWrvus * offeredConversionFactor).rounded())
    }

    var annualCallShifts: Int {
        Int((unassignedCallDaysPerMonth * 12.0).rounded())
    }

    var annualOfferedCallComp: Int {
        Int(Double(annualCallShifts) * offeredCallStipendPerShift)
    }

    var marketAnnualCallValue: Int {
        annualCallShifts * selectedSpecialty.callStipend24hMedian
    }

    var uncompensatedCallSubsidyLoss: Int {
        max(0, marketAnnualCallValue - annualOfferedCallComp)
    }

    var totalAnnualOfferedComp: Int {
        Int(offeredBaseSalary) + annualProductivityBonus + annualOfferedCallComp
    }

    var effectiveDollarPerWrvu: Double {
        guard projectedAnnualWrvus > 0 else { return 0 }
        return Double(totalAnnualOfferedComp) / projectedAnnualWrvus
    }

    var starkP90Ceiling: Int {
        Int(selectedSpecialty.compP90)
    }

    var compPercentile: Int {
        Self.interpolatePercentile(
            value: Double(totalAnnualOfferedComp),
            p25: Double(selectedSpecialty.compP25),
            p50: Double(selectedSpecialty.compP50),
            p75: Double(selectedSpecialty.compP75),
            p90: Double(selectedSpecialty.compP90)
        )
    }

    var wrvuPercentile: Int {
        Self.interpolatePercentile(
            value: projectedAnnualWrvus,
            p25: Double(selectedSpecialty.wrvuP25),
            p50: Double(selectedSpecialty.wrvuP50),
            p75: Double(selectedSpecialty.wrvuP75),
            p90: Double(selectedSpecialty.wrvuP90)
        )
    }

    /// Positive means physician is generating higher wRVU percentile than salary percentile (underpaid for volume)
    var productivityAlignmentGap: Int {
        wrvuPercentile - compPercentile
    }

    var starkComplianceState: StarkComplianceState {
        if totalAnnualOfferedComp > starkP90Ceiling {
            return .starkAuditZone
        } else if compPercentile >= 75 {
            return .premiumDefensible
        } else if compPercentile < 25 {
            return .undercompensated
        } else {
            return .commercialNorm
        }
    }

    var executiveVerdictSummary: String {
        if productivityAlignmentGap >= 15 {
            return "PRODUCTIVITY MISALIGNMENT ALERT: Your projected wRVU workload sits at the \(wrvuPercentile)th percentile (\(Int(projectedAnnualWrvus).formatted()) wRVUs), while your total cash compensation is anchored at the \(compPercentile)th percentile ($\(totalAnnualOfferedComp.formatted())). You are subsidizing the hospital by \(productivityAlignmentGap) percentile points of clinical volume."
        } else if starkComplianceState == .starkAuditZone {
            return "STARK LAW 90TH PERCENTILE AUDIT ZONE: Total compensation ($\(totalAnnualOfferedComp.formatted())) exceeds the P90 threshold ($\(starkP90Ceiling.formatted())). Under 42 C.F.R. § 411.357(c) & (p), ensure the file contains an independent FMV valuation or proof of commensurate wRVU productivity (\(wrvuPercentile)th percentile) and trauma/call scarcity."
        } else if uncompensatedCallSubsidyLoss > 25_000 {
            return "UNCOMPENSATED CALL DILUTION: While total cash compensation sits near the \(compPercentile)th percentile, absorbing \(annualCallShifts) annual 24-hour call shifts below the $\(selectedSpecialty.callStipend24hMedian.formatted())/shift specialty median represents $\(uncompensatedCallSubsidyLoss.formatted())/year in uncompensated coverage."
        } else {
            return "COMMENSURATE COMMERCIAL REASONABLENESS: Total cash compensation ($\(totalAnnualOfferedComp.formatted()), \(compPercentile)th percentile) and wRVU volume (\(wrvuPercentile)th percentile) are well-aligned within 42 C.F.R. § 411.357 Fair Market Value safe harbor norms."
        }
    }

    static func interpolatePercentile(value: Double, p25: Double, p50: Double, p75: Double, p90: Double) -> Int {
        if value <= p25 {
            let ratio = max(0.05, value / max(1, p25))
            return max(1, Int((ratio * 25.0).rounded()))
        } else if value <= p50 {
            let fraction = (value - p25) / max(1, (p50 - p25))
            return Int((25.0 + fraction * 25.0).rounded())
        } else if value <= p75 {
            let fraction = (value - p50) / max(1, (p75 - p50))
            return Int((50.0 + fraction * 25.0).rounded())
        } else if value <= p90 {
            let fraction = (value - p75) / max(1, (p90 - p75))
            return Int((75.0 + fraction * 15.0).rounded())
        } else {
            let excess = (value - p90) / max(1, (p90 * 0.25))
            return min(99, Int((90.0 + excess * 9.0).rounded()))
        }
    }

    func generateFMVNegotiationBrief() -> String {
        """
        ====================================================================
        MD ESQ. — STARK LAW & FAIR MARKET VALUE COMPENSATION AUDIT BRIEF
        ====================================================================
        Specialty Benchmark: \(selectedSpecialty.name)
        Statutory Authority: 42 U.S.C. § 1395nn (Stark Law) | 42 C.F.R. § 411.357(c) & (p) | 42 U.S.C. § 1320a-7b(b) (AKS)

        1. COMPENSATION & PRODUCTIVITY ALIGNMENT
        • Offered Base Compensation: $\(Int(offeredBaseSalary).formatted())
        • Contractual Base wRVU Threshold: \(Int(offeredWrvuTarget).formatted()) wRVUs
        • Projected Annual wRVU Volume: \(Int(projectedAnnualWrvus).formatted()) wRVUs (\(wrvuPercentile)th Percentile)
        • Projected wRVU Productivity Bonus (\(Int(bonusWrvus).formatted()) excess wRVUs @ $\(String(format: "%.2f", offeredConversionFactor))): $\(annualProductivityBonus.formatted())
        • Offered Annual Call Stipend (\(annualCallShifts) shifts/yr): $\(annualOfferedCallComp.formatted())
        • Total Projected Annual Cash Compensation: $\(totalAnnualOfferedComp.formatted()) (\(compPercentile)th Percentile)
        • Effective Blended Rate: $\(String(format: "%.2f", effectiveDollarPerWrvu))/wRVU (Market P25–P75: $\(Int(selectedSpecialty.conversionFactorLow))–$\(Int(selectedSpecialty.conversionFactorHigh))/wRVU)

        2. NATIONAL COMPOSITE BENCHMARK DISTRIBUTION (\(selectedSpecialty.name.uppercased()))
        • 25th Percentile: $\(Int(selectedSpecialty.compP25).formatted()) (\(Int(selectedSpecialty.wrvuP25).formatted()) wRVUs)
        • 50th Percentile (Median): $\(Int(selectedSpecialty.compP50).formatted()) (\(Int(selectedSpecialty.wrvuP50).formatted()) wRVUs)
        • 75th Percentile: $\(Int(selectedSpecialty.compP75).formatted()) (\(Int(selectedSpecialty.wrvuP75).formatted()) wRVUs)
        • 90th Percentile (Stark Threshold): $\(Int(selectedSpecialty.compP90).formatted()) (\(Int(selectedSpecialty.wrvuP90).formatted()) wRVUs)

        3. ON-CALL STIPEND VALUATION
        • Specialty 24h Call Stipend Median: $\(selectedSpecialty.callStipend24hMedian.formatted())/shift
        • Fair Market Value of \(annualCallShifts) Annual Shifts: $\(marketAnnualCallValue.formatted())/year
        • Uncompensated Call Subsidy Gap: $\(uncompensatedCallSubsidyLoss.formatted())/year

        4. EXECUTIVE AUDIT VERDICT
        \(executiveVerdictSummary)

        Prepared via MD Esq. — © 2026 A. Alex Mohit
        """
    }
}

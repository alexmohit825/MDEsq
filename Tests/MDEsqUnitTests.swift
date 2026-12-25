import Foundation

// Automated Swift Unit Test Suite for MDEsq Core Engines
// Executed on macOS-15 CI before Xcode archive export.

@main
struct MDEsqUnitTests {
    static func main() {
        var passed = 0
        var failed = 0

        func check(_ condition: Bool, _ label: String) {
            if condition {
                passed += 1
                print("  [PASS] \(label)")
            } else {
                failed += 1
                print("  [FAIL] \(label)")
            }
        }

        print("====================================================")
        print("MDESQ NATIVE SWIFT AUTOMATED UNIT TEST SUITE")
        print("====================================================")

        // 1. Contract Analyzer — Predatory Sample Detection & Section Heading Extraction
        let sample = ContractDatabase.evaluateContract(text: ContractDatabase.sampleHospitalContract)
        check(sample.hasAnalyzed == true, "Sample hospital contract marked analyzed")
        check(sample.clauses.count == 9, "Sample hospital contract flags all 9 predatory rules (got \(sample.clauses.count))")
        check(sample.letterGrade == "F", "Sample hospital contract graded F (got \(sample.letterGrade))")
        if let tailClause = sample.clauses.first(where: { $0.id == "clause-tail-insurance" }) {
            check(tailClause.sectionOrPageLabel.contains("5."), "Tail clause captures exact numbered section header '\(tailClause.sectionOrPageLabel)'")
        } else {
            check(false, "Tail clause present in sample audit")
        }
        if let ipClause = sample.clauses.first(where: { $0.id == "clause-ip-seizure" }) {
            check(ipClause.statutoryCitation.contains("RCW 49.44.140"), "IP seizure clause cites Washington RCW 49.44.140")
        } else {
            check(false, "IP seizure clause present in sample audit")
        }

        // 2. Contract Analyzer — Negation / Safe-Harbor Zero False-Positive Guarantee
        let protectiveContract = """
        PHYSICIAN EMPLOYMENT AGREEMENT

        1. INTELLECTUAL PROPERTY
        Pursuant to Washington RCW 49.44.140, Hospital shall have no ownership over any medical app or surgical device developed on Physician's own time.

        2. COMPENSATION
        Hospital shall pay guaranteed base salary of $850,000, which shall not be subject to downward reduction or retroactive clawback.

        3. CALL COVERAGE
        Physician receives a dedicated call stipend of $2,500 per 24-hour shift paid monthly in addition to base salary.

        4. TERMINATION
        Either party may terminate without cause upon ninety (90) days prior written notice.

        5. MALPRACTICE INSURANCE
        Hospital maintains claims-made coverage and Hospital shall pay 100% of tail insurance upon termination without cause.

        6. MOBILITY
        Nothing in this Agreement shall restrict Physician from practicing medicine anywhere post-termination.

        7. AMENDMENTS
        No modification shall be binding unless set forth in a formal written amendment signed by both parties.

        8. INDEMNIFICATION
        Hospital shall defend, indemnify, and hold harmless Physician for clinical acts within scope of employment.

        9. CONTINUITY
        Hospital and Physician shall issue a joint continuity-of-care letter and this Agreement may not be assigned without Physician's prior written consent.
        """
        let cleanResult = ContractDatabase.evaluateContract(text: protectiveContract)
        check(cleanResult.clauses.count == 0, "Clean physician-protective contract yields 0 false positives (got \(cleanResult.clauses.count))")
        check(cleanResult.letterGrade == "A", "Clean physician-protective contract graded A (got \(cleanResult.letterGrade))")

        // 3. Verified Appellate Precedent Integrity (Zero Hallucinated Citations)
        let allCases = PrecedentDatabase.allPrecedents
        check(allCases.count >= 14, "Precedent database contains at least 14 verified appellate decisions (got \(allCases.count))")
        check(!allCases.contains(where: { $0.caseName.contains("Keen") }), "Fabricated Keen citation completely purged")
        check(!allCases.contains(where: { $0.caseName.contains("Blumenstein") }), "Misattributed Davis v. Blumenstein citation completely purged")
        check(allCases.contains(where: { $0.caseName == "Watson v. Hockett" && $0.citation.contains("107 Wash. 2d 158") }), "Verified Watson v. Hockett present")
        check(allCases.contains(where: { $0.caseName == "Fergen v. Sestero" && $0.citation.contains("182 Wash. 2d 794") }), "Verified Fergen v. Sestero (WPI 105.08) present")
        check(allCases.contains(where: { $0.caseName == "Patrick v. Burget" && $0.citation.contains("486 U.S. 94") }), "Verified Patrick v. Burget present")

        // 4. Peer Review & WMC STID Accuracy
        let stid = PeerReviewDatabase.wmcSanctionTiers.first(where: { $0.id == "tier-2" })
        check(stid != nil && stid?.npdbReportable == true && stid?.publicRecord == true, "WMC STID accurately marked NPDB reportable and public record")
        check(PeerReviewDatabase.shamFactors.count == 10, "All 10 HCQIA Sham Peer Review factors present")

        // 5. Deposition Masterclass Completeness
        check(DepositionDatabase.mockScenarios.count == 6, "All 6 mock cross-examination scenarios present")
        check(DepositionDatabase.cardinalRules.count == 8, "All 8 cardinal deposition rules present")

        // 6. Specialty Benchmark & FMV Math Integrity
        check(SpecialtyDatabase.allSpecialties.count >= 12, "At least 12 medical/surgical subspecialties present")
        if let neuro = SpecialtyDatabase.allSpecialties.first {
            let bonusWrvus = max(0.0, 11500.0 - neuro.wrvuP50)
            let bonusDollars = Int((bonusWrvus * neuro.conversionFactorMedian).rounded())
            check(bonusDollars == 185000, "FMV wRVU bonus math computes exact $185,000 for 2,000 excess wRVUs @ $92.50 (got \(bonusDollars))")
        }

        // 7. Regulatory Suite — EMTALA, No Surprises Act IDR, AKS, HIPAA & Credential Vault
        let emtalaViolation = RegulatoryEngine.evaluateEMTALA(
            EMTALADecisionInput(role: .receiving, isDedicatedED: true, isEmergencyStabilized: false, hasCapacityAndCapability: true, isLateralTransfer: false)
        )
        check(emtalaViolation.riskLevel == .criticalViolation, "EMTALA flags unstabilized transfer refusal with capacity as CRITICAL VIOLATION")

        let emtalaLateral = RegulatoryEngine.evaluateEMTALA(
            EMTALADecisionInput(role: .receiving, isDedicatedED: true, isEmergencyStabilized: true, hasCapacityAndCapability: true, isLateralTransfer: true)
        )
        check(emtalaLateral.riskLevel == .legallyPermissible, "EMTALA flags stabilized lateral transfer declination as PERMISSIBLE")

        // Verify NSA exact business-day math: 30 business days = 6 full weeks = 42 calendar days from a Monday
        var mondayComps = DateComponents()
        mondayComps.year = 2026; mondayComps.month = 1; mondayComps.day = 5 // Monday, Jan 5, 2026
        let startMonday = Calendar.current.date(from: mondayComps)!
        let nsa = RegulatoryEngine.computeNSADeadlines(
            initialPaymentDate: startMonday,
            billedAmount: 30000,
            insurerPaidAmount: 6000,
            referenceDate: startMonday
        )
        check(nsa.businessDaysRemainingOpenNeg == 30, "NSA Open Negotiation computes exact 30 business days from Day 0 (got \(nsa.businessDaysRemainingOpenNeg))")
        check(nsa.businessDaysRemainingIDR == 34, "NSA Federal IDR cliff computes exact +4 business days (34 total, got \(nsa.businessDaysRemainingIDR))")
        check(nsa.paymentShortfall == 24000 && nsa.paidPercentOfBilled == 20, "NSA payment shortfall ($24,000) and paid % (20%) exact")

        check(RegulatoryEngine.aksAuditScenarios.count == 6, "All 6 Federal AKS / OR Billing audit scenarios present")
        check(RegulatoryEngine.recordReleaseScenarios.count == 6, "All 6 HIPAA / Subpoena / Cures Act triage scenarios present")
        check(RegulatoryEngine.deaRules.count == 4, "All 4 DEA / MATE / Ryan Haight / Form 104 rules present")

        let vaultDefaults = RegulatoryEngine.defaultVaultItems(referenceDate: startMonday)
        check(vaultDefaults.count == 6, "Starter Regulatory Credential Vault seeds 6 core physician credentials")
        let urgentVault = vaultDefaults.filter { $0.urgency(from: startMonday) == .critical }
        check(urgentVault.count == 1, "Credential Vault flags 24-day CAQH renewal as DUE <=30D critical")

        print("====================================================")
        print("SWIFT UNIT TESTS SUMMARY: \(passed) passed, \(failed) failed")
        print("====================================================")
        if failed > 0 {
            exit(1)
        }
    }
}

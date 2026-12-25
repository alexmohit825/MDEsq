import Foundation

// MARK: - 1. EMTALA On-Call & Transfer Decision Engine (42 U.S.C. § 1395dd)

public enum EMTALARole: String, CaseIterable, Identifiable {
    case receiving = "Receiving Specialist"
    case transferring = "Transferring Physician"
    public var id: String { rawValue }
}

public enum EMTALARiskLevel: String {
    case criticalViolation = "HIGH EMTALA VIOLATION RISK"
    case conditionalCompliance = "CONDITIONAL — STRICT DOCUMENTATION REQUIRED"
    case legallyPermissible = "PERMISSIBLE UNDER EMTALA"
}

public struct EMTALADecisionInput {
    public var role: EMTALARole
    public var isDedicatedED: Bool
    public var isEmergencyStabilized: Bool
    public var hasCapacityAndCapability: Bool
    public var isLateralTransfer: Bool
    public var isUnassignedOnCall: Bool

    public init(
        role: EMTALARole = .receiving,
        isDedicatedED: Bool = true,
        isEmergencyStabilized: Bool = false,
        hasCapacityAndCapability: Bool = true,
        isLateralTransfer: Bool = false,
        isUnassignedOnCall: Bool = true
    ) {
        self.role = role
        self.isDedicatedED = isDedicatedED
        self.isEmergencyStabilized = isEmergencyStabilized
        self.hasCapacityAndCapability = hasCapacityAndCapability
        self.isLateralTransfer = isLateralTransfer
        self.isUnassignedOnCall = isUnassignedOnCall
    }
}

public struct EMTALADecisionResult {
    public let riskLevel: EMTALARiskLevel
    public let headline: String
    public let statutoryRule: String
    public let personalPenaltyExposure: String
    public let actionSteps: [String]
    public let emrSmartPhrase: String
}

// MARK: - 2. No Surprises Act (NSA) Private-Practice IDR Deadline Engine (45 C.F.R. § 149.510)

public struct NSADeadlineResult {
    public let initialPaymentDate: Date
    public let openNegotiationDeadline: Date
    public let idrInitiationDeadline: Date
    public let batchingWindowEnd: Date
    public let businessDaysRemainingOpenNeg: Int
    public let businessDaysRemainingIDR: Int
    public let paymentShortfall: Int
    public let paidPercentOfBilled: Int
    public let statusLabel: String
    public let isUrgent: Bool
    public let isExpired: Bool
    public let openNegotiationNoticeTemplate: String
}

public struct PeerToPeerDemandItem: Identifiable, Hashable {
    public let id: String
    public let stepNumber: Int
    public let title: String
    public let demandQuestion: String
    public let statutoryBasis: String
}

// MARK: - 3. Anti-Kickback (AKS), False Claims Act & OR Billing Auditor

public struct AKSAuditScenario: Identifiable, Hashable {
    public let id: String
    public let title: String
    public let shortLabel: String
    public let statute: String
    public let exposureSummary: String
    public let redFlagTrap: String
    public let safeHarborChecklist: [String]
    public let protectiveDocumentation: String
}

// MARK: - 4. HIPAA, Subpoena & 21st Century Cures Info-Blocking Matrix

public enum ReleaseDirective: String {
    case doNotRelease = "DO NOT RELEASE — REQUIRE WRITTEN AUTH OR COURT ORDER"
    case releaseMandatory = "VERIFY & COMPLY (LIMITED TO ORDER SCOPE)"
    case delayPermitted = "DOCUMENT PREVENTING HARM EXCEPTION"
    case forwardToCounsel = "HOLD & ROUTE THROUGH RISK / COUNSEL"
}

public struct RecordReleaseScenario: Identifiable, Hashable {
    public let id: String
    public let requester: String
    public let shortLabel: String
    public let icon: String
    public let directive: ReleaseDirective
    public let cfrAuthority: String
    public let clinicalTrap: String
    public let exactSteps: [String]
    public let frontDeskScript: String
}

public struct DEARegulatoryRule: Identifiable, Hashable {
    public let id: String
    public let title: String
    public let citation: String
    public let summary: String
    public let physicianAction: String
}

// MARK: - 5. 365-Day On-Device Physician Regulatory Credential Vault

public enum CredentialCategory: String, CaseIterable, Codable, Identifiable {
    case stateLicense = "State License"
    case dea = "DEA & MATE Act"
    case privileges = "Hospital Privileges"
    case boardCert = "Board / MOC"
    case malpractice = "Malpractice Policy"
    case caqh = "CAQH / Payer"
    case lifeSupport = "ACLS / ATLS / Fluoro"

    public var id: String { rawValue }

    public var symbolName: String {
        switch self {
        case .stateLicense: return "person.text.rectangle.fill"
        case .dea: return "cross.vial.fill"
        case .privileges: return "building.2.crop.circle.fill"
        case .boardCert: return "rosette"
        case .malpractice: return "umbrella.fill"
        case .caqh: return "checkmark.seal.fill"
        case .lifeSupport: return "heart.text.square.fill"
        }
    }
}

public enum CredentialUrgency: String {
    case expired = "EXPIRED"
    case critical = "DUE ≤30D"
    case upcoming = "RENEW ≤90D"
    case current = "CURRENT"
}

public struct CredentialVaultItem: Identifiable, Codable, Hashable {
    public var id: String
    public var title: String
    public var category: CredentialCategory
    public var issuerOrNumber: String
    public var expirationDate: Date
    public var renewalCycleNote: String
    public var alertsEnabled: Bool

    public init(
        id: String = UUID().uuidString,
        title: String,
        category: CredentialCategory,
        issuerOrNumber: String,
        expirationDate: Date,
        renewalCycleNote: String,
        alertsEnabled: Bool = true
    ) {
        self.id = id
        self.title = title
        self.category = category
        self.issuerOrNumber = issuerOrNumber
        self.expirationDate = expirationDate
        self.renewalCycleNote = renewalCycleNote
        self.alertsEnabled = alertsEnabled
    }

    public func daysRemaining(from referenceDate: Date = Date()) -> Int {
        let cal = Calendar.current
        let start = cal.startOfDay(for: referenceDate)
        let end = cal.startOfDay(for: expirationDate)
        return cal.dateComponents([.day], from: start, to: end).day ?? 0
    }

    public func urgency(from referenceDate: Date = Date()) -> CredentialUrgency {
        let days = daysRemaining(from: referenceDate)
        if days < 0 { return .expired }
        if days <= 30 { return .critical }
        if days <= 90 { return .upcoming }
        return .current
    }
}

// MARK: - Deterministic Regulatory Engines & Verified Databases

public struct RegulatoryEngine {

    // MARK: EMTALA Evaluation Engine
    public static func evaluateEMTALA(_ input: EMTALADecisionInput) -> EMTALADecisionResult {
        let cmpNotice = "$129,233+ inflation-adjusted federal Civil Monetary Penalty (CMP) per violation (42 U.S.C. § 1395dd(d)(1)(B)), excluded from standard malpractice coverage, plus potential OIG Medicare exclusion."

        if !input.isDedicatedED {
            return EMTALADecisionResult(
                riskLevel: .legallyPermissible,
                headline: "Inpatient / Non-ED Setting — EMTALA Obligation Generally Ended Upon Good-Faith Admission",
                statutoryRule: "42 C.F.R. § 489.24(d)(2)(i) (CMS Inpatient Admission Exception)",
                personalPenaltyExposure: "Low EMTALA CMP exposure once admitted as a bona fide inpatient; state medical negligence & hospital medical staff bylaws still apply.",
                actionSteps: [
                    "Confirm the patient was formally admitted in good faith as an inpatient (not merely placed in ED observation status).",
                    "Note: Under 42 C.F.R. § 489.24(f), a receiving hospital with specialized capabilities STILL has a reverse-dumping duty if an unstabilized patient is requesting transfer from an outside ED—regardless of inpatient bed politics.",
                    "Document clinical rationale and bed/OR status objectively in the chart."
                ],
                emrSmartPhrase: "EMTALA STATUS NOTE: Patient is currently an admitted inpatient (not presenting to a dedicated Emergency Department). Clinical transfer/consultation coordination is proceeding per Medical Staff Bylaws and standard of care."
            )
        }

        switch input.role {
        case .receiving:
            if !input.isEmergencyStabilized && input.hasCapacityAndCapability && !input.isLateralTransfer {
                return EMTALADecisionResult(
                    riskLevel: .criticalViolation,
                    headline: "MANDATORY ACCEPTANCE — Refusal Triggers Reverse-Dumping Violation",
                    statutoryRule: "42 U.S.C. § 1395dd(g) (Non-Discrimination / Reverse-Dumping Mandate)",
                    personalPenaltyExposure: cmpNotice,
                    actionSteps: [
                        "DO NOT REFUSE this transfer if your facility has specialized capabilities (e.g., neurosurgery, trauma, interventional cardiology) and real physical capacity.",
                        "Never ask about insurance status, out-of-network payer status, or ability to pay before accepting.",
                        "If on-call and asked to evaluate in person, respond within the Medical Staff Bylaws response window (typically 30–60 minutes) or face personal physician CMP.",
                        "If truly at zero capacity (e.g., all neuro-ICU beds full AND active ORs occupied with emergent cases), document exact quantitative resource exhaustion with the House Supervisor."
                    ],
                    emrSmartPhrase: "EMTALA RECEIVING ACCEPTANCE NOTE: Contacted by Transfer Center at [TIME] regarding an unstabilized emergency patient requiring specialized [SPECIALTY] capability unavailable at the referring facility. Confirmed institutional capability and bed/OR capacity; transfer accepted unconditionally without inquiry into insurance or payment status per 42 U.S.C. § 1395dd(g)."
                )
            } else if !input.hasCapacityAndCapability {
                return EMTALADecisionResult(
                    riskLevel: .conditionalCompliance,
                    headline: "Declination Permissible ONLY With Verified, Objective Lack of Capacity or Capability",
                    statutoryRule: "42 U.S.C. § 1395dd(g) & 42 C.F.R. § 489.24(f)",
                    personalPenaltyExposure: cmpNotice,
                    actionSteps: [
                        "Capacity means genuine physical inability to treat (e.g., 0 staffed ICU beds, CT/angio scanner down, or on-call surgeon actively scrubbed in an emergent craniotomy with no backup).",
                        "Never decline due to 'full clinic tomorrow', 'surgeon fatigue', or 'patient belongs to another health system.' CMS treats those as per-se violations.",
                        "Obtain simultaneous timestamped confirmation from the House Supervisor / Transfer Center Administrator documenting exact bed/OR saturation.",
                        "Offer immediate transfer re-routing assistance to the next closest tertiary center."
                    ],
                    emrSmartPhrase: "EMTALA CAPACITY/CAPABILITY DECLINATION NOTE: Transfer request reviewed at [TIME]. Facility currently lacks [specialized capability / physical ICU-OR capacity: specify exact objective bottleneck, e.g., zero staffed ICU beds and active emergent OR case verified with House Supervisor NAME]. Declination is strictly due to objective institutional capacity under 42 C.F.R. § 489.24(f) and unrelated to payer or clinical diagnosis."
                )
            } else if input.isEmergencyStabilized || input.isLateralTransfer {
                return EMTALADecisionResult(
                    riskLevel: .legallyPermissible,
                    headline: "Stabilized or Lateral Transfer — Reverse-Dumping Mandate Does Not Force Acceptance",
                    statutoryRule: "42 U.S.C. § 1395dd(g) (Applies Only to Unstabilized Transfers Requiring Higher Capability)",
                    personalPenaltyExposure: "Low federal EMTALA penalty risk when transferring facility possesses equivalent capability OR emergency medical condition is demonstrably stabilized.",
                    actionSteps: [
                        "Verify directly with the referring ED physician that the patient's Emergency Medical Condition (EMC) is truly stabilized OR that the referring hospital already holds equivalent on-call specialty capability (lateral transfer).",
                        "Confirm your hospital's Transfer Policy and regional trauma/stroke network agreements do not impose independent contractual acceptance duties.",
                        "Document the referring physician's confirmation of stabilization or equivalent on-site specialty coverage on a recorded Transfer Center line."
                    ],
                    emrSmartPhrase: "EMTALA LATERAL / STABILIZED TRANSFER REVIEW: Discussed case with referring physician Dr. [NAME] at [TIME]. Confirmed [patient's emergency medical condition is clinically stabilized / referring hospital possesses equivalent on-call specialty capability]. Transfer falls outside 42 U.S.C. § 1395dd(g) reverse-dumping mandate; recommended local management or elective outpatient referral."
                )
            } else {
                return EMTALADecisionResult(
                    riskLevel: .conditionalCompliance,
                    headline: "Verify Stabilization & On-Call Bylaws Before Declining",
                    statutoryRule: "42 U.S.C. § 1395dd(b)-(g)",
                    personalPenaltyExposure: cmpNotice,
                    actionSteps: [
                        "Clarify whether the patient has an unstabilized Emergency Medical Condition.",
                        "Confirm whether your facility has unique specialized capabilities needed for stabilization.",
                        "Record all discussions through the hospital Transfer Center line."
                    ],
                    emrSmartPhrase: "EMTALA TRANSFER CONSULTATION NOTE: Reviewed clinical presentation with referring ED physician at [TIME]. Clarified stabilization status, specialty capability, and current institutional capacity per 42 U.S.C. § 1395dd."
                )
            }

        case .transferring:
            if !input.isEmergencyStabilized {
                return EMTALADecisionResult(
                    riskLevel: .criticalViolation,
                    headline: "UNSTABILIZED TRANSFER — Strict 4-Part Physician Certification Required",
                    statutoryRule: "42 U.S.C. § 1395dd(c)(1) (Appropriate Transfer of Unstabilized Patient)",
                    personalPenaltyExposure: cmpNotice,
                    actionSteps: [
                        "Complete a signed, individualized Physician Certification stating the specific medical benefits of transfer outweigh the specific risks of transport (generic pre-checked boxes fail CMS audits).",
                        "Provide all stabilizing medical treatment within your hospital's capacity before departure.",
                        "Obtain formal acceptance from a named receiving physician with confirmed available bed space BEFORE ambulance/air transport leaves.",
                        "Send complete copies of medical records, imaging (CD/PACS link), labs, and signed certification with the patient via appropriately equipped qualified personnel."
                    ],
                    emrSmartPhrase: "EMTALA PHYSICIAN TRANSFER CERTIFICATION (42 U.S.C. § 1395dd(c)): Patient presents with an unstabilized emergency medical condition ([DIAGNOSIS]). Individualized benefits of transfer to [RECEIVING HOSPITAL]—specifically immediate access to [SPECIALIZED CAPABILITY UNAVAILABLE HERE]—outweigh the individualized risks of transport ([RISKS: e.g., hemodynamic/neurologic deterioration en route]). Accepted by Dr. [NAME] at [TIME]. Stabilizing care initiated; records and imaging transmitted."
                )
            } else {
                return EMTALADecisionResult(
                    riskLevel: .legallyPermissible,
                    headline: "Patient Stabilized — Standard Transfer & Continuity Documentation Applies",
                    statutoryRule: "42 U.S.C. § 1395dd(c) & 42 C.F.R. § 489.24(e)",
                    personalPenaltyExposure: "Minimal EMTALA CMP exposure once objective stabilization is thoroughly documented prior to transport.",
                    actionSteps: [
                        "Document objective vital signs, neurological exam, and clinical markers proving no material deterioration is likely to occur during or from transfer.",
                        "Document informed patient consent for transfer and named accepting physician.",
                        "Transmit full clinical packet and imaging to receiving team."
                    ],
                    emrSmartPhrase: "EMTALA STABILIZATION & TRANSFER NOTE: Patient's emergency medical condition has been stabilized prior to transfer; vital signs and clinical exam confirm no material deterioration is reasonably likely to result from transport. Accepted by Dr. [NAME] at [RECEIVING HOSPITAL]; patient consented to transfer."
                )
            }
        }
    }

    // MARK: Business-Day Utility (Skips Weekends for Federal CMS IDR Clocks)
    public static func addBusinessDays(_ businessDays: Int, to startDate: Date) -> Date {
        let cal = Calendar.current
        var current = cal.startOfDay(for: startDate)
        var added = 0
        while added < businessDays {
            guard let next = cal.date(byAdding: .day, value: 1, to: current) else { break }
            current = next
            let weekday = cal.component(.weekday, from: current)
            if weekday != 1 && weekday != 7 { // Not Sunday (1) or Saturday (7)
                added += 1
            }
        }
        return current
    }

    public static func businessDaysBetween(from start: Date, to end: Date) -> Int {
        let cal = Calendar.current
        let s = cal.startOfDay(for: start)
        let e = cal.startOfDay(for: end)
        if s == e { return 0 }
        let forward = e > s
        var current = forward ? s : e
        let target = forward ? e : s
        var count = 0
        while current < target {
            guard let next = cal.date(byAdding: .day, value: 1, to: current) else { break }
            current = next
            let weekday = cal.component(.weekday, from: current)
            if weekday != 1 && weekday != 7 {
                count += 1
            }
        }
        return forward ? count : -count
    }

    // MARK: No Surprises Act (NSA) Federal IDR Calculator
    public static func computeNSADeadlines(
        initialPaymentDate: Date,
        billedAmount: Int,
        insurerPaidAmount: Int,
        referenceDate: Date = Date()
    ) -> NSADeadlineResult {
        // Federal NSA Clock (45 C.F.R. § 149.510(b)):
        // 1. Open Negotiation must be initiated within 30 business days of initial payment / denial.
        // 2. Open Negotiation lasts 30 business days; Federal IDR must be initiated within 4 business days after close.
        // Note: For rapid physician tracking from EOB date, show both the 30-business-day Open Negotiation initiation cutoff
        // and the critical 4-business-day IDR filing cutoff following an immediate 30-business-day negotiation window.
        let openNegCutoff = addBusinessDays(30, to: initialPaymentDate)
        let idrCutoffAfterOpenNeg = addBusinessDays(34, to: initialPaymentDate)
        let batchEnd = addBusinessDays(30, to: initialPaymentDate)

        let remOpenNeg = businessDaysBetween(from: referenceDate, to: openNegCutoff)
        let remIDR = businessDaysBetween(from: referenceDate, to: idrCutoffAfterOpenNeg)

        let shortfall = max(0, billedAmount - insurerPaidAmount)
        let pctPaid = billedAmount > 0 ? Int((Double(insurerPaidAmount) / Double(billedAmount) * 100.0).rounded()) : 0

        let isExpired = remOpenNeg < 0
        let isUrgent = !isExpired && remOpenNeg <= 7

        let statusLabel: String
        if isExpired {
            statusLabel = "OPEN NEGOTIATION WINDOW EXPIRED"
        } else if remOpenNeg <= 5 {
            statusLabel = "CRITICAL: \(remOpenNeg) BUS. DAYS TO SEND NOTICE"
        } else {
            statusLabel = "\(remOpenNeg) BUSINESS DAYS REMAINING"
        }

        let fmt = DateFormatter()
        fmt.dateStyle = .medium
        let eobStr = fmt.string(from: initialPaymentDate)
        let cutoffStr = fmt.string(from: openNegCutoff)

        let notice = """
        FORMAL NOTICE OF OPEN NEGOTIATION — FEDERAL NO SURPRISES ACT (45 C.F.R. § 149.510(b)(1))

        Date of Initial Payment / Notice of Denial: \(eobStr)
        Statutory 30-Business-Day Deadline: \(cutoffStr)
        Billed Charges: $\(billedAmount.formatted()) | Initial Plan Payment: $\(insurerPaidAmount.formatted()) | Disputed Shortfall: $\(shortfall.formatted())

        Pursuant to 42 U.S.C. § 300gg-111(c)(1)(A) and 45 C.F.R. § 149.510(b), our practice formally initiates the mandatory 30-business-day Open Negotiation period for the referenced out-of-network qualified item/service.

        Please provide within 5 business days: (1) complete Qualifying Payment Amount (QPA) methodology disclosures required under 45 C.F.R. § 149.140(d), (2) the plan's designated Open Negotiation contact email, and (3) a good-faith reimbursement offer reflecting physician training, case complexity, acuity, and regional market rates. If unresolved at Day 30, we will timely initiate Federal Independent Dispute Resolution (IDR) within the 4-business-day statutory window.
        """

        return NSADeadlineResult(
            initialPaymentDate: initialPaymentDate,
            openNegotiationDeadline: openNegCutoff,
            idrInitiationDeadline: idrCutoffAfterOpenNeg,
            batchingWindowEnd: batchEnd,
            businessDaysRemainingOpenNeg: remOpenNeg,
            businessDaysRemainingIDR: remIDR,
            paymentShortfall: shortfall,
            paidPercentOfBilled: pctPaid,
            statusLabel: statusLabel,
            isUrgent: isUrgent,
            isExpired: isExpired,
            openNegotiationNoticeTemplate: notice
        )
    }

    // MARK: Peer-to-Peer Denial Statutory Leverage Steps
    public static let peerToPeerDemands: [PeerToPeerDemandItem] = [
        PeerToPeerDemandItem(
            id: "p2p-1",
            stepNumber: 1,
            title: "Demand Reviewer Identity & Active Specialty Board",
            demandQuestion: "\"Before we begin, for the permanent medical record, please state your full name, medical license number and state, exact ABMS board specialty, and whether you actively perform this procedure.\"",
            statutoryBasis: "ERISA 29 C.F.R. § 2560.503-1(h)(3)(iii) & State UR Laws (e.g., WA RCW 48.43.535)"
        ),
        PeerToPeerDemandItem(
            id: "p2p-2",
            stepNumber: 2,
            title: "Force Specific Clinical Policy Criterion Citation",
            demandQuestion: "\"Which exact line of your Clinical Policy Bulletin is unmet, and what peer-reviewed literature supersedes the [NASS / AANS / AAOS] guideline documented in my note?\"",
            statutoryBasis: "ERISA Full & Fair Review Requirement (29 U.S.C. § 1133)"
        ),
        PeerToPeerDemandItem(
            id: "p2p-3",
            stepNumber: 3,
            title: "Place Clinical Deterioration Risk Directly on the Record",
            demandQuestion: "\"To confirm for the chart: you are personally overruling the treating board-certified specialist and assuming medical necessity denial despite documented progressive neurological/clinical risk?\"",
            statutoryBasis: "Creates Formal Administrative Appeal Record for External Independent Review (IRO)"
        ),
        PeerToPeerDemandItem(
            id: "p2p-4",
            stepNumber: 4,
            title: "Trigger Expedited External IRO & State Insurance Commissioner Complaint",
            demandQuestion: "\"Please send the written adverse determination naming you and the exact criteria within 24 hours so the patient and I can file an Expedited Independent Review Organization (IRO) appeal.\"",
            statutoryBasis: "45 C.F.R. § 147.136 (ACA External Review Rights)"
        )
    ]

    // MARK: Anti-Kickback (AKS), FCA & OR Billing Audit Scenarios
    public static let aksAuditScenarios: [AKSAuditScenario] = [
        AKSAuditScenario(
            id: "aks-concurrent-or",
            title: "Overlapping / Concurrent ('Two-Room') Surgery",
            shortLabel: "Two-Room OR",
            statute: "CMS Claims Processing Manual Ch. 12 § 100.1.2 & False Claims Act (31 U.S.C. § 3729)",
            exposureSummary: "Top DOJ False Claims Act enforcement target against surgical departments ($10M–$30M+ settlements + treble damages + OIG exclusion).",
            redFlagTrap: "Booking simultaneous 'critical or key portions' in two operating rooms, or failing to designate and document a qualified backup attending surgeon when leaving Room 1 before closure.",
            safeHarborChecklist: [
                "Critical/key portions of Room 1 and Room 2 NEVER overlap in time.",
                "Attending surgeon is physically present for 100% of the critical/key portions of both procedures.",
                "An immediately available, qualified backup attending surgeon is designated by name before leaving a non-critical portion.",
                "Informed consent explicitly discloses overlapping room scheduling per hospital policy.",
                "Operative attestation accurately matches anesthesia/nursing room-in and room-out timestamps."
            ],
            protectiveDocumentation: "OPERATIVE PRESENCE ATTESTATION: I was physically present and scrubbed for the entire critical and key portions of this procedure ([START]–[END]). During non-critical closure, I remained immediately available, with Dr. [BACKUP] designated as qualified backup attending."
        ),
        AKSAuditScenario(
            id: "aks-device-consulting",
            title: "Device Rep Consulting, Royalties & Advisory Boards",
            shortLabel: "Device / AKS",
            statute: "42 U.S.C. § 1320a-7b(b) (AKS) & 42 C.F.R. § 1001.952(d) (Personal Services Safe Harbor)",
            exposureSummary: "Felony Anti-Kickback Statute exposure + False Claims Act taint on EVERY surgical case using that vendor's implants + public CMS Open Payments disclosure.",
            redFlagTrap: "Accepting 'consulting retainers' or speaker fees with vague deliverables, hourly rates exceeding independent FMV, or subtle pressure to maintain implant market share.",
            safeHarborChecklist: [
                "Written agreement signed in advance for at least a 1-year term specifying exact legitimate services.",
                "Compensation methodology is set in advance, matches independent Fair Market Value (FMV), and does NOT vary with implant volume or referrals.",
                "Detailed contemporaneously logged time sheets and tangible work product (slide decks, CAD feedback, lab evaluations) are retained.",
                "Disclosed in hospital Conflict of Interest (COI) portal and informed consent where required by policy.",
                "Cross-checked annually against CMS Open Payments (Sunshine Act) before the 45-day dispute window closes."
            ],
            protectiveDocumentation: "Keep an independent folder with signed consulting contract, FMV valuation letter, dated hourly logs, and deliverable emails for 7 years."
        ),
        AKSAuditScenario(
            id: "aks-split-shared",
            title: "PA / NP Split-Shared Hospital E/M Billing",
            shortLabel: "Split/Shared",
            statute: "42 C.F.R. § 415.140 (2024–2026 CMS Substantive Portion Rule)",
            exposureSummary: "Systematic 15% overbilling (100% MD rate vs. 85% APP rate) extrapolated across years during CMS UPIC/RAC audits.",
            redFlagTrap: "Cosigning a PA/NP hospital consult or progress note with 'I agree with the above' without personally performing either the Medical Decision Making (MDM) or >50% of total combined time.",
            safeHarborChecklist: [
                "Physician personally performed and documented the substantive portion (either full MDM OR >50% of total combined MD+APP time).",
                "Modifier -FS is appended on split/shared institutional E/M claims.",
                "Note contains individualized physician assessment/plan—never a bare 'seen and agree' macro.",
                "Critical care split/shared visits are billed strictly by total time (>50% personally performed)."
            ],
            protectiveDocumentation: "SPLIT/SHARED ATTESTATION: I personally evaluated the patient at bedside, independently reviewed imaging/labs, and performed the substantive Medical Decision Making (MDM) driving today's surgical/clinical management plan."
        ),
        AKSAuditScenario(
            id: "aks-mod22-upcoding",
            title: "Modifier 22 & Unbundling / NCCI Audit Triggers",
            shortLabel: "Modifier 22",
            statute: "CMS NCCI Policy Manual & 31 U.S.C. § 3729 (False Claims Act)",
            exposureSummary: "Routine or high-frequency Modifier 22 usage (>5–10% of cases) automatically flags payer Special Investigations Units (SIU) and Medicare UPIC auditors.",
            redFlagTrap: "Appending Modifier 22 ('Increased Procedural Services') with boilerplate text ('difficult case due to scarring') without quantifying exact extra time and distinct anatomical complexity.",
            safeHarborChecklist: [
                "Procedure required substantially greater work (typically ≥25–50% additional time/effort) beyond normal CPT range.",
                "Operative report contains a dedicated 'Modifier 22 Substantiation Paragraph' quantifying extra minutes and exact pathology (e.g., dense revision epidural fibrosis, severe deformity).",
                "Not used routinely across standard primary procedures.",
                "NCCI bundling edits verified before billing separate arthrodesis, decompression, or instrumentation codes."
            ],
            protectiveDocumentation: "MODIFIER 22 SUBSTANTIATION: Due to severe [revision scar/ossified anatomy/morbid habitus], dissection required an additional [XX] minutes (approx. [XX]% above typical operative work) using microscopic technique to safely protect [neural/vascular structure]."
        ),
        AKSAuditScenario(
            id: "aks-med-director",
            title: "Medical Directorship & Call Stipend Time Logs",
            shortLabel: "Directorship",
            statute: "42 C.F.R. § 411.357(d) (Stark Personal Services) & 42 C.F.R. § 1001.952(d) (AKS)",
            exposureSummary: "OIG explicitly treats undocumented medical directorships paid to high-referring specialists as disguised kickbacks.",
            redFlagTrap: "Collecting a monthly medical director check from a hospital or ASC without submitting signed, itemized monthly time sheets proving actual administrative hours worked.",
            safeHarborChecklist: [
                "Written agreement specifying exact administrative duties, hourly FMV rate, and maximum monthly hour cap.",
                "Signed, itemized monthly time logs submitted BEFORE payment is issued.",
                "Duties do not duplicate another paid director's role ('stacked directorships').",
                "Zero correlation between stipend renewal and surgical case volume at the hospital or ASC."
            ],
            protectiveDocumentation: "Retain PDF copies of every monthly signed Medical Director time log (date, exact task, committee minutes, duration) before accepting compensation."
        ),
        AKSAuditScenario(
            id: "aks-sunshine-meals",
            title: "Industry Dinners, Travel & CME Sponsorships",
            shortLabel: "Open Payments",
            statute: "42 U.S.C. § 1320a-7h (Physician Payments Sunshine Act) & AdvaMed Code",
            exposureSummary: "All transfers of value ≥$13.33 (or >$133.27 aggregate/year, inflation-adjusted) are published publicly under your NPI on openpaymentsdata.cms.gov and routinely pulled by plaintiff lawyers before depositions.",
            redFlagTrap: "Attending lavish resort dinners, bringing spouses/guests to vendor events, or ignoring inaccurate Open Payments entries during the April 1–May 15 CMS dispute window.",
            safeHarborChecklist: [
                "Meal is modest, subordinate to a genuine scientific/educational presentation, and excludes spouses or non-clinical guests.",
                "No cash, gift cards, entertainment tickets, or recreational outings accepted.",
                "Annual CMS Open Payments NPI profile reviewed during the April–May dispute period.",
                "Any attributed payments for unconsumed meals or misattributed group catering formally disputed in CMS portal."
            ],
            protectiveDocumentation: "Calendar a recurring April 15 check at openpaymentsdata.cms.gov to dispute erroneous vendor attributions before June 30 public publication."
        )
    ]

    // MARK: HIPAA, Subpoena & 21st Century Cures Info-Blocking Matrix
    public static let recordReleaseScenarios: [RecordReleaseScenario] = [
        RecordReleaseScenario(
            id: "hipaa-attorney-subpoena",
            requester: "Attorney Subpoena (Not Signed by a Judge)",
            shortLabel: "Attorney Subpoena",
            icon: "doc.text.fill",
            directive: .doNotRelease,
            cfrAuthority: "45 C.F.R. § 164.512(e)(1)(ii) & State Medical Confidentiality (e.g., WA RCW 70.02.060)",
            clinicalTrap: "Front desk sees the word 'SUBPOENA' and faxes the chart immediately. Releasing records on a bare attorney subpoena WITHOUT written patient authorization, a Qualified Protective Order, or 14-day written notice to the patient violates HIPAA and state law.",
            exactSteps: [
                "Do NOT release records immediately on an attorney-signed subpoena alone.",
                "Verify whether it is accompanied by (a) signed HIPAA patient authorization, (b) a judge-signed Court Order, or (c) formal written satisfactory assurances under 45 C.F.R. § 164.512(e)(1)(iii) (and in WA, 14-day advance notice under RCW 70.02.060).",
                "Forward the subpoena immediately to your practice attorney or malpractice carrier Risk Management.",
                "Never have an informal phone call with the subpoenaing attorney."
            ],
            frontDeskScript: "\"Pursuant to federal HIPAA regulations (45 C.F.R. § 164.512(e)) and state confidentiality law, our practice cannot release protected health information on an attorney-issued subpoena without a signed patient authorization, a judge-signed court order, or compliant statutory notice assurances. Please direct correspondence to our compliance counsel.\""
        ),
        RecordReleaseScenario(
            id: "hipaa-court-order",
            requester: "Judge-Signed Court Order or Search Warrant",
            shortLabel: "Judge Order",
            icon: "hammer.fill",
            directive: .releaseMandatory,
            cfrAuthority: "45 C.F.R. § 164.512(e)(1)(i) & § 164.512(f)(1)(ii)(A)",
            clinicalTrap: "Either ignoring a valid judicial order (risking contempt of court) OR over-producing records beyond the exact date range and scope specified in the order (which is an unauthorized HIPAA disclosure).",
            exactSteps: [
                "Confirm the document is actually signed by a sitting Judge or Magistrate (not merely a court clerk or attorney).",
                "Produce ONLY the exact records, dates of service, and items explicitly enumerated in the order—never dump the entire chart.",
                "Check for heightened protection records (psychotherapy notes, SUD records under 42 C.F.R. Part 2, HIV/STI) which require specific judicial findings.",
                "Log the disclosure in the HIPAA Accounting of Disclosures ledger."
            ],
            frontDeskScript: "\"We have received the judge-signed order and are verifying scope with compliance counsel to produce strictly the enumerated records within the court-ordered deadline.\""
        ),
        RecordReleaseScenario(
            id: "hipaa-cures-blocking",
            requester: "Patient Portal Release of Sensitive Pathology / MRI (21st Century Cures Act)",
            shortLabel: "Cures Info-Block",
            icon: "exclamationmark.bubble.fill",
            directive: .delayPermitted,
            cfrAuthority: "45 C.F.R. § 171.201 (ONC Preventing Harm Exception)",
            clinicalTrap: "Blanket-blocking ALL radiology/pathology results for 7 days violates the federal Information Blocking Rule (HHS OIG penalties apply). Conversely, auto-releasing a devastating malignancy or suicidal-risk finding without clinical context can cause acute patient harm.",
            exactSteps: [
                "You may NOT apply a blanket clinic-wide delay to all lab or imaging results.",
                "You MAY briefly delay an individual sensitive result ONLY under an individualized clinical determination that immediate release is reasonably likely to endanger the life or physical safety of the patient or another person (45 C.F.R. § 171.201).",
                "Document the patient-specific Preventing Harm rationale in the EMR and call the patient promptly to deliver results directly before lifting the hold."
            ],
            frontDeskScript: "EMR NOTE (45 C.F.R. § 171.201): Individualized temporary hold placed on [PATHOLOGY/MRI] portal release under the ONC Preventing Harm Exception due to acute clinical risk of uncontextualized disclosure. Direct physician phone/visit disclosure scheduled for [DATE/TIME], after which immediate portal release is enabled."
        ),
        RecordReleaseScenario(
            id: "hipaa-police-request",
            requester: "Police Officer / Detective Without a Warrant",
            shortLabel: "Police (No Warrant)",
            icon: "shield.slash.fill",
            directive: .doNotRelease,
            cfrAuthority: "45 C.F.R. § 164.512(f) (Law Enforcement Disclosures)",
            clinicalTrap: "Casually telling a police officer a patient's diagnosis, toxicology screen, or surgical status in the ED hallway without a warrant, statutory mandatory-reporting trigger (e.g., gunshot wound, child/elder abuse), or imminent threat.",
            exactSteps: [
                "Do NOT disclose clinical details, blood alcohol/tox results, or charts based on a verbal officer request.",
                "Permitted exceptions without a warrant are strictly narrow: mandatory state reporting laws (gunshot/stab wounds, suspected abuse/neglect) or averting a serious, imminent threat to safety (45 C.F.R. § 164.512(j)).",
                "For investigative requests (e.g., DUI blood draws or chart copies), politely request a judge-signed warrant or administrative subpoena and route to Hospital Risk / Legal."
            ],
            frontDeskScript: "\"We cooperate with law enforcement in accordance with federal HIPAA law (45 C.F.R. § 164.512(f)). Outside mandatory statutory reporting, we require a judge-signed warrant or valid written legal process routed through our Health Information Management / Legal department.\""
        ),
        RecordReleaseScenario(
            id: "hipaa-family-spouse",
            requester: "Spouse, Adult Child, or Employer Calling for Status",
            shortLabel: "Family / Employer",
            icon: "person.2.fill",
            directive: .forwardToCounsel,
            cfrAuthority: "45 C.F.R. § 164.510(b) & § 164.508",
            clinicalTrap: "Discussing surgical complications or return-to-work restrictions with an employer or estranged spouse who is not listed on the patient's HIPAA release or actively involved in care.",
            exactSteps: [
                "Employers NEVER receive clinical details without explicit signed HIPAA authorization (only bare work-excuse dates if authorized by patient, or statutory Workers' Comp scope).",
                "Family/Friends: Only disclose information directly relevant to their involvement in the patient's care when the patient agrees or does not object (or using professional judgment if incapacitated).",
                "When in doubt—especially in contested family/divorce dynamics—confirm written HIPAA proxy designation in the chart first."
            ],
            frontDeskScript: "\"To protect patient privacy under HIPAA, I can only share clinical details with individuals authorized by the patient in writing or directly designated in the medical record.\""
        ),
        RecordReleaseScenario(
            id: "hipaa-personal-phone",
            requester: "Clinical Photos, Texting Colleagues & Ambient AI Scribes",
            shortLabel: "Phone / AI Scribe",
            icon: "iphone.gen3.radiowaves.left.and.right",
            directive: .forwardToCounsel,
            cfrAuthority: "45 C.F.R. § 164.312 (Security Rule) & § 164.502(e) (BAA Mandate)",
            clinicalTrap: "Snapping intraoperative photos on personal iCloud Photos, texting MRI screenshots via standard SMS, or pasting patient notes into a consumer AI tool without a signed Business Associate Agreement (BAA).",
            exactSteps: [
                "NEVER enter patient identifiers (name, DOB, MRN, date of surgery) into any consumer AI tool lacking an institutional HIPAA BAA.",
                "Disable iCloud Photo sync for any clinical photography—use only EMR-integrated capture (e.g., Epic Haiku/Canto) that writes zero images to local Camera Roll.",
                "Use encrypted, BAA-covered hospital messaging (not standard SMS/WhatsApp) for patient care coordination."
            ],
            frontDeskScript: "PRIVACY CHECK: Verify active BAA on file + zero PHI stored in personal device Photos/SMS/consumer cloud before capturing or transmitting clinical data."
        )
    ]

    // MARK: DEA & Controlled Substance Quick-Check Rules
    public static let deaRules: [DEARegulatoryRule] = [
        DEARegulatoryRule(
            id: "dea-form-104",
            title: "NEVER Sign DEA Form 104 (Voluntary Surrender) on the Spot",
            citation: "21 C.F.R. § 1301.52",
            summary: "DEA Diversion Investigators frequently ask physicians during unannounced clinic inspections to sign Form 104 'to clear things up quickly.' Signing voluntarily forfeits all due-process hearing rights immediately.",
            physicianAction: "Politely refuse to sign Form 104 without specialized DEA defense counsel. Voluntary surrender triggers automatic State Medical Board action, NPDB reporting, and potential OIG Medicare exclusion."
        ),
        DEARegulatoryRule(
            id: "dea-mate-act",
            title: "8-Hour MATE Act Training Requirement (DEA Renewal)",
            citation: "Consolidated Appropriations Act, 2023 (Section 1263)",
            summary: "All DEA-registered practitioners must attest to completing a one-time 8-hour training on opioid/substance use disorder treatment and management before renewing or obtaining DEA registration.",
            physicianAction: "Retain PDF certificates from accredited CME (AMA/AANS/state society) inside your Credential Vault; board-certified addiction specialists or recent graduates (<5 yrs with 8 hrs curriculum) qualify for automatic attestation."
        ),
        DEARegulatoryRule(
            id: "dea-ryan-haight",
            title: "Ryan Haight Act & Telemedicine Controlled Substance Prescribing",
            citation: "21 U.S.C. § 829(e) & DEA Temporary Telemedicine Extensions",
            summary: "Federal law restricts prescribing Schedule II–V controlled substances via telemedicine without a prior in-person medical evaluation, subject to evolving DEA federal telemedicine extensions and state-level PDMP/licensure rules.",
            physicianAction: "Verify active state medical license + state controlled substance registration in the PATIENT'S physical state at the time of telehealth visit, check state PDMP, and document telemedicine modality."
        ),
        DEARegulatoryRule(
            id: "dea-pdmp",
            title: "Mandatory State PDMP / PMP & Acute Post-Op Opioid Limits",
            citation: "State PMP Statutes (e.g., WA WAC 246-919-850 to 985)",
            summary: "Most states mandate PDMP query documentation before prescribing Schedule II–III opioids and cap initial acute post-operative quantities unless specific complex-surgery justification is charted.",
            physicianAction: "Document 'PDMP queried and reviewed on [DATE]; post-operative analgesic regimen appropriate for major surgical procedure' in every discharge summary."
        )
    ]

    // MARK: Default Starter Credential Vault Items
    public static func defaultVaultItems(referenceDate: Date = Date()) -> [CredentialVaultItem] {
        let cal = Calendar.current
        func offsetDays(_ days: Int) -> Date {
            cal.date(byAdding: .day, value: days, to: referenceDate) ?? referenceDate
        }
        return [
            CredentialVaultItem(
                id: "vault-state-license",
                title: "State Medical License (MD/DO)",
                category: .stateLicense,
                issuerOrNumber: "State Medical Commission • Biennial Renewal",
                expirationDate: offsetDays(145),
                renewalCycleNote: "Verify CME hours + mandatory Opioid/Suicide Prevention credits."
            ),
            CredentialVaultItem(
                id: "vault-dea",
                title: "DEA Registration & MATE Act",
                category: .dea,
                issuerOrNumber: "U.S. DEA • 3-Year Cycle",
                expirationDate: offsetDays(240),
                renewalCycleNote: "Confirm 8-hr MATE Act certificate on file before renewal."
            ),
            CredentialVaultItem(
                id: "vault-privileges",
                title: "Hospital Medical Staff Privileges",
                category: .privileges,
                issuerOrNumber: "Primary Surgical Center • 2-Year Reappointment",
                expirationDate: offsetDays(52),
                renewalCycleNote: "1-day lapse triggers automatic administrative OR suspension."
            ),
            CredentialVaultItem(
                id: "vault-caqh",
                title: "CAQH ProView Payer Re-Attestation",
                category: .caqh,
                issuerOrNumber: "CAQH Portal • Every 120 Days",
                expirationDate: offsetDays(24),
                renewalCycleNote: "Lapsed CAQH stalls commercial payer credentialing & claims."
            ),
            CredentialVaultItem(
                id: "vault-malpractice",
                title: "Malpractice Insurance Policy",
                category: .malpractice,
                issuerOrNumber: "Claims-Made Policy • Annual Renewal",
                expirationDate: offsetDays(185),
                renewalCycleNote: "Verify retroactive date, limits ($1M/$3M), and tail rider."
            ),
            CredentialVaultItem(
                id: "vault-board-moc",
                title: "ABMS Specialty Board / MOC",
                category: .boardCert,
                issuerOrNumber: "Specialty Board Maintenance",
                expirationDate: offsetDays(320),
                renewalCycleNote: "Track annual longitudinal assessment & case log deadlines."
            )
        ]
    }
}

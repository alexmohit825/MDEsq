import SwiftUI
import UIKit

// MARK: - MDEsq Crisp Clinical-Legal Light Design System (Pure White, Cool Mist & Royal Sapphire — Zero Rust/Dark)

public enum MDEsqTheme {
    // Clean Bright Light Surfaces (Apple Health / Executive Legal Clarity)
    public static let obsidian = Color(red: 0.953, green: 0.965, blue: 0.984)      // #F3F6FB Cool Daylight Mist Canvas
    public static let navyCard = Color(red: 1.000, green: 1.000, blue: 1.000)      // #FFFFFF Pure Crisp White Card
    public static let navyElevated = Color(red: 0.933, green: 0.953, blue: 0.980)  // #EEF3FA Soft Ice Blue Inset
    public static let slateInk = Color(red: 0.059, green: 0.090, blue: 0.165)      // #0F172A Deep Navy Ink

    // Typography Hierarchy (High-Contrast Daylight Legibility)
    public static let ivory = Color(red: 0.059, green: 0.090, blue: 0.165)         // #0F172A Primary Deep Navy Text
    public static let parchment = Color(red: 0.173, green: 0.227, blue: 0.314)     // #2C3A50 Secondary Slate Text
    public static let slateMuted = Color(red: 0.380, green: 0.443, blue: 0.533)    // #617188 Crisp Muted Subtitle
    public static let warmPaper = Color(red: 0.980, green: 0.988, blue: 1.000)     // #FAFCFF

    // Brand Primary Accent (Royal Judicial Sapphire — replaces all rust/brown)
    public static let gold = Color(red: 0.114, green: 0.306, blue: 0.847)          // #1D4ED8 Royal Cobalt / Sapphire
    public static let goldLight = Color(red: 0.145, green: 0.388, blue: 0.922)     // #2563EB Bright Sapphire
    public static let onPrimary = Color.white                                      // Pure White text on Cobalt buttons

    // Semantic Clinical-Legal Accents
    public static let emerald = Color(red: 0.020, green: 0.588, blue: 0.412)       // #059669 Crisp Surgical Emerald
    public static let emeraldSeal = Color(red: 0.016, green: 0.471, blue: 0.341)   // #047857
    public static let emeraldSoft = Color(red: 0.925, green: 0.992, blue: 0.961)   // #ECFDF5
    public static let crimson = Color(red: 0.863, green: 0.149, blue: 0.149)       // #DC2626 Crisp Alert Crimson
    public static let crimsonTrap = Color(red: 0.745, green: 0.071, blue: 0.235)   // #BE123C
    public static let crimsonSoft = Color(red: 0.996, green: 0.949, blue: 0.949)   // #FEF2F2
    public static let amber = Color(red: 0.851, green: 0.467, blue: 0.024)         // #D97706 Clean Amber Warning
    public static let amberGold = Color(red: 0.706, green: 0.325, blue: 0.035)     // #B45309
    public static let amberSoft = Color(red: 1.000, green: 0.984, blue: 0.922)     // #FFFBEB
    public static let royalBlue = Color(red: 0.114, green: 0.306, blue: 0.847)     // #1D4ED8
    public static let royalSoft = Color(red: 0.937, green: 0.965, blue: 1.000)     // #EFF6FF
    public static let purpleJudicial = Color(red: 0.427, green: 0.157, blue: 0.851)// #6D28D9
    public static let purpleSoft = Color(red: 0.961, green: 0.953, blue: 1.000)    // #F5F3FF
    public static let borderSubtle = Color(red: 0.867, green: 0.898, blue: 0.941)  // #DDE5F0 Clean Hairline Divider
}

public enum MDEsqHaptics {
    public static func impactLight() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }
    public static func impactMedium() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }
    public static func selection() {
        UISelectionFeedbackGenerator().selectionChanged()
    }
    public static func light() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }
    public static func medium() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }
    public static func success() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }
    public static func warning() {
        UINotificationFeedbackGenerator().notificationOccurred(.warning)
    }
    public static func error() {
        UINotificationFeedbackGenerator().notificationOccurred(.error)
    }
}

// MARK: - Zero-Knowledge On-Device PHI/PII Sanitizer

public enum PHISanitizer {
    public static func sanitize(_ rawText: String) -> String {
        return scrub(rawText).sanitizedText
    }

    public static func scrub(_ rawText: String) -> (sanitizedText: String, redactedCount: Int) {
        guard !rawText.isEmpty else { return ("", 0) }
        var text = rawText
        var count = 0
        let patterns: [(String, String)] = [
            ("\\b(MRN|mrn|ID|id|record\\s*#?)\\s*[:#]?\\s*\\d{4,12}\\b", "[MRN-REDACTED]"),
            ("\\b\\d{3}[-]?\\d{2}[-]?\\d{4}\\b", "[SSN-REDACTED]"),
            ("\\b(?:\\+?1[-.\\s]?)?\\(?\\d{3}\\)?[-.\\s]?\\d{3}\\)?[-.\\s]?\\d{4}\\b", "[PHONE-REDACTED]"),
            ("\\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}\\b", "[EMAIL-REDACTED]"),
            ("\\b\\d{1,2}[/\\.-]\\d{1,2}[/\\.-]\\d{2,4}\\b", "[DATE-REDACTED]"),
            ("\\b(Patient|pt|Mr\\.|Ms\\.|Mrs\\.)\\s+([A-Z][a-z]+)(\\s+[A-Z][a-z]+)?\\b", "[PATIENT-NAME-REDACTED]")
        ]
        for (pattern, replacement) in patterns {
            if let regex = try? NSRegularExpression(pattern: pattern, options: []) {
                let range = NSRange(text.startIndex..<text.endIndex, in: text)
                let matches = regex.matches(in: text, options: [], range: range)
                if !matches.isEmpty {
                    count += matches.count
                    text = regex.stringByReplacingMatches(in: text, options: [], range: range, withTemplate: replacement)
                }
            }
        }
        return (text, count)
    }
}

// MARK: - Unified Serverless Cloudflare Edge AI Client (Rule 11 — Multi-Turn & Explicit Offline Status)

public struct EdgeAIChatTurn: Codable, Hashable {
    public let role: String
    public let text: String

    public init(role: String, text: String) {
        self.role = role
        self.text = text
    }
}

public struct EdgeAIResponse: Hashable {
    public let text: String
    public let isOfflineFallback: Bool
    public let statusNote: String?

    public init(text: String, isOfflineFallback: Bool, statusNote: String? = nil) {
        self.text = text
        self.isOfflineFallback = isOfflineFallback
        self.statusNote = statusNote
    }
}

public actor MDEsqEdgeAIClient {
    public static let shared = MDEsqEdgeAIClient()
    private let workerEndpoint = URL(string: "https://mdesq.mohalex.workers.dev/api/chat")!

    public func askCopilotDetailed(
        prompt: String,
        systemContext: String? = nil,
        jurisdiction: String = "WA",
        history: [EdgeAIChatTurn] = []
    ) async -> EdgeAIResponse {
        let sanitized = PHISanitizer.sanitize(prompt)
        var request = URLRequest(url: workerEndpoint)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 20

        var payload: [String: Any] = [
            "prompt": sanitized,
            "jurisdiction": jurisdiction
        ]
        if let ctx = systemContext, !ctx.isEmpty {
            payload["systemContext"] = ctx
        }
        if !history.isEmpty {
            payload["history"] = history.suffix(10).map { turn in
                ["role": turn.role, "text": PHISanitizer.sanitize(turn.text)]
            }
        }

        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: payload)
            let (data, response) = try await URLSession.shared.data(for: request)
            if let http = response as? HTTPURLResponse {
                if http.statusCode == 200,
                   let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                   let reply = json["response"] as? String, !reply.isEmpty {
                    return EdgeAIResponse(text: reply, isOfflineFallback: false, statusNote: "Ask Esq Live (\(jurisdiction))")
                } else {
                    return EdgeAIResponse(
                        text: deterministicFallback(for: sanitized, jurisdiction: jurisdiction),
                        isOfflineFallback: true,
                        statusNote: "Offline Statutory Fallback (Edge HTTP \(http.statusCode))"
                    )
                }
            }
        } catch {
            return EdgeAIResponse(
                text: deterministicFallback(for: sanitized, jurisdiction: jurisdiction),
                isOfflineFallback: true,
                statusNote: "Offline Statutory Fallback (Network Unavailable)"
            )
        }
        return EdgeAIResponse(
            text: deterministicFallback(for: sanitized, jurisdiction: jurisdiction),
            isOfflineFallback: true,
            statusNote: "Offline Statutory Fallback"
        )
    }

    public func askCopilot(prompt: String, systemContext: String? = nil, jurisdiction: String = "WA") async -> String {
        let result = await askCopilotDetailed(prompt: prompt, systemContext: systemContext, jurisdiction: jurisdiction)
        if result.isOfflineFallback {
            return "[OFFLINE STATUTORY FALLBACK — NETWORK UNAVAILABLE]\n\n" + result.text
        }
        return result.text
    }

    private func deterministicFallback(for query: String, jurisdiction: String) -> String {
        let q = query.lowercased()
        if q.contains("tail") || q.contains("non-compete") || q.contains("contract") || q.contains("redline") || q.contains("invention") || q.contains("patent") {
            return "STATUTORY ADVISORY (RCW 49.62, ESHB 1155, RCW 49.44.140):\nUnder Washington law (RCW 49.62.020), restrictive covenants exceeding 18 months are presumptively void, 2026 L&I earnings floors are $126,858.83 (W-2) / $317,147.09 (1099), and ESHB 1155 enacts a near-total ban effective June 30, 2027. Under RCW 49.44.140, hospital clauses claiming ownership of physician inventions created on personal time without hospital resources are void. For tail insurance, require 100% hospital funding upon termination without cause."
        } else if q.contains("peer review") || q.contains("suspension") || q.contains("wmc") || q.contains("stid") {
            return "STATUTORY ADVISORY (HCQIA 42 U.S.C. § 11112 & RCW 18.130.172):\nDo not submit a resignation during an active investigation—doing so triggers mandatory, permanent NPDB reporting under 45 C.F.R. § 60.12. For WMC inquiries, respond within the 14-day Letter of Cooperation window via counsel; note that WMC STIDs are public and reportable to the NPDB, so push for Case Closure first."
        } else {
            return "STATUTORY ADVISORY (RCW 7.70.040, Watson v. Hockett, Fergen v. Sestero & WPI 105.08):\nIn Washington medical malpractice defense, adverse clinical outcomes alone do not establish negligence (WPI 105.07). A physician's reasonable choice between accepted diagnostic or treatment alternatives is protected under WPI 105.08. Document prospective clinical reasoning contemporaneously."
        }
    }
}

// MARK: - First-Hour Physician Crisis Triage Playbooks (Unique Physician Survival Engine)

public struct CrisisPlaybook: Identifiable, Hashable {
    public let id: String
    public let badge: String
    public let title: String
    public let icon: String
    public let urgencyWindow: String
    public let fatalTrap: String
    public let first60MinutesSteps: [String]
    public let verbatimScript: String
    public let statutoryAnchor: String
}

public struct CrisisPlaybookDatabase {
    public static let allPlaybooks: [CrisisPlaybook] = [
        CrisisPlaybook(
            id: "crisis-cmo-ambush",
            badge: "SCENARIO 1 • HOSPITAL ADMINISTRATION",
            title: "The Friday 4:30 PM CMO / VPMA 'Step Into My Office' Ambush",
            icon: "exclamationmark.shield.fill",
            urgencyWindow: "FIRST 30 MINUTES",
            fatalTrap: "Signing a 'voluntary leave of absence' or verbally resigning privileges on the spot to avoid a threatened investigation—which triggers an immediate, permanent NPDB Adverse Action Report under 45 C.F.R. § 60.12 with zero right to a Fair Hearing.",
            first60MinutesSteps: [
                "Listen calmly, take written notes of everyone present, and make zero clinical concessions or apologies.",
                "Refuse to sign any document, resignation, or 'voluntary abeyance' during the meeting.",
                "Demand in writing the specific Medical Staff Bylaw section being invoked and the exact patient MRNs at issue.",
                "Within 30 minutes of leaving the room, send a timestamped 'Confirming Memorandum' email to the CMO and your personal email documenting that you have NOT resigned and demand all notices in writing."
            ],
            verbatimScript: "\"I take patient safety and my clinical practice seriously. Because you are referencing medical staff governance matters, I will not make verbal statements or sign any documents today. Please provide the specific written notice, patient identifiers, and relevant Medical Staff Bylaws provisions so my counsel and I can review them properly.\"",
            statutoryAnchor: "42 U.S.C. § 11112(b) (HCQIA Notice) & 45 C.F.R. § 60.12"
        ),
        CrisisPlaybook(
            id: "crisis-catastrophic-outcome",
            badge: "SCENARIO 2 • OPERATING ROOM / ICU",
            title: "Unexpected Catastrophic Intra-Operative Complication or Death",
            icon: "Waveform.path.ecg.rectangle.fill".lowercased(),
            urgencyWindow: "FIRST 2 HOURS",
            fatalTrap: "Speculating on fault during emotional family disclosure, venting in text messages/emails to colleagues (which are 100% discoverable outside a formal Quality Committee), or going back days later to alter the EMR without a transparent Late Entry timestamp.",
            first60MinutesSteps: [
                "Deliver compassionate, factual disclosure to the family using Washington's Apology Shield (RCW 5.64.010): express sympathy and describe known objective anatomical facts, but NEVER speculate or state 'I made a mistake' before full root-cause facts are known.",
                "Dictate a calm, objective, anatomically precise Operative Note within 2 hours detailing the patient's pre-existing pathology (e.g., severe scarring, ossification), protective steps taken, and intraoperative management.",
                "Do NOT send text messages, emails, or WhatsApp messages to colleagues discussing the case—plaintiff attorneys subpoena physician cell phones directly.",
                "Notify your malpractice carrier's Risk Management hotline immediately as a 'Potential Event Report' to lock in attorney-client privilege from Day 1."
            ],
            verbatimScript: "\"I am deeply sorry that your loved one experienced this serious complication. During the procedure, we encountered severe anatomical adherence along the [structure]. Here is what we know right now and the exact clinical steps we are taking in the ICU to support their recovery.\"",
            statutoryAnchor: "RCW 5.64.010 (Apology Shield) & RCW 70.41.200 (CQIP Privilege)"
        ),
        CrisisPlaybook(
            id: "crisis-summons-served",
            badge: "SCENARIO 3 • MALPRACTICE LITIGATION",
            title: "Served With a Summons & Complaint or Notice of Intent to Sue",
            icon: "doc.badge.Alert".lowercased(),
            urgencyWindow: "FIRST 24 HOURS (20-DAY DEFAULT CLOCK)",
            fatalTrap: "Opening the patient's electronic medical record in Epic/Cerner out of curiosity after being served (which leaves an indelible audit-trail timestamp that plaintiff counsel uses at trial to accuse you of chart snooping/tampering), or assuming Hospital Risk Management represents you personally.",
            first60MinutesSteps: [
                "DO NOT OPEN THE PATIENT'S CHART IN THE EMR. Every click, hover, and view after service of process is logged in the federal audit trail and subpoenaed.",
                "Record the exact date, time, and manner of service—in Washington State (CR 4 / CR 12), you have strictly 20 days to file a formal Notice of Appearance and Answer before default judgment.",
                "Transmit the summons immediately to your malpractice insurance claims department and request an experienced medical malpractice trial partner.",
                "Create a private file marked 'CONFIDENTIAL — ATTORNEY-CLIENT PRIVILEGED PREPARED FOR DEFENSE COUNSEL' and store nothing inside the hospital EMR."
            ],
            verbatimScript: "\"I have just been served with legal process regarding [Case/Date]. Please confirm immediate assignment of my personal defense counsel and ensure a Notice of Appearance is entered well before the 20-day statutory deadline.\"",
            statutoryAnchor: "RCW 7.70.100 & Wash. Super. Ct. Civ. R. 12(a)"
        ),
        CrisisPlaybook(
            id: "crisis-fact-witness-subpoena",
            badge: "SCENARIO 4 • SUBPOENA / DEPOSITION TRAP",
            title: "Subpoenaed as a 'Non-Party Treating Physician' or Fact Witness",
            icon: "person.crop.circle.badge.exclamationmark",
            urgencyWindow: "BEFORE ANY ATTORNEY PHONE CALL",
            fatalTrap: "Agreeing to an 'informal 15-minute phone chat' with a plaintiff's lawyer or testifying at a deposition without your own defense lawyer because 'I'm not the one being sued.' Over 35% of unrepresented treating physicians are added as named defendants right after their fact-witness deposition.",
            first60MinutesSteps: [
                "Never speak informally to a plaintiff's attorney or outside investigator—doing so without patient authorization or court order also violates HIPAA and RCW 70.02 (Berger v. Sonneland).",
                "Forward the subpoena to your malpractice insurer immediately; your policy covers providing an attorney to represent and prepare you at any deposition arising from your clinical care.",
                "Demand expert/professional witness preparation and have your attorney limit examination strictly to your documented dates of care.",
                "Refuse to offer standard-of-care criticisms against co-treating physicians on the record."
            ],
            verbatimScript: "\"Pursuant to HIPAA (45 C.F.R. § 164.512) and Washington health care confidentiality law (RCW 70.02 / Berger v. Sonneland), I cannot discuss any patient's care informally. Please direct all subpoenas and scheduling requests to my legal counsel.\"",
            statutoryAnchor: "RCW 70.02.020 & Berger v. Sonneland, 144 Wash. 2d 91"
        ),
        CrisisPlaybook(
            id: "crisis-fitness-for-duty",
            badge: "SCENARIO 5 • WEAPONIZED WELLNESS",
            title: "Coerced 'Fitness for Duty' / Psychiatric or Cognitive Evaluation",
            icon: "brain.head.profile",
            urgencyWindow: "WITHIN 48 HOURS OF DIRECTIVE",
            fatalTrap: "Blindly submitting to an administration-selected psychiatric evaluation in response to a disagreement over OR block time, nursing staffing, or whistleblowing—allowing the hospital to sideline you indefinitely without granting a Fair Hearing under the Bylaws.",
            first60MinutesSteps: [
                "Demand in writing the specific, objective, witnessed clinical impairment behaviors required by the Medical Staff Bylaws to trigger a Fitness for Duty evaluation.",
                "If the referral followed your escalation of patient safety or staffing concerns, formally invoke Washington Whistleblower Protection (RCW 70.41.200 / RCW 43.70.075) in writing.",
                "Never sign an unrestricted HIPAA release allowing an evaluator to hand raw psychological test notes directly to hospital executives.",
                "Negotiate via legal counsel for any evaluation to be conducted by a mutually agreed, independent academic center with strict confidentiality boundaries."
            ],
            verbatimScript: "\"Through counsel, I request the specific written factual basis and Medical Staff Bylaw provision authorizing this referral. Please note that on [Date], I formally escalated patient safety concerns regarding OR staffing, and any retaliatory misuse of wellness procedures violates RCW 70.41.200.\"",
            statutoryAnchor: "42 U.S.C. § 12112(d)(4)(A) (ADA) & RCW 70.41.200"
        ),
        CrisisPlaybook(
            id: "crisis-ip-invention-seizure",
            badge: "SCENARIO 6 • PHYSICIAN INVENTOR & IP RIGHTS",
            title: "Hospital Claiming Ownership of Your Medical Device, Software, or App",
            icon: "cpu.fill",
            urgencyWindow: "BEFORE SIGNING OR DISCLOSING IP",
            fatalTrap: "Signing an employment agreement or conflict disclosure that assigns 'all healthcare-related software, algorithms, or medical devices conceived during the Period of Employment' to the health system.",
            first60MinutesSteps: [
                "Invoke Washington RCW 49.44.140: By statute, any employment provision requiring you to assign an invention developed entirely on your own time without using hospital equipment, supplies, or trade secrets is VOID AND UNENFORCEABLE unless it relates directly to the hospital's actual R&D.",
                "Build, code, and test all personal medical apps, AI tools, and device CAD files strictly on personal hardware, personal Wi-Fi/cellular, and outside scheduled clinical hours.",
                "Attach a mandatory 'Schedule A — Excluded Prior & Independent Inventions' exhibit to your employment contract.",
                "Require the hospital to provide the statutory written notification mandated by RCW 49.44.140(3)."
            ],
            verbatimScript: "\"Pursuant to Washington RCW 49.44.140, any software, educational platform, or device developed entirely on my personal time and personal equipment without Hospital resources remains my exclusive intellectual property and is excluded from Section [X].\"",
            statutoryAnchor: "Washington RCW 49.44.140 (Employee Inventions Statute)"
        ),
        CrisisPlaybook(
            id: "crisis-dea-form-104",
            badge: "SCENARIO 7 • FEDERAL DEA DIVERSION",
            title: "DEA Diversion Investigator Arrives Unannounced (Form 104 Trap)",
            icon: "cross.vial.fill",
            urgencyWindow: "IMMEDIATE — DO NOT SIGN ANYTHING",
            fatalTrap: "Signing DEA Form 104 ('Voluntary Surrender of Controlled Substances Privileges') on the spot because an investigator says 'it will keep things simple.' Voluntary surrender permanently waives your administrative hearing rights and triggers an automatic cascade to your State Medical Board, NPDB, and OIG Medicare exclusion.",
            first60MinutesSteps: [
                "Remain courteous and professional, verify the investigator's badge/credentials, and request their business card and any written Administrative Inspection Warrant (AIW) or Notice of Inspection (DEA Form 82).",
                "DO NOT SIGN DEA Form 104 (Voluntary Surrender) or give a recorded/written narrative statement without specialized DEA defense counsel present.",
                "Contact a healthcare regulatory / DEA defense attorney immediately before consenting to any voluntary interview or record seizure beyond a valid warrant.",
                "Keep a complete photocopy/inventory receipt (DEA Form 12) of every single document or log taken from the clinic."
            ],
            verbatimScript: "\"I fully respect your official duties and intend to comply with all federal laws. However, on advice of counsel, I cannot sign DEA Form 104 or provide a substantive interview until my healthcare regulatory attorney is present. Please provide a copy of your written Notice of Inspection or warrant so my counsel can coordinate promptly.\"",
            statutoryAnchor: "21 C.F.R. § 1301.52 & 21 U.S.C. § 880 (Administrative Inspections)"
        ),
        CrisisPlaybook(
            id: "crisis-payer-p2p-nsa",
            badge: "SCENARIO 8 • PAYER DENIAL & NO SURPRISES ACT",
            title: "Hostile Payer Peer-to-Peer Denial or Severe Out-of-Network Underpayment",
            icon: "dollarsign.arrow.circlepath",
            urgencyWindow: "30-BUSINESS-DAY FEDERAL IDR CLOCK",
            fatalTrap: "Arguing clinically with an unqualified payer reviewer without putting their medical license and non-matching specialty on the record—or missing the strict 30-business-day No Surprises Act Open Negotiation window, which permanently forfeits Federal IDR recovery.",
            first60MinutesSteps: [
                "At the start of any Peer-to-Peer call, require the insurer's physician to state their full name, state license number, exact ABMS board specialty, and whether they actively perform the procedure.",
                "Document verbatim if the reviewer lacks matching subspecialty training (e.g., retired non-surgical reviewer denying complex spine/neurosurgery) to strengthen an expedited External IRO appeal.",
                "For out-of-network emergency or ancillary underpayments under the No Surprises Act, log the exact EOB initial payment date immediately—you have strictly 30 business days to send Formal Open Negotiation Notice.",
                "Use the MDEsq Regulatory → NSA / Payer calculator to track the 30-business-day negotiation cutoff and the 4-business-day Federal IDR filing window."
            ],
            verbatimScript: "\"For the permanent medical record, please state your full name, state medical license number, exact board specialty, and the specific Clinical Policy Bulletin line supporting this denial. Please issue the written adverse determination within 24 hours for expedited External IRO review.\"",
            statutoryAnchor: "45 C.F.R. § 149.510 (No Surprises Act IDR) & 29 C.F.R. § 2560.503-1 (ERISA)"
        )
    ]
}

// MARK: - Statutory Reference Models

public struct LegalStatute: Identifiable, Hashable {
    public let id: String
    public let code: String
    public let jurisdiction: String
    public let title: String
    public let summary: String
    public let keyProvisions: [String]
    public let clinicalImpact: String
}

public struct StatutoryDatabase {
    public static let allStatutes: [LegalStatute] = [
        LegalStatute(
            id: "wa-rcw-49-62",
            code: "RCW 49.62",
            jurisdiction: "WA",
            title: "Washington Non-Compete Act",
            summary: "Governs restrictive covenants in Washington State. For employees and independent contractors, strict earnings thresholds, mandatory pre-acceptance written disclosure, and maximum 18-month duration ceilings apply.",
            keyProvisions: [
                "RCW 49.62.020(1)(a): Must disclose all non-compete terms in writing no later than the acceptance of the offer of employment.",
                "RCW 49.62.020(1)(b): Restrictive covenants void for employees earning below WA L&I annual threshold (2026: $126,858.83 for W-2 employees; $317,147.09 for 1099 contractors).",
                "RCW 49.62.020(1)(c): If employee is laid off or terminated without cause, covenant is void unless employer pays full base salary compensation throughout the restricted duration.",
                "RCW 49.62.020(2): Restrictive covenants exceeding 18 months in duration are presumptively unreasonable and void.",
                "RCW 49.62.080: Mandatory statutory damages ($5,000 or actual damages) plus reasonable attorney fees and costs awarded to physician if covenant violates the statute.",
                "ESHB 1155 (Effective June 30, 2027): Enacts a near-total ban on Washington non-compete covenants for employees and independent contractors."
            ],
            clinicalImpact: "Enables physicians to defeat overbroad geographic and temporal hospital non-competes. A health system attempting to enforce a non-compliant covenant faces mandatory attorney fee liability."
        ),
        LegalStatute(
            id: "wa-rcw-49-44-140",
            code: "RCW 49.44.140",
            jurisdiction: "WA",
            title: "Physician & Employee Invention Protection Act",
            summary: "Protects physician-inventors and software creators from overreaching hospital intellectual property seizure clauses.",
            keyProvisions: [
                "RCW 49.44.140(1): Any employment contract provision requiring an employee to assign rights to an invention for which no employer equipment, supplies, facilities, or trade secret information was used, and which was developed entirely on the employee's own time, is AGAINST PUBLIC POLICY AND VOID.",
                "RCW 49.44.140(3): Employer must provide written notice at the time of contracting that the agreement does not apply to inventions protected under RCW 49.44.140."
            ],
            clinicalImpact: "Shields physicians who build independent medical apps, surgical instruments, or clinical algorithms on their own time and personal devices from hospital IP confiscation."
        ),
        LegalStatute(
            id: "wa-rcw-7-70",
            code: "RCW 7.70",
            jurisdiction: "WA",
            title: "Actions for Injuries Resulting from Health Care",
            summary: "Exclusive statutory scheme governing all medical malpractice and informed consent actions in Washington State.",
            keyProvisions: [
                "RCW 7.70.030: Plaintiff must establish injury resulted from failure to follow standard of care, lack of informed consent, or promise that injury would not occur.",
                "RCW 7.70.040: Standard of care requires plaintiff to prove healthcare provider failed to exercise the degree of care, skill, and learning expected of a reasonably prudent healthcare provider in that profession acting in the same or similar circumstances.",
                "RCW 7.70.050: Informed consent requires disclosure of material risks that a reasonably prudent person in the patient's position would attach significance to in deciding whether to submit to the treatment.",
                "RCW 7.70.060: Written consent forms meeting statutory criteria create a rebuttable presumption of valid informed consent."
            ],
            clinicalImpact: "Protects surgeons from outcome-based liability. Incidental complications (such as incidental durotomy during revision spine decompression) do not constitute negligence without independent standard-of-care breach."
        ),
        LegalStatute(
            id: "wa-rcw-5-64-010",
            code: "RCW 5.64.010",
            jurisdiction: "WA",
            title: "Benevolent Gestures & Apology Inadmissibility Shield",
            summary: "Governs post-complication communications with patients and families within 30 days of discovery.",
            keyProvisions: [
                "RCW 5.64.010(1): Statements, affirmations, gestures, or conduct expressing apology, fault, sympathy, commiseration, condolence, compassion, or benevolence made by a health care provider to a patient or family within 30 days are INADMISSIBLE as evidence of liability in a civil action."
            ],
            clinicalImpact: "Allows physicians to communicate empathetically and humanely with patients and families immediately after an unanticipated surgical complication without creating a trial admission."
        ),
        LegalStatute(
            id: "wa-rcw-18-130",
            code: "RCW 18.130",
            jurisdiction: "WA",
            title: "Uniform Disciplinary Act (UDA)",
            summary: "Governs professional discipline, investigations, and board proceedings across all Washington health commissions, including the Washington Medical Commission (WMC).",
            keyProvisions: [
                "RCW 18.130.080: Initiation of complaints and case review.",
                "RCW 18.130.172: Stipulation to Informal Disposition (STID) allows resolution without a finding of unprofessional conduct.",
                "RCW 18.130.180(8): Failure to cooperate with an investigation constitutes unprofessional conduct.",
                "RCW 18.130.160: Permissible sanctions upon formal finding of unprofessional conduct."
            ],
            clinicalImpact: "Provides statutory mechanism (STID under RCW 18.130.172) to settle board inquiries without public findings or admission of clinical misconduct."
        ),
        LegalStatute(
            id: "fed-hcqia",
            code: "42 U.S.C. § 11101 et seq.",
            jurisdiction: "Federal",
            title: "Health Care Quality Improvement Act (HCQIA)",
            summary: "Federal statute establishing peer review immunity, standards for fair hearings, and the National Practitioner Data Bank (NPDB).",
            keyProvisions: [
                "42 U.S.C. § 11112(a): Immunity requires peer review action taken in reasonable belief of furthering quality health care, after reasonable effort to obtain facts, adequate notice and hearing, and reasonable belief that action was warranted.",
                "42 U.S.C. § 11112(b): Minimum standards for notice, right to hearing, right to counsel, right to call witnesses, and impartial tribunal.",
                "42 U.S.C. § 11112(c): Summary suspension exception requires reasonable belief that failure to act may result in imminent danger to the health of any individual.",
                "45 C.F.R. § 60.12: Mandatory NPDB reporting for clinical privileges actions adversely affecting privileges for more than 30 days, or resignation while under investigation."
            ],
            clinicalImpact: "Establishes the critical 30-day summary suspension deadline and due-process standards to defeat sham peer reviews."
        ),
        LegalStatute(
            id: "fed-stark-law",
            code: "42 U.S.C. § 1395nn",
            jurisdiction: "Federal",
            title: "Physician Self-Referral Law (Stark Law)",
            summary: "Prohibits physician referrals for designated health services (DHS) payable by Medicare/Medicaid to entities with which the physician has a financial relationship, unless a statutory exception applies.",
            keyProvisions: [
                "42 C.F.R. § 411.357(c): Bona fide employment relationships exception requiring compensation within Fair Market Value (FMV), commercially reasonable terms, and compensation not determined by volume or value of referrals.",
                "42 C.F.R. § 411.357(p): Fair Market Value compensation exception.",
                "Special Rule for Productivity Bonuses: wRVU productivity formulas permitted if based solely on personally performed physician services."
            ],
            clinicalImpact: "Governs physician salary caps, conversion factors, and compensation models. Total cash compensation above the 90th percentile triggers regulatory FMV audit risk."
        ),
        LegalStatute(
            id: "fed-emtala",
            code: "42 U.S.C. § 1395dd",
            jurisdiction: "Federal",
            title: "Emergency Medical Treatment & Active Labor Act (EMTALA)",
            summary: "Federal anti-dumping and reverse-dumping mandate governing ED medical screening exams, stabilizing transfers, and on-call specialist obligations.",
            keyProvisions: [
                "42 U.S.C. § 1395dd(c): Unstabilized transfers require individualized signed physician certification that transfer benefits outweigh transport risks.",
                "42 U.S.C. § 1395dd(g): Receiving hospitals with specialized capabilities and capacity MUST accept appropriate unstabilized transfers regardless of payer.",
                "42 U.S.C. § 1395dd(d)(1)(B): Personal physician civil monetary penalties exceed $129,233 per violation and are excluded from malpractice insurance."
            ],
            clinicalImpact: "Protects on-call surgeons from uninsured personal federal CMPs by clarifying mandatory acceptance vs. legally permissible lateral/capacity declinations."
        ),
        LegalStatute(
            id: "fed-nsa-idr",
            code: "45 C.F.R. § 149.510",
            jurisdiction: "Federal",
            title: "No Surprises Act — Federal IDR & Open Negotiation",
            summary: "Establishes federal out-of-network reimbursement dispute resolution and strict business-day deadlines for private-practice physicians.",
            keyProvisions: [
                "45 C.F.R. § 149.510(b)(1): Strict 30-business-day Open Negotiation window from initial payment or notice of denial.",
                "45 C.F.R. § 149.510(b)(2): Strict 4-business-day window to initiate Federal IDR after Open Negotiation closes.",
                "45 C.F.R. § 149.140(d): Plans must disclose Qualifying Payment Amount (QPA) and methodology upon request."
            ],
            clinicalImpact: "Prevents private-practice physicians from forfeiting six-figure out-of-network reimbursements due to missed federal business-day clocks."
        ),
        LegalStatute(
            id: "fed-aks-fca",
            code: "42 U.S.C. § 1320a-7b",
            jurisdiction: "Federal",
            title: "Anti-Kickback Statute (AKS) & False Claims Act (FCA)",
            summary: "Criminal and civil federal statutes prohibiting remuneration for federal healthcare referrals and fraudulent Medicare/Medicaid billing (including overlapping surgery and split/shared violations).",
            keyProvisions: [
                "42 C.F.R. § 1001.952(d): Personal Services & Management Contracts Safe Harbor requires advance written 1-year term, set-in-advance FMV rate, and documented deliverables.",
                "CMS Manual Ch. 12 § 100.1.2: Prohibits concurrent critical/key portions during overlapping surgeries.",
                "31 U.S.C. § 3729: Treble damages plus per-claim statutory penalties for false Medicare claims."
            ],
            clinicalImpact: "Shields surgeons during device-company consulting, medical directorships, two-room OR scheduling, and PA/NP split-shared E/M billing."
        ),
        LegalStatute(
            id: "fed-cures-hipaa",
            code: "45 C.F.R. Parts 164 & 171",
            jurisdiction: "Federal",
            title: "HIPAA Privacy Rule & 21st Century Cures Info-Blocking",
            summary: "Governs lawful release of patient records (subpoenas vs. court orders), BAA mandates for devices/AI tools, and the ONC Preventing Harm Exception for sensitive results.",
            keyProvisions: [
                "45 C.F.R. § 164.512(e): Prohibits releasing records on a bare attorney subpoena without patient auth, court order, or qualified protective assurances.",
                "45 C.F.R. § 171.201: Permits individualized temporary portal hold only when immediate release poses a documented Preventing Harm clinical risk."
            ],
            clinicalImpact: "Prevents front-desk subpoena breaches, improper police disclosures, and federal information-blocking citations."
        )
    ]
}

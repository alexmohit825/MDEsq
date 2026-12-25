import SwiftUI
import UserNotifications

// MARK: - Unified Physician Regulatory Command Tab (Tab 5)
// Houses: Stark / FMV · EMTALA · NSA / Payer · AKS / Billing · HIPAA / DEA · 365-Day Credential Vault

enum RegulatorySubmodule: String, CaseIterable, Identifiable {
    case starkFMV = "Stark / FMV"
    case emtala = "EMTALA"
    case nsaPayer = "NSA / Payer"
    case aksBilling = "AKS / Billing"
    case hipaaDEA = "HIPAA / DEA"
    case vault = "Vault"

    var id: String { rawValue }

    var symbolName: String {
        switch self {
        case .starkFMV: return "chart.bar.xaxis"
        case .emtala: return "cross.case.fill"
        case .nsaPayer: return "dollarsign.arrow.circlepath"
        case .aksBilling: return "exclamationmark.triangle.fill"
        case .hipaaDEA: return "lock.shield.fill"
        case .vault: return "calendar.badge.clock"
        }
    }
}

struct RegulatorySuiteView: View {
    @State private var activeSubmodule: RegulatorySubmodule = .starkFMV
    @State private var copiedToast: String? = nil

    // MARK: EMTALA Interactive State
    @State private var emtalaInput = EMTALADecisionInput()

    // MARK: No Surprises Act (NSA) Interactive State
    @State private var nsaInitialPaymentDate: Date = Calendar.current.date(byAdding: .day, value: -14, to: Date()) ?? Date()
    @State private var nsaBilledAmount: Double = 28500
    @State private var nsaPaidAmount: Double = 4200

    // MARK: AKS / OR Billing State (Persisted Checklists)
    @State private var selectedAKSID: String = RegulatoryEngine.aksAuditScenarios[0].id
    @State private var checkedAKSSteps: Set<String> = []
    private let aksStorageKey = "mdesq_aks_checked_steps_v1"

    // MARK: HIPAA & Subpoena Matrix State
    @State private var selectedHIPAAID: String = RegulatoryEngine.recordReleaseScenarios[0].id

    // MARK: 365-Day Credential & Renewal Vault State (Persisted to UserDefaults)
    @State private var vaultItems: [CredentialVaultItem] = []
    @State private var showAddCredentialSheet: Bool = false
    @State private var editingCredential: CredentialVaultItem? = nil
    @State private var notificationStatusBanner: String? = nil
    private let vaultStorageKey = "mdesq_credential_vault_v1"

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                MDEsqTheme.obsidian.ignoresSafeArea()

                VStack(spacing: 0) {
                    submoduleSwitcherBar

                    if activeSubmodule == .starkFMV {
                        FMVCalculatorView(embeddedInRegulatorySuite: true)
                    } else {
                        ScrollView {
                            VStack(alignment: .leading, spacing: 14) {
                                switch activeSubmodule {
                                case .starkFMV:
                                    EmptyView()
                                case .emtala:
                                    emtalaModuleView
                                case .nsaPayer:
                                    nsaPayerModuleView
                                case .aksBilling:
                                    aksBillingModuleView
                                case .hipaaDEA:
                                    hipaaDEAModuleView
                                case .vault:
                                    credentialVaultModuleView
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.top, 12)
                            .padding(.bottom, 30)
                        }
                    }
                }

                if let toast = copiedToast {
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.seal.fill")
                        Text(toast)
                            .font(.caption.weight(.bold))
                    }
                    .foregroundStyle(Color.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(MDEsqTheme.slateInk)
                    .clipShape(Capsule())
                    .padding(.bottom, 16)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .navigationTitle("Physician Regulatory")
            .navigationBarTitleDisplayMode(.inline)
            .mdesqGlobalToolbar()
            .onAppear {
                loadPersistedState()
            }
            .sheet(isPresented: $showAddCredentialSheet) {
                CredentialEditorSheet(existingItem: nil) { newItem in
                    vaultItems.append(newItem)
                    vaultItems.sort { $0.expirationDate < $1.expirationDate }
                    saveVaultItems()
                    scheduleNotificationsForVault()
                }
                .preferredColorScheme(.light)
            }
            .sheet(item: $editingCredential) { item in
                CredentialEditorSheet(existingItem: item) { updated in
                    if let idx = vaultItems.firstIndex(where: { $0.id == updated.id }) {
                        vaultItems[idx] = updated
                    }
                    vaultItems.sort { $0.expirationDate < $1.expirationDate }
                    saveVaultItems()
                    scheduleNotificationsForVault()
                }
                .preferredColorScheme(.light)
            }
        }
    }

    // MARK: - Top Horizontal Submodule Pill Switcher
    private var submoduleSwitcherBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(RegulatorySubmodule.allCases) { mod in
                    let isSelected = activeSubmodule == mod
                    Button {
                        MDEsqHaptics.selection()
                        withAnimation(.easeInOut(duration: 0.18)) {
                            activeSubmodule = mod
                        }
                    } label: {
                        HStack(spacing: 5) {
                            Image(systemName: mod.symbolName)
                                .font(.system(size: 11, weight: .bold))
                            Text(mod.rawValue)
                                .font(.system(size: 12, weight: .bold))
                            if mod == .vault {
                                let urgentCount = vaultItems.filter { $0.urgency() == .expired || $0.urgency() == .critical }.count
                                if urgentCount > 0 {
                                    Text("\(urgentCount)")
                                        .font(.system(size: 9.5, weight: .black, design: .monospaced))
                                        .padding(.horizontal, 5)
                                        .padding(.vertical, 1)
                                        .background(isSelected ? Color.white : MDEsqTheme.crimson)
                                        .foregroundStyle(isSelected ? MDEsqTheme.crimson : Color.white)
                                        .clipShape(Capsule())
                                }
                            }
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(isSelected ? MDEsqTheme.gold : MDEsqTheme.navyCard)
                        .foregroundStyle(isSelected ? Color.white : MDEsqTheme.ivory)
                        .clipShape(Capsule())
                        .overlay(
                            Capsule()
                                .stroke(isSelected ? MDEsqTheme.gold : MDEsqTheme.borderSubtle, lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
        }
        .background(MDEsqTheme.navyCard)
        .overlay(
            Rectangle()
                .fill(MDEsqTheme.borderSubtle)
                .frame(height: 1),
            alignment: .bottom
        )
    }

    // MARK: - 1. EMTALA On-Call & Transfer Shield
    private var emtalaModuleView: some View {
        let result = RegulatoryEngine.evaluateEMTALA(emtalaInput)
        let accent: Color = {
            switch result.riskLevel {
            case .criticalViolation: return MDEsqTheme.crimson
            case .conditionalCompliance: return MDEsqTheme.amber
            case .legallyPermissible: return MDEsqTheme.emerald
            }
        }()

        return VStack(alignment: .leading, spacing: 14) {
            // Interactive Controls Card
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Label("42 U.S.C. § 1395dd • EMTALA ON-CALL SHIELD", systemImage: "cross.case.fill")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .foregroundStyle(MDEsqTheme.gold)
                    Spacer()
                    Text("2:00 AM TRIAGE")
                        .font(.system(size: 9.5, weight: .black, design: .monospaced))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(MDEsqTheme.crimsonSoft)
                        .foregroundStyle(MDEsqTheme.crimson)
                        .clipShape(Capsule())
                }

                Picker("Clinical Role", selection: $emtalaInput.role) {
                    ForEach(EMTALARole.allCases) { role in
                        Text(role.rawValue).tag(role)
                    }
                }
                .pickerStyle(.segmented)

                VStack(spacing: 8) {
                    Toggle("Dedicated Emergency Dept. Presentation", isOn: $emtalaInput.isDedicatedED)
                    Toggle("Emergency Medical Condition Stabilized", isOn: $emtalaInput.isEmergencyStabilized)
                    if emtalaInput.role == .receiving {
                        Toggle("Your Hospital Has Specialized Capability & Capacity", isOn: $emtalaInput.hasCapacityAndCapability)
                        Toggle("Lateral Transfer (Referring Has Same Specialty)", isOn: $emtalaInput.isLateralTransfer)
                    }
                }
                .font(.footnote.weight(.semibold))
                .foregroundStyle(MDEsqTheme.ivory)
                .tint(MDEsqTheme.gold)
            }
            .padding(16)
            .background(MDEsqTheme.navyCard)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(MDEsqTheme.borderSubtle, lineWidth: 1)
            )

            // Live Statutory Verdict Card
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 8) {
                    Circle().fill(accent).frame(width: 9, height: 9)
                    Text(result.riskLevel.rawValue)
                        .font(.system(size: 10.5, weight: .black, design: .monospaced))
                        .foregroundStyle(accent)
                    Spacer()
                }

                Text(result.headline)
                    .font(.system(size: 17, weight: .bold, design: .serif))
                    .foregroundStyle(MDEsqTheme.ivory)

                Text(result.statutoryRule)
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundStyle(MDEsqTheme.gold)

                VStack(alignment: .leading, spacing: 4) {
                    Text("PERSONAL PHYSICIAN EXPOSURE (UNINSURED)")
                        .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                        .foregroundStyle(MDEsqTheme.crimson)
                    Text(result.personalPenaltyExposure)
                        .font(.caption)
                        .foregroundStyle(MDEsqTheme.parchment)
                }
                .padding(11)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(MDEsqTheme.crimsonSoft)
                .clipShape(RoundedRectangle(cornerRadius: 10))

                VStack(alignment: .leading, spacing: 7) {
                    Text("STATUTORY ACTION DIRECTIVES")
                        .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                        .foregroundStyle(MDEsqTheme.emerald)
                    ForEach(Array(result.actionSteps.enumerated()), id: \.offset) { idx, step in
                        HStack(alignment: .top, spacing: 8) {
                            Text("\(idx + 1).")
                                .font(.system(size: 11, weight: .bold, design: .monospaced))
                                .foregroundStyle(MDEsqTheme.gold)
                            Text(step)
                                .font(.footnote)
                                .foregroundStyle(MDEsqTheme.ivory)
                        }
                    }
                }

                // Copyable EMTALA SmartPhrase
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("PROTECTIVE EMR / TRANSFER NOTE SMARTPHRASE")
                            .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                            .foregroundStyle(MDEsqTheme.gold)
                        Spacer()
                        Button {
                            copyToClipboard(result.emrSmartPhrase, label: "Copied EMTALA SmartPhrase")
                        } label: {
                            Label("Copy", systemImage: "doc.on.doc")
                                .font(.caption2.weight(.bold))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(MDEsqTheme.royalSoft)
                                .foregroundStyle(MDEsqTheme.gold)
                                .clipShape(Capsule())
                        }
                    }
                    Text(result.emrSmartPhrase)
                        .font(.system(size: 12.5, design: .monospaced))
                        .foregroundStyle(MDEsqTheme.ivory)
                        .padding(11)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(MDEsqTheme.navyElevated)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }
            }
            .padding(16)
            .background(MDEsqTheme.navyCard)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(accent.opacity(0.45), lineWidth: 1.5)
            )
        }
    }

    // MARK: - 2. No Surprises Act (NSA) Federal IDR & Payer Peer-to-Peer Engine
    private var nsaPayerModuleView: some View {
        let calc = RegulatoryEngine.computeNSADeadlines(
            initialPaymentDate: nsaInitialPaymentDate,
            billedAmount: Int(nsaBilledAmount),
            insurerPaidAmount: Int(nsaPaidAmount)
        )
        let dateFmt: DateFormatter = {
            let f = DateFormatter()
            f.dateStyle = .medium
            return f
        }()

        return VStack(alignment: .leading, spacing: 14) {
            // Private-Practice NSA Business-Day Calculator
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Label("NO SURPRISES ACT • PRIVATE PRACTICE IDR", systemImage: "dollarsign.arrow.circlepath")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .foregroundStyle(MDEsqTheme.gold)
                    Spacer()
                    Text(calc.statusLabel)
                        .font(.system(size: 9.5, weight: .black, design: .monospaced))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(calc.isExpired || calc.isUrgent ? MDEsqTheme.crimsonSoft : MDEsqTheme.emeraldSoft)
                        .foregroundStyle(calc.isExpired || calc.isUrgent ? MDEsqTheme.crimson : MDEsqTheme.emerald)
                        .clipShape(Capsule())
                }

                Text("Federal IDR Business-Day Deadline Engine")
                    .font(.system(size: 18, weight: .bold, design: .serif))
                    .foregroundStyle(MDEsqTheme.ivory)

                DatePicker(
                    "Initial EOB Payment / Denial Date",
                    selection: $nsaInitialPaymentDate,
                    displayedComponents: .date
                )
                .font(.footnote.weight(.semibold))
                .foregroundStyle(MDEsqTheme.ivory)
                .tint(MDEsqTheme.gold)

                NSAIDRTimelineRunwayView(
                    businessDaysRemainingOpenNeg: calc.businessDaysRemainingOpenNeg,
                    isExpired: calc.isExpired
                )

                // Key Statutory Dates Grid
                HStack(spacing: 10) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("30-BUS-DAY OPEN NEG")
                            .font(.system(size: 9, weight: .bold, design: .monospaced))
                            .foregroundStyle(MDEsqTheme.amber)
                        Text(dateFmt.string(from: calc.openNegotiationDeadline))
                            .font(.system(size: 14, weight: .black, design: .monospaced))
                            .foregroundStyle(MDEsqTheme.ivory)
                        Text("Send notice on/before")
                            .font(.caption2)
                            .foregroundStyle(MDEsqTheme.slateMuted)
                    }
                    .padding(11)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(MDEsqTheme.navyElevated)
                    .clipShape(RoundedRectangle(cornerRadius: 10))

                    VStack(alignment: .leading, spacing: 3) {
                        Text("+4-BUS-DAY IDR CLIFF")
                            .font(.system(size: 9, weight: .bold, design: .monospaced))
                            .foregroundStyle(MDEsqTheme.crimson)
                        Text(dateFmt.string(from: calc.idrInitiationDeadline))
                            .font(.system(size: 14, weight: .black, design: .monospaced))
                            .foregroundStyle(MDEsqTheme.crimson)
                        Text("1 day late = forfeited")
                            .font(.caption2)
                            .foregroundStyle(MDEsqTheme.slateMuted)
                    }
                    .padding(11)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(MDEsqTheme.crimsonSoft)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }

                // Financial Shortfall Sliders
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Billed Out-of-Network Charge")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(MDEsqTheme.parchment)
                        Spacer()
                        Text("$\(Int(nsaBilledAmount).formatted())")
                            .font(.system(size: 13, weight: .bold, design: .monospaced))
                            .foregroundStyle(MDEsqTheme.ivory)
                    }
                    Slider(value: $nsaBilledAmount, in: 1000...120000, step: 500)
                        .tint(MDEsqTheme.gold)

                    HStack {
                        Text("Insurer Initial Payment (QPA Offer)")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(MDEsqTheme.parchment)
                        Spacer()
                        Text("$\(Int(nsaPaidAmount).formatted()) (\(calc.paidPercentOfBilled)%)")
                            .font(.system(size: 13, weight: .bold, design: .monospaced))
                            .foregroundStyle(MDEsqTheme.crimson)
                    }
                    Slider(value: $nsaPaidAmount, in: 0...max(1000, nsaBilledAmount), step: 250)
                        .tint(MDEsqTheme.crimson)

                    HStack {
                        Text("DISPUTED IDR SHORTFALL")
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .foregroundStyle(MDEsqTheme.gold)
                        Spacer()
                        Text("$\(calc.paymentShortfall.formatted())")
                            .font(.system(size: 18, weight: .black, design: .monospaced))
                            .foregroundStyle(MDEsqTheme.emerald)
                    }
                    .padding(.top, 4)
                }

                // Copyable Formal Open Negotiation Notice
                Button {
                    copyToClipboard(calc.openNegotiationNoticeTemplate, label: "Copied Formal Open Negotiation Notice")
                } label: {
                    Label("Copy Formal Open Negotiation Notice (45 C.F.R. § 149.510)", systemImage: "doc.on.doc.fill")
                        .font(.caption.weight(.bold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(MDEsqTheme.gold)
                        .foregroundStyle(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 11))
                }
            }
            .padding(16)
            .background(MDEsqTheme.navyCard)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(MDEsqTheme.borderSubtle, lineWidth: 1)
            )

            // Payer Peer-to-Peer Denial Leverage Card
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Label("PAYER PEER-TO-PEER STATUTORY LEVERAGE", systemImage: "phone.badge.checkmark")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .foregroundStyle(MDEsqTheme.gold)
                    Spacer()
                    Button {
                        let fullScript = RegulatoryEngine.peerToPeerDemands
                            .map { "STEP \($0.stepNumber) (\($0.title)): \($0.demandQuestion)" }
                            .joined(separator: "\n\n")
                        copyToClipboard(fullScript, label: "Copied Peer-to-Peer Scripts")
                    } label: {
                        Label("Copy All", systemImage: "doc.on.doc")
                            .font(.caption2.weight(.bold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(MDEsqTheme.royalSoft)
                            .foregroundStyle(MDEsqTheme.gold)
                            .clipShape(Capsule())
                    }
                }

                Text("Force Insurer Reviewers Onto the Permanent Record")
                    .font(.system(size: 17, weight: .bold, design: .serif))
                    .foregroundStyle(MDEsqTheme.ivory)

                ForEach(RegulatoryEngine.peerToPeerDemands) { item in
                    VStack(alignment: .leading, spacing: 5) {
                        HStack {
                            Text("STEP \(item.stepNumber)")
                                .font(.system(size: 9.5, weight: .black, design: .monospaced))
                                .padding(.horizontal, 7)
                                .padding(.vertical, 2)
                                .background(MDEsqTheme.slateInk)
                                .foregroundStyle(Color.white)
                                .clipShape(Capsule())
                            Text(item.title)
                                .font(.footnote.weight(.bold))
                                .foregroundStyle(MDEsqTheme.ivory)
                        }
                        Text(item.demandQuestion)
                            .font(.system(size: 13, design: .serif))
                            .italic()
                            .foregroundStyle(MDEsqTheme.ivory)
                        Text(item.statutoryBasis)
                            .font(.system(size: 10, design: .monospaced))
                            .foregroundStyle(MDEsqTheme.emerald)
                    }
                    .padding(11)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(MDEsqTheme.navyElevated)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }
            .padding(16)
            .background(MDEsqTheme.navyCard)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(MDEsqTheme.borderSubtle, lineWidth: 1)
            )
        }
    }

    // MARK: - 3. Anti-Kickback (AKS), FCA & Concurrent Surgery Auditor
    private var aksBillingModuleView: some View {
        let scenario = RegulatoryEngine.aksAuditScenarios.first(where: { $0.id == selectedAKSID }) ?? RegulatoryEngine.aksAuditScenarios[0]
        let totalChecks = scenario.safeHarborChecklist.count
        let verifiedCount = scenario.safeHarborChecklist.indices.filter { idx in
            checkedAKSSteps.contains("\(scenario.id)-\(idx)")
        }.count
        let isFullySafe = verifiedCount == totalChecks
        let statusColor: Color = isFullySafe ? MDEsqTheme.emerald : (verifiedCount >= totalChecks - 1 ? MDEsqTheme.amber : MDEsqTheme.crimson)
        let statusText = isFullySafe ? "SAFE HARBOR VERIFIED" : (verifiedCount == 0 ? "UNAUDITED — TAP CHECKS" : "\(verifiedCount)/\(totalChecks) ELEMENTS MET")

        return VStack(alignment: .leading, spacing: 14) {
            // Scenario Selector Grid
            VStack(alignment: .leading, spacing: 10) {
                Text("FEDERAL BILLING, AKS & OR AUDIT SCENARIOS")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundStyle(MDEsqTheme.gold)

                LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
                    ForEach(RegulatoryEngine.aksAuditScenarios) { item in
                        let isSel = item.id == scenario.id
                        Button {
                            MDEsqHaptics.selection()
                            selectedAKSID = item.id
                        } label: {
                            HStack {
                                Text(item.shortLabel)
                                    .font(.caption.weight(.bold))
                                    .lineLimit(1)
                                Spacer()
                                if isSel {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.caption)
                                }
                            }
                            .padding(.horizontal, 11)
                            .padding(.vertical, 10)
                            .background(isSel ? MDEsqTheme.slateInk : MDEsqTheme.navyElevated)
                            .foregroundStyle(isSel ? Color.white : MDEsqTheme.ivory)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(16)
            .background(MDEsqTheme.navyCard)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(MDEsqTheme.borderSubtle, lineWidth: 1)
            )

            // Focused Interactive Safe-Harbor Audit Card
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text(statusText)
                        .font(.system(size: 10, weight: .black, design: .monospaced))
                        .padding(.horizontal, 9)
                        .padding(.vertical, 4)
                        .background(statusColor.opacity(0.14))
                        .foregroundStyle(statusColor)
                        .clipShape(Capsule())
                    Spacer()
                    Text("\(verifiedCount)/\(totalChecks)")
                        .font(.system(size: 14, weight: .black, design: .monospaced))
                        .foregroundStyle(statusColor)
                }

                Text(scenario.title)
                    .font(.system(size: 18, weight: .bold, design: .serif))
                    .foregroundStyle(MDEsqTheme.ivory)

                Text(scenario.statute)
                    .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                    .foregroundStyle(MDEsqTheme.gold)

                VStack(alignment: .leading, spacing: 4) {
                    Text("ENFORCEMENT TRAP & EXPOSURE")
                        .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                        .foregroundStyle(MDEsqTheme.crimson)
                    Text(scenario.redFlagTrap)
                        .font(.footnote)
                        .foregroundStyle(MDEsqTheme.ivory)
                    Text(scenario.exposureSummary)
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(MDEsqTheme.crimson)
                        .padding(.top, 2)
                }
                .padding(11)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(MDEsqTheme.crimsonSoft)
                .clipShape(RoundedRectangle(cornerRadius: 10))

                VStack(alignment: .leading, spacing: 8) {
                    Text("TAP TO VERIFY SAFE-HARBOR COMPLIANCE")
                        .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                        .foregroundStyle(MDEsqTheme.emerald)

                    ForEach(Array(scenario.safeHarborChecklist.enumerated()), id: \.offset) { idx, item in
                        let key = "\(scenario.id)-\(idx)"
                        let isChecked = checkedAKSSteps.contains(key)
                        Button {
                            MDEsqHaptics.selection()
                            if isChecked {
                                checkedAKSSteps.remove(key)
                            } else {
                                checkedAKSSteps.insert(key)
                            }
                            saveAKSChecks()
                        } label: {
                            HStack(alignment: .top, spacing: 10) {
                                Image(systemName: isChecked ? "checkmark.square.fill" : "square")
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundStyle(isChecked ? MDEsqTheme.emerald : MDEsqTheme.slateMuted)
                                Text(item)
                                    .font(.footnote)
                                    .foregroundStyle(MDEsqTheme.ivory)
                                    .multilineTextAlignment(.leading)
                                Spacer()
                            }
                            .padding(10)
                            .background(isChecked ? MDEsqTheme.emeraldSoft : MDEsqTheme.navyElevated)
                            .clipShape(RoundedRectangle(cornerRadius: 9))
                        }
                        .buttonStyle(.plain)
                    }
                }

                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("PROTECTIVE ATTESTATION / RECORD")
                            .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                            .foregroundStyle(MDEsqTheme.gold)
                        Spacer()
                        Button {
                            copyToClipboard(scenario.protectiveDocumentation, label: "Copied Safe-Harbor Attestation")
                        } label: {
                            Label("Copy", systemImage: "doc.on.doc")
                                .font(.caption2.weight(.bold))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(MDEsqTheme.royalSoft)
                                .foregroundStyle(MDEsqTheme.gold)
                                .clipShape(Capsule())
                        }
                    }
                    Text(scenario.protectiveDocumentation)
                        .font(.system(size: 12.5, design: .monospaced))
                        .foregroundStyle(MDEsqTheme.ivory)
                        .padding(11)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(MDEsqTheme.navyElevated)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }
            }
            .padding(16)
            .background(MDEsqTheme.navyCard)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(statusColor.opacity(0.4), lineWidth: 1.5)
            )
        }
    }

    // MARK: - 4. HIPAA, Subpoena, 21st Century Cures & DEA Module
    private var hipaaDEAModuleView: some View {
        let scenario = RegulatoryEngine.recordReleaseScenarios.first(where: { $0.id == selectedHIPAAID }) ?? RegulatoryEngine.recordReleaseScenarios[0]
        let badgeColor: Color = {
            switch scenario.directive {
            case .doNotRelease: return MDEsqTheme.crimson
            case .releaseMandatory: return MDEsqTheme.emerald
            case .delayPermitted: return MDEsqTheme.amber
            case .forwardToCounsel: return MDEsqTheme.gold
            }
        }()

        return VStack(alignment: .leading, spacing: 14) {
            // Subpoena & HIPAA Triage Selector
            VStack(alignment: .leading, spacing: 10) {
                Text("WHO IS REQUESTING PATIENT RECORDS? (HIPAA & CURES ACT)")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundStyle(MDEsqTheme.gold)

                LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
                    ForEach(RegulatoryEngine.recordReleaseScenarios) { item in
                        let isSel = item.id == scenario.id
                        Button {
                            MDEsqHaptics.selection()
                            selectedHIPAAID = item.id
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: item.icon)
                                    .font(.caption)
                                Text(item.shortLabel)
                                    .font(.caption.weight(.bold))
                                    .lineLimit(1)
                                Spacer()
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 10)
                            .background(isSel ? MDEsqTheme.gold : MDEsqTheme.navyElevated)
                            .foregroundStyle(isSel ? Color.white : MDEsqTheme.ivory)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(16)
            .background(MDEsqTheme.navyCard)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(MDEsqTheme.borderSubtle, lineWidth: 1)
            )

            // Active Record Release Verdict Card
            VStack(alignment: .leading, spacing: 12) {
                Text(scenario.directive.rawValue)
                    .font(.system(size: 10, weight: .black, design: .monospaced))
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4)
                    .background(badgeColor.opacity(0.14))
                    .foregroundStyle(badgeColor)
                    .clipShape(Capsule())

                Text(scenario.requester)
                    .font(.system(size: 17, weight: .bold, design: .serif))
                    .foregroundStyle(MDEsqTheme.ivory)

                Text(scenario.cfrAuthority)
                    .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                    .foregroundStyle(MDEsqTheme.gold)

                VStack(alignment: .leading, spacing: 4) {
                    Text("COMMON FRONT-DESK / CLINIC TRAP")
                        .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                        .foregroundStyle(MDEsqTheme.crimson)
                    Text(scenario.clinicalTrap)
                        .font(.footnote)
                        .foregroundStyle(MDEsqTheme.parchment)
                }
                .padding(11)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(MDEsqTheme.crimsonSoft)
                .clipShape(RoundedRectangle(cornerRadius: 10))

                VStack(alignment: .leading, spacing: 6) {
                    Text("MANDATORY COMPLIANCE STEPS")
                        .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                        .foregroundStyle(MDEsqTheme.emerald)
                    ForEach(Array(scenario.exactSteps.enumerated()), id: \.offset) { idx, step in
                        HStack(alignment: .top, spacing: 8) {
                            Text("\(idx + 1).")
                                .font(.system(size: 11, weight: .bold, design: .monospaced))
                                .foregroundStyle(MDEsqTheme.gold)
                            Text(step)
                                .font(.footnote)
                                .foregroundStyle(MDEsqTheme.ivory)
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("VERBATIM SCRIPT / EMR HOLD NOTE")
                            .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                            .foregroundStyle(MDEsqTheme.gold)
                        Spacer()
                        Button {
                            copyToClipboard(scenario.frontDeskScript, label: "Copied HIPAA / Cures Script")
                        } label: {
                            Label("Copy", systemImage: "doc.on.doc")
                                .font(.caption2.weight(.bold))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(MDEsqTheme.royalSoft)
                                .foregroundStyle(MDEsqTheme.gold)
                                .clipShape(Capsule())
                        }
                    }
                    Text(scenario.frontDeskScript)
                        .font(.system(size: 12.5, design: .serif))
                        .italic()
                        .foregroundStyle(MDEsqTheme.ivory)
                        .padding(11)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(MDEsqTheme.navyElevated)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }
            }
            .padding(16)
            .background(MDEsqTheme.navyCard)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(badgeColor.opacity(0.4), lineWidth: 1.5)
            )

            // DEA Controlled Substance & Telehealth Shield Card
            VStack(alignment: .leading, spacing: 12) {
                Label("DEA DIVERSION, MATE ACT & TELEMEDICINE SHIELD", systemImage: "cross.vial.fill")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundStyle(MDEsqTheme.crimson)

                ForEach(RegulatoryEngine.deaRules) { rule in
                    VStack(alignment: .leading, spacing: 5) {
                        HStack {
                            Text(rule.citation)
                                .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                                .foregroundStyle(MDEsqTheme.gold)
                            Spacer()
                        }
                        Text(rule.title)
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(MDEsqTheme.ivory)
                        Text(rule.summary)
                            .font(.caption)
                            .foregroundStyle(MDEsqTheme.parchment)
                        Text("Action: \(rule.physicianAction)")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(MDEsqTheme.emerald)
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(MDEsqTheme.navyElevated)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }
            .padding(16)
            .background(MDEsqTheme.navyCard)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(MDEsqTheme.borderSubtle, lineWidth: 1)
            )
        }
    }

    // MARK: - 5. 365-Day On-Device Credential, DEA, Privileges & CAQH Vault
    private var credentialVaultModuleView: some View {
        let urgentCount = vaultItems.filter { $0.urgency() == .expired || $0.urgency() == .critical }.count
        let upcomingCount = vaultItems.filter { $0.urgency() == .upcoming }.count
        let dateFmt: DateFormatter = {
            let f = DateFormatter()
            f.dateStyle = .medium
            return f
        }()

        return VStack(alignment: .leading, spacing: 14) {
            // Vault Header & Controls
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("100% ON-DEVICE • ZERO CLOUD PHI")
                            .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                            .foregroundStyle(MDEsqTheme.emerald)
                        Text("Physician Regulatory Vault")
                            .font(.system(size: 19, weight: .bold, design: .serif))
                            .foregroundStyle(MDEsqTheme.ivory)
                    }
                    Spacer()
                    Button {
                        MDEsqHaptics.impactLight()
                        showAddCredentialSheet = true
                    } label: {
                        Label("Add", systemImage: "plus")
                            .font(.caption.weight(.bold))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(MDEsqTheme.gold)
                            .foregroundStyle(Color.white)
                            .clipShape(Capsule())
                    }
                }

                HStack(spacing: 8) {
                    vaultStatChip(label: "TOTAL TRACKED", value: "\(vaultItems.count)", color: MDEsqTheme.gold)
                    vaultStatChip(label: "DUE ≤30D", value: "\(urgentCount)", color: urgentCount > 0 ? MDEsqTheme.crimson : MDEsqTheme.emerald)
                    vaultStatChip(label: "DUE ≤90D", value: "\(upcomingCount)", color: MDEsqTheme.amber)
                }

                Button {
                    requestAndScheduleVaultAlerts()
                } label: {
                    Label("Enable Native 90 / 60 / 30-Day iOS Renewal Alerts", systemImage: "bell.badge.fill")
                        .font(.caption.weight(.bold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(MDEsqTheme.royalSoft)
                        .foregroundStyle(MDEsqTheme.gold)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }

                if let banner = notificationStatusBanner {
                    Text(banner)
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(MDEsqTheme.emerald)
                }
            }
            .padding(16)
            .background(MDEsqTheme.navyCard)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(MDEsqTheme.borderSubtle, lineWidth: 1)
            )

            // Vault Credential Cards
            ForEach(vaultItems) { item in
                let days = item.daysRemaining()
                let urgency = item.urgency()
                let badgeColor: Color = {
                    switch urgency {
                    case .expired, .critical: return MDEsqTheme.crimson
                    case .upcoming: return MDEsqTheme.amber
                    case .current: return MDEsqTheme.emerald
                    }
                }()

                VStack(alignment: .leading, spacing: 10) {
                    HStack(alignment: .center, spacing: 12) {
                        CredentialCountdownRingView(daysRemaining: days, urgency: urgency)

                        VStack(alignment: .leading, spacing: 3) {
                            HStack(spacing: 6) {
                                Image(systemName: item.category.symbolName)
                                    .font(.caption2)
                                    .foregroundStyle(MDEsqTheme.gold)
                                Text(item.category.rawValue.uppercased())
                                    .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                                    .foregroundStyle(MDEsqTheme.gold)
                                Spacer()
                                Text(urgency.rawValue)
                                    .font(.system(size: 9, weight: .black, design: .monospaced))
                                    .padding(.horizontal, 7)
                                    .padding(.vertical, 2)
                                    .background(badgeColor.opacity(0.14))
                                    .foregroundStyle(badgeColor)
                                    .clipShape(Capsule())
                            }

                            Text(item.title)
                                .font(.system(size: 15, weight: .bold, design: .serif))
                                .foregroundStyle(MDEsqTheme.ivory)

                            Text("Expires \(dateFmt.string(from: item.expirationDate)) • \(item.issuerOrNumber)")
                                .font(.caption2)
                                .foregroundStyle(MDEsqTheme.slateMuted)
                        }
                    }

                    if !item.renewalCycleNote.isEmpty {
                        Text(item.renewalCycleNote)
                            .font(.caption)
                            .foregroundStyle(MDEsqTheme.parchment)
                            .padding(9)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(MDEsqTheme.navyElevated)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }

                    HStack {
                        Button {
                            editingCredential = item
                        } label: {
                            Label("Edit Date / Details", systemImage: "pencil")
                                .font(.caption2.weight(.bold))
                                .foregroundStyle(MDEsqTheme.gold)
                        }
                        Spacer()
                        Button(role: .destructive) {
                            vaultItems.removeAll { $0.id == item.id }
                            saveVaultItems()
                            scheduleNotificationsForVault()
                        } label: {
                            Label("Remove", systemImage: "trash")
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(MDEsqTheme.crimson)
                        }
                    }
                }
                .padding(14)
                .background(MDEsqTheme.navyCard)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(MDEsqTheme.borderSubtle, lineWidth: 1)
                )
            }
        }
    }

    private func vaultStatChip(label: String, value: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                .foregroundStyle(MDEsqTheme.slateMuted)
            Text(value)
                .font(.system(size: 17, weight: .black, design: .monospaced))
                .foregroundStyle(color)
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(MDEsqTheme.navyElevated)
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    // MARK: - Persistence & Local Notifications Helpers

    private func copyToClipboard(_ text: String, label: String) {
        UIPasteboard.general.string = text
        MDEsqHaptics.success()
        withAnimation { copiedToast = label }
        Task {
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            withAnimation { copiedToast = nil }
        }
    }

    private func loadPersistedState() {
        if let savedChecks = UserDefaults.standard.stringArray(forKey: aksStorageKey) {
            checkedAKSSteps = Set(savedChecks)
        }
        if let data = UserDefaults.standard.data(forKey: vaultStorageKey),
           let decoded = try? JSONDecoder().decode([CredentialVaultItem].self, from: data),
           !decoded.isEmpty {
            vaultItems = decoded.sorted { $0.expirationDate < $1.expirationDate }
        } else if vaultItems.isEmpty {
            vaultItems = RegulatoryEngine.defaultVaultItems().sorted { $0.expirationDate < $1.expirationDate }
            saveVaultItems()
        }
    }

    private func saveAKSChecks() {
        UserDefaults.standard.set(Array(checkedAKSSteps), forKey: aksStorageKey)
    }

    private func saveVaultItems() {
        if let encoded = try? JSONEncoder().encode(vaultItems) {
            UserDefaults.standard.set(encoded, forKey: vaultStorageKey)
        }
    }

    private func requestAndScheduleVaultAlerts() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, _ in
            DispatchQueue.main.async {
                if granted {
                    scheduleNotificationsForVault()
                    notificationStatusBanner = "Scheduled local 90, 60, and 30-day renewal alerts for \(vaultItems.count) credentials."
                    MDEsqHaptics.success()
                } else {
                    notificationStatusBanner = "Notifications disabled in iOS Settings. Enable Alerts for MDEsq to receive renewal reminders."
                }
            }
        }
    }

    private func scheduleNotificationsForVault() {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()
        let cal = Calendar.current
        let now = Date()

        for item in vaultItems where item.alertsEnabled {
            for leadDays in [90, 60, 30] {
                guard let fireDate = cal.date(byAdding: .day, value: -leadDays, to: item.expirationDate),
                      fireDate > now else { continue }
                let content = UNMutableNotificationContent()
                content.title = "MDEsq Renewal Alert: \(item.title)"
                content.body = "Expires in \(leadDays) days. \(item.renewalCycleNote)"
                content.sound = .default

                var comps = cal.dateComponents([.year, .month, .day], from: fireDate)
                comps.hour = 9
                comps.minute = 0
                let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
                let req = UNNotificationRequest(
                    identifier: "mdesq-vault-\(item.id)-\(leadDays)d",
                    content: content,
                    trigger: trigger
                )
                center.add(req)
            }
        }
    }
}

// MARK: - Add / Edit Credential Modal Sheet

private struct CredentialEditorSheet: View {
    @Environment(\.dismiss) private var dismiss
    let existingItem: CredentialVaultItem?
    let onSave: (CredentialVaultItem) -> Void

    @State private var title: String = ""
    @State private var category: CredentialCategory = .stateLicense
    @State private var issuerOrNumber: String = ""
    @State private var expirationDate: Date = Calendar.current.date(byAdding: .day, value: 180, to: Date()) ?? Date()
    @State private var renewalNote: String = ""
    @State private var alertsEnabled: Bool = true

    var body: some View {
        NavigationStack {
            Form {
                Section("Credential Identity") {
                    TextField("Title (e.g., WA Medical License)", text: $title)
                    Picker("Category", selection: $category) {
                        ForEach(CredentialCategory.allCases) { cat in
                            Text(cat.rawValue).tag(cat)
                        }
                    }
                    TextField("Issuer / Renewal Cycle (optional)", text: $issuerOrNumber)
                }

                Section("Expiration & Renewal Reminders") {
                    DatePicker("Expiration Date", selection: $expirationDate, displayedComponents: .date)
                    Toggle("Schedule 90 / 60 / 30-Day Local Alerts", isOn: $alertsEnabled)
                        .tint(MDEsqTheme.gold)
                }

                Section("Statutory / Renewal Notes") {
                    TextField("e.g., Requires 8-hr MATE Act + Suicide CME", text: $renewalNote, axis: .vertical)
                        .lineLimit(3...5)
                }
            }
            .navigationTitle(existingItem == nil ? "Add Credential" : "Edit Credential")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
                        let item = CredentialVaultItem(
                            id: existingItem?.id ?? UUID().uuidString,
                            title: cleanTitle.isEmpty ? category.rawValue : cleanTitle,
                            category: category,
                            issuerOrNumber: issuerOrNumber.trimmingCharacters(in: .whitespacesAndNewlines),
                            expirationDate: expirationDate,
                            renewalCycleNote: renewalNote.trimmingCharacters(in: .whitespacesAndNewlines),
                            alertsEnabled: alertsEnabled
                        )
                        onSave(item)
                        dismiss()
                    }
                    .fontWeight(.bold)
                }
            }
            .onAppear {
                if let item = existingItem {
                    title = item.title
                    category = item.category
                    issuerOrNumber = item.issuerOrNumber
                    expirationDate = item.expirationDate
                    renewalNote = item.renewalCycleNote
                    alertsEnabled = item.alertsEnabled
                }
            }
        }
    }
}

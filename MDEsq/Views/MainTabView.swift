import SwiftUI
import StoreKit

// MARK: - Shared Global Sheet Actions for Native Navigation Toolbars
final class MDEsqSheetCoordinator: ObservableObject {
    @Published var showCrisisTriageSheet: Bool = false
    @Published var showAICopilotSheet: Bool = false
    @Published var showStatutesAndSettingsSheet: Bool = false
}

// Reusable Native Navigation Bar Actions (Zero Obscured Bottom Content)
struct MDEsqGlobalToolbarModifier: ViewModifier {
    @EnvironmentObject var coordinator: MDEsqSheetCoordinator

    func body(content: Content) -> some View {
        content.toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    MDEsqHaptics.impactMedium()
                    coordinator.showCrisisTriageSheet = true
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "bolt.shield.fill")
                            .font(.system(size: 11, weight: .bold))
                        Text("911")
                            .font(.system(size: 12, weight: .heavy))
                    }
                    .padding(.horizontal, 9)
                    .padding(.vertical, 5)
                    .background(MDEsqTheme.crimson)
                    .foregroundStyle(Color.white)
                    .clipShape(Capsule())
                }
                .accessibilityLabel("First-Hour Crisis 911 Playbooks")
            }

            ToolbarItemGroup(placement: .topBarTrailing) {
                Button {
                    MDEsqHaptics.impactLight()
                    coordinator.showAICopilotSheet = true
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "scale.3d")
                            .font(.system(size: 11, weight: .bold))
                        Text("Ask Esq")
                            .font(.system(size: 11.5, weight: .bold))
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(MDEsqTheme.slateInk)
                    .foregroundStyle(Color.white)
                    .clipShape(Capsule())
                }
                .accessibilityLabel("Ask Esq Statutory Desk")

                Button {
                    MDEsqHaptics.selection()
                    coordinator.showStatutesAndSettingsSheet = true
                } label: {
                    Image(systemName: "text.book.closed.fill")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(MDEsqTheme.gold)
                }
                .accessibilityLabel("Statutory Codebook and Info")
            }
        }
    }
}

extension View {
    func mdesqGlobalToolbar() -> some View {
        modifier(MDEsqGlobalToolbarModifier())
    }
}

struct MainTabView: View {
    @StateObject private var coordinator = MDEsqSheetCoordinator()
    @State private var selectedTab: Int = 0

    init() {
        let lightBarBg = UIColor(red: 0.985, green: 0.990, blue: 0.998, alpha: 0.98)
        let inkTitle = UIColor(red: 0.059, green: 0.090, blue: 0.165, alpha: 1.0)
        let hairline = UIColor(red: 0.867, green: 0.898, blue: 0.941, alpha: 1.0)

        let tabAppearance = UITabBarAppearance()
        tabAppearance.configureWithOpaqueBackground()
        tabAppearance.backgroundColor = lightBarBg
        tabAppearance.shadowColor = hairline
        UITabBar.appearance().standardAppearance = tabAppearance
        UITabBar.appearance().scrollEdgeAppearance = tabAppearance

        let navAppearance = UINavigationBarAppearance()
        navAppearance.configureWithOpaqueBackground()
        navAppearance.backgroundColor = lightBarBg
        navAppearance.shadowColor = hairline
        navAppearance.titleTextAttributes = [
            .foregroundColor: inkTitle,
            .font: UIFont.systemFont(ofSize: 17, weight: .bold)
        ]
        navAppearance.largeTitleTextAttributes = [
            .foregroundColor: inkTitle
        ]
        UINavigationBar.appearance().standardAppearance = navAppearance
        UINavigationBar.appearance().scrollEdgeAppearance = navAppearance
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            ContractAnalyzerView()
                .tabItem {
                    Label("Contracts", systemImage: "doc.text.magnifyingglass")
                }
                .tag(0)

            PrecedentFinderView()
                .tabItem {
                    Label("Precedents", systemImage: "books.vertical.fill")
                }
                .tag(1)

            PeerReviewView()
                .tabItem {
                    Label("Peer / WMC", systemImage: "shield.lefthalf.filled")
                }
                .tag(2)

            DepositionMasterclassView()
                .tabItem {
                    Label("Deposition", systemImage: "person.wave.2.fill")
                }
                .tag(3)

            RegulatorySuiteView()
                .tabItem {
                    Label("Regulatory", systemImage: "building.columns.fill")
                }
                .tag(4)
        }
        .tint(MDEsqTheme.gold)
        .environmentObject(coordinator)
        .sheet(isPresented: $coordinator.showCrisisTriageSheet) {
            CrisisPlaybookSheetView()
                .preferredColorScheme(.light)
        }
        .sheet(isPresented: $coordinator.showAICopilotSheet) {
            AILegalCopilotSheetView()
                .preferredColorScheme(.light)
        }
        .sheet(isPresented: $coordinator.showStatutesAndSettingsSheet) {
            StatutesAndSettingsSheetView()
                .preferredColorScheme(.light)
        }
    }
}

// MARK: - Interactive 2x3 First-Hour Physician Crisis Triage Command Center
private struct CrisisPlaybookSheetView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selectedPlaybookID: String = CrisisPlaybookDatabase.allPlaybooks[0].id
    @State private var copiedToast: String? = nil

    private let gridColumns = [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10)
    ]

    private var activePlaybook: CrisisPlaybook {
        CrisisPlaybookDatabase.allPlaybooks.first(where: { $0.id == selectedPlaybookID }) ?? CrisisPlaybookDatabase.allPlaybooks[0]
    }

    private func shortTitle(for playbook: CrisisPlaybook) -> String {
        switch playbook.id {
        case "crisis-cmo-ambush": return "CMO Office Ambush"
        case "crisis-catastrophic-outcome": return "OR / ICU Complication"
        case "crisis-summons-served": return "Malpractice Summons"
        case "crisis-fact-witness-subpoena": return "Fact Witness Subpoena"
        case "crisis-fitness-for-duty": return "Fitness-for-Duty Order"
        case "crisis-ip-invention-seizure": return "Hospital IP Seizure"
        case "crisis-dea-form-104": return "DEA Form 104 Trap"
        case "crisis-payer-p2p-nsa": return "Payer P2P & NSA IDR"
        default: return playbook.title
        }
    }

    private func safeSymbolName(for playbook: CrisisPlaybook) -> String {
        switch playbook.id {
        case "crisis-cmo-ambush": return "exclamationmark.shield.fill"
        case "crisis-catastrophic-outcome": return "waveform.path.ecg.rectangle.fill"
        case "crisis-summons-served": return "doc.badge.ellipsis"
        case "crisis-fact-witness-subpoena": return "person.crop.circle.badge.exclamationmark"
        case "crisis-fitness-for-duty": return "brain.head.profile"
        case "crisis-ip-invention-seizure": return "cpu.fill"
        case "crisis-dea-form-104": return "cross.vial.fill"
        case "crisis-payer-p2p-nsa": return "dollarsign.arrow.circlepath"
        default: return "bolt.shield.fill"
        }
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                MDEsqTheme.obsidian.ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        Text("SELECT ACUTE SCENARIO FOR 60-MINUTE PROTOCOL")
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                            .foregroundStyle(MDEsqTheme.crimson)

                        LazyVGrid(columns: gridColumns, spacing: 10) {
                            ForEach(CrisisPlaybookDatabase.allPlaybooks) { item in
                                let isSelected = item.id == selectedPlaybookID
                                Button {
                                    MDEsqHaptics.selection()
                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        selectedPlaybookID = item.id
                                    }
                                } label: {
                                    VStack(alignment: .leading, spacing: 5) {
                                        HStack {
                                            Image(systemName: safeSymbolName(for: item))
                                                .font(.system(size: 15, weight: .bold))
                                                .foregroundStyle(isSelected ? Color.white : MDEsqTheme.crimson)
                                            Spacer()
                                            if isSelected {
                                                Image(systemName: "checkmark.circle.fill")
                                                    .font(.caption)
                                                    .foregroundStyle(Color.white)
                                            }
                                        }
                                        Text(shortTitle(for: item))
                                            .font(.system(size: 13, weight: .bold))
                                            .foregroundStyle(isSelected ? Color.white : MDEsqTheme.ivory)
                                            .multilineTextAlignment(.leading)
                                        Text(item.urgencyWindow)
                                            .font(.system(size: 9, weight: .bold, design: .monospaced))
                                            .foregroundStyle(isSelected ? Color.white.opacity(0.9) : MDEsqTheme.slateMuted)
                                            .lineLimit(1)
                                    }
                                    .padding(11)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(isSelected ? MDEsqTheme.crimson : MDEsqTheme.navyCard)
                                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                                            .stroke(isSelected ? MDEsqTheme.crimson : MDEsqTheme.borderSubtle, lineWidth: 1)
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }

                        // Focused Active Playbook Card
                        let item = activePlaybook
                        VStack(alignment: .leading, spacing: 14) {
                            HStack {
                                Text(item.badge)
                                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                                    .foregroundStyle(MDEsqTheme.gold)
                                Spacer()
                                Text(item.urgencyWindow)
                                    .font(.system(size: 9.5, weight: .black, design: .monospaced))
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 3)
                                    .background(MDEsqTheme.crimsonSoft)
                                    .foregroundStyle(MDEsqTheme.crimson)
                                    .clipShape(Capsule())
                            }

                            Text(item.title)
                                .font(.system(size: 18, weight: .bold, design: .serif))
                                .foregroundStyle(MDEsqTheme.ivory)

                            VStack(alignment: .leading, spacing: 4) {
                                Text("FATAL FIRST-HOUR MISTAKE TO AVOID")
                                    .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                                    .foregroundStyle(MDEsqTheme.crimson)
                                Text(item.fatalTrap)
                                    .font(.footnote)
                                    .foregroundStyle(MDEsqTheme.parchment)
                            }
                            .padding(12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(MDEsqTheme.crimsonSoft)
                            .clipShape(RoundedRectangle(cornerRadius: 10))

                            VStack(alignment: .leading, spacing: 8) {
                                Text("MANDATORY ACTION PROTOCOL")
                                    .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                                    .foregroundStyle(MDEsqTheme.emerald)
                                ForEach(Array(item.first60MinutesSteps.enumerated()), id: \.offset) { idx, step in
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
                                    Text("VERBATIM PROTECTIVE STATEMENT / EMAIL")
                                        .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                                        .foregroundStyle(MDEsqTheme.gold)
                                    Spacer()
                                    Button {
                                        UIPasteboard.general.string = item.verbatimScript
                                        MDEsqHaptics.success()
                                        copiedToast = "Copied Protective Script"
                                        Task {
                                            try? await Task.sleep(nanoseconds: 2_000_000_000)
                                            copiedToast = nil
                                        }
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
                                Text(item.verbatimScript)
                                    .font(.system(size: 13.5, design: .serif))
                                    .italic()
                                    .foregroundStyle(MDEsqTheme.ivory)
                                    .padding(12)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(MDEsqTheme.navyElevated)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                            }

                            Text("Authority: \(item.statutoryAnchor)")
                                .font(.system(size: 10, design: .monospaced))
                                .foregroundStyle(MDEsqTheme.slateMuted)
                        }
                        .padding(16)
                        .background(MDEsqTheme.navyCard)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(MDEsqTheme.borderSubtle, lineWidth: 1)
                        )
                    }
                    .padding(16)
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
                    .background(MDEsqTheme.gold)
                    .clipShape(Capsule())
                    .padding(.bottom, 16)
                }
            }
            .navigationTitle("First-Hour Crisis 911")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .fontWeight(.semibold)
                        .foregroundStyle(MDEsqTheme.gold)
                }
            }
        }
    }
}

// MARK: - Global Multi-Turn AI Legal Copilot Sheet
private struct CopilotMessageItem: Identifiable {
    let id = UUID()
    let role: String
    let text: String
    let phiRedacted: Int
    let isOfflineFallback: Bool
    let statusNote: String?
}

private struct AILegalCopilotSheetView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var userQuestion: String = ""
    @State private var selectedJurisdiction: String = "WA"
    @State private var conversationHistory: [CopilotMessageItem] = [
        CopilotMessageItem(
            role: "assistant",
            text: "Ask Esq statutory reference desk online. Ask any question regarding Washington non-competes (RCW 49.62 & ESHB 1155), physician invention rights (RCW 49.44.140), WMC Letters of Cooperation, HCQIA 30-day suspensions, or Stark Law FMV safe harbors. On-device PHI scrubbing is active.",
            phiRedacted: 0,
            isOfflineFallback: false,
            statusNote: "Ready • Multi-Turn Context Enabled"
        )
    ]
    @State private var isThinking: Bool = false

    private let jurisdictions = ["WA", "OR", "CA", "NY", "Federal"]

    private let quickPrompts = [
        "Void a 25-mile WA non-compete (RCW 49.62 & ESHB 1155)",
        "Protect my medical app from hospital IP seizure (RCW 49.44.140)",
        "First 3 steps for a 14-day WMC Letter of Cooperation",
        "Reptile defense answer for incidental durotomy deposition"
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                MDEsqTheme.obsidian.ignoresSafeArea()

                VStack(spacing: 0) {
                    HStack(spacing: 8) {
                        Image(systemName: "lock.shield.fill")
                            .foregroundStyle(MDEsqTheme.emerald)
                        Text("On-Device PHI Scrubber • Zero-Knowledge Statutory Desk")
                            .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                            .foregroundStyle(MDEsqTheme.emerald)
                        Spacer()
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(MDEsqTheme.emeraldSoft)

                    HStack(spacing: 6) {
                        ForEach(jurisdictions, id: \.self) { stateCode in
                            let isSelected = selectedJurisdiction == stateCode
                            Button {
                                MDEsqHaptics.selection()
                                selectedJurisdiction = stateCode
                            } label: {
                                Text(stateCode)
                                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 7)
                                    .background(isSelected ? MDEsqTheme.gold : MDEsqTheme.navyCard)
                                    .foregroundStyle(isSelected ? Color.white : MDEsqTheme.slateMuted)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 8)
                                            .stroke(isSelected ? MDEsqTheme.gold : MDEsqTheme.borderSubtle, lineWidth: 1)
                                    )
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 10)

                    ScrollView {
                        VStack(alignment: .leading, spacing: 12) {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(quickPrompts, id: \.self) { preset in
                                        Button {
                                            userQuestion = preset
                                            sendQuestion()
                                        } label: {
                                            Text(preset)
                                                .font(.caption.weight(.medium))
                                                .padding(.horizontal, 12)
                                                .padding(.vertical, 8)
                                                .background(MDEsqTheme.navyCard)
                                                .foregroundStyle(MDEsqTheme.gold)
                                                .clipShape(Capsule())
                                                .overlay(
                                                    Capsule().stroke(MDEsqTheme.borderSubtle, lineWidth: 1)
                                                )
                                        }
                                    }
                                }
                            }

                            ForEach(conversationHistory) { msg in
                                VStack(alignment: .leading, spacing: 6) {
                                    HStack {
                                        Text(msg.role == "user" ? "PHYSICIAN INQUIRY" : (msg.isOfflineFallback ? "OFFLINE STATUTORY FALLBACK" : "ASK ESQ • STATUTORY BRIEF"))
                                            .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                                            .foregroundStyle(msg.role == "user" ? MDEsqTheme.slateMuted : (msg.isOfflineFallback ? MDEsqTheme.amber : MDEsqTheme.gold))
                                        if msg.phiRedacted > 0 {
                                            Text("\(msg.phiRedacted) PHI Scrubbed")
                                                .font(.system(size: 9, weight: .bold, design: .monospaced))
                                                .foregroundStyle(MDEsqTheme.emerald)
                                        }
                                        Spacer()
                                        if msg.role == "assistant" {
                                            Button {
                                                UIPasteboard.general.string = msg.text
                                                MDEsqHaptics.success()
                                            } label: {
                                                Image(systemName: "doc.on.doc")
                                                    .font(.caption)
                                                    .foregroundStyle(MDEsqTheme.gold)
                                            }
                                        }
                                    }

                                    Text(msg.text)
                                        .font(.system(size: 14, design: msg.role == "assistant" ? .serif : .default))
                                        .foregroundStyle(MDEsqTheme.ivory)
                                }
                                .padding(14)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(msg.role == "user" ? MDEsqTheme.royalSoft : MDEsqTheme.navyCard)
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14)
                                        .stroke(msg.isOfflineFallback ? MDEsqTheme.amber : MDEsqTheme.borderSubtle, lineWidth: 1)
                                )
                            }

                            if isThinking {
                                HStack(spacing: 10) {
                                    ProgressView().tint(MDEsqTheme.gold)
                                    Text("Analyzing \(selectedJurisdiction) & Federal Statutory Authority…")
                                        .font(.caption)
                                        .foregroundStyle(MDEsqTheme.gold)
                                }
                                .padding(12)
                            }
                        }
                        .padding(16)
                    }

                    HStack(spacing: 10) {
                        TextField("Ask a contract, WMC, peer review, or follow-up question…", text: $userQuestion)
                            .font(.subheadline)
                            .foregroundStyle(MDEsqTheme.ivory)
                            .padding(12)
                            .background(MDEsqTheme.navyCard)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(MDEsqTheme.borderSubtle, lineWidth: 1)
                            )

                        Button {
                            sendQuestion()
                        } label: {
                            Image(systemName: "arrow.up.circle.fill")
                                .font(.system(size: 32))
                                .foregroundStyle(userQuestion.trimmingCharacters(in: .whitespaces).isEmpty ? MDEsqTheme.slateMuted : MDEsqTheme.gold)
                        }
                        .disabled(userQuestion.trimmingCharacters(in: .whitespaces).isEmpty || isThinking)
                    }
                    .padding(14)
                    .background(MDEsqTheme.navyCard)
                }
            }
            .navigationTitle("Ask Esq")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    if conversationHistory.count > 1 {
                        Button("Clear") {
                            MDEsqHaptics.selection()
                            conversationHistory = [conversationHistory[0]]
                        }
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(MDEsqTheme.crimson)
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .fontWeight(.semibold)
                        .foregroundStyle(MDEsqTheme.gold)
                }
            }
        }
    }

    private func sendQuestion() {
        let raw = userQuestion.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !raw.isEmpty else { return }
        userQuestion = ""
        let scrubbed = PHISanitizer.scrub(raw)

        let priorTurns: [EdgeAIChatTurn] = conversationHistory.dropFirst().map {
            EdgeAIChatTurn(role: $0.role, text: $0.text)
        }

        conversationHistory.append(
            CopilotMessageItem(
                role: "user",
                text: scrubbed.sanitizedText,
                phiRedacted: scrubbed.redactedCount,
                isOfflineFallback: false,
                statusNote: nil
            )
        )
        isThinking = true

        let targetState = selectedJurisdiction
        Task {
            defer {
                Task { @MainActor in
                    isThinking = false
                }
            }
            let result = await MDEsqEdgeAIClient.shared.askCopilotDetailed(
                prompt: scrubbed.sanitizedText,
                systemContext: "Interactive Multi-Turn Physician Legal Copilot Sheet. Jurisdiction: \(targetState).",
                jurisdiction: targetState,
                history: priorTurns
            )
            await MainActor.run {
                conversationHistory.append(
                    CopilotMessageItem(
                        role: "assistant",
                        text: result.text,
                        phiRedacted: 0,
                        isOfflineFallback: result.isOfflineFallback,
                        statusNote: result.statusNote
                    )
                )
                isThinking = false
                if result.isOfflineFallback {
                    MDEsqHaptics.warning()
                } else {
                    MDEsqHaptics.success()
                }
            }
        }
    }
}

// MARK: - Statutory Codebook & Ungated App Store Review Sheet (Light Mode)
private struct StatutesAndSettingsSheetView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.requestReview) private var requestReview

    var body: some View {
        NavigationStack {
            ZStack {
                MDEsqTheme.obsidian.ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        // SalishArk Studio Press Colophon & Surgeon's Clinical Note
                        VStack(alignment: .leading, spacing: 12) {
                            HStack(spacing: 14) {
                                SalishArkCrestView(size: 54, tint: MDEsqTheme.gold, secondaryTint: MDEsqTheme.emerald)
                                VStack(alignment: .leading, spacing: 3) {
                                    Text("SALISHARK CLINICAL-LEGAL STUDIO")
                                        .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                                        .foregroundStyle(MDEsqTheme.gold)
                                    Text("MD Esq. — Physician Defense Folio")
                                        .font(.system(size: 17, weight: .bold, design: .serif))
                                        .foregroundStyle(MDEsqTheme.ivory)
                                    Text("Pacific Northwest • Architected by A. Alex Mohit, MD")
                                        .font(.caption2.weight(.semibold))
                                        .foregroundStyle(MDEsqTheme.slateMuted)
                                }
                            }

                            Text("“Physicians spend decades mastering medicine and surgery, yet enter hospital contract negotiations, medical executive committee reviews, and depositions unarmed. SalishArk built MD Esq. so every practicing clinician carries an uncompromised statutory reference folio in their pocket.”")
                                .font(.system(size: 13, design: .serif))
                                .italic()
                                .foregroundStyle(MDEsqTheme.parchment)
                                .padding(12)
                                .background(MDEsqTheme.navyElevated)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                        .padding(16)
                        .background(MDEsqTheme.navyCard)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(MDEsqTheme.borderSubtle, lineWidth: 1)
                        )

                        // Rule 7 Persistent Ungated In-App Rating & Review Card
                        VStack(alignment: .leading, spacing: 10) {
                            HStack(alignment: .top, spacing: 10) {
                                Image(systemName: "star.bubble.fill")
                                    .font(.title3)
                                    .foregroundStyle(MDEsqTheme.gold)
                                VStack(alignment: .leading, spacing: 3) {
                                    Text("Built by a Surgeon to Protect Physicians")
                                        .font(.system(size: 16, weight: .bold, design: .serif))
                                        .foregroundStyle(MDEsqTheme.ivory)
                                    Text("MD Esq. is the only native medicolegal survival suite engineered specifically for physicians facing predatory contracts, sham peer review, and deposition cross-examination.")
                                        .font(.caption)
                                        .foregroundStyle(MDEsqTheme.slateMuted)
                                }
                            }

                            Button {
                                MDEsqHaptics.impactLight()
                                requestReview()
                            } label: {
                                Label("Rate MD Esq. on the App Store", systemImage: "star.fill")
                                    .font(.caption.weight(.bold))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 11)
                                    .background(MDEsqTheme.gold)
                                    .foregroundStyle(Color.white)
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                            }
                        }
                        .padding(16)
                        .background(MDEsqTheme.navyCard)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(MDEsqTheme.borderSubtle, lineWidth: 1)
                        )

                        // Washington State & Federal Statutory Codebook
                        VStack(alignment: .leading, spacing: 12) {
                            Text("WASHINGTON STATE & FEDERAL STATUTORY CODEBOOK")
                                .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                                .foregroundStyle(MDEsqTheme.gold)

                            ForEach(StatutoryDatabase.allStatutes) { stat in
                                VStack(alignment: .leading, spacing: 6) {
                                    HStack {
                                        Text(stat.jurisdiction)
                                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 2)
                                            .background(MDEsqTheme.royalSoft)
                                            .foregroundStyle(MDEsqTheme.gold)
                                            .clipShape(Capsule())
                                        Text(stat.code)
                                            .font(.system(size: 12, weight: .bold, design: .monospaced))
                                            .foregroundStyle(MDEsqTheme.ivory)
                                    }
                                    Text(stat.title)
                                        .font(.system(size: 15, weight: .bold, design: .serif))
                                        .foregroundStyle(MDEsqTheme.ivory)
                                    Text(stat.summary)
                                        .font(.caption)
                                        .foregroundStyle(MDEsqTheme.parchment)
                                    Text("Physician Impact: \(stat.clinicalImpact)")
                                        .font(.caption2.weight(.semibold))
                                        .foregroundStyle(MDEsqTheme.emerald)
                                }
                                .padding(14)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(MDEsqTheme.navyCard)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(MDEsqTheme.borderSubtle, lineWidth: 1)
                                )
                            }
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Text("LEGAL & REGULATORY NOTICE")
                                .font(.system(size: 10, weight: .bold, design: .monospaced))
                                .foregroundStyle(MDEsqTheme.slateMuted)
                            Text("MD Esq. provides statutory reference architecture, quantitative Fair Market Value benchmarking, and contract redline drafting intelligence for licensed physicians and surgeons. Use of this application does not create an attorney-client relationship. Always verify final contract execution and formal administrative filings with retained legal counsel in your jurisdiction.")
                                .font(.caption2)
                                .foregroundStyle(MDEsqTheme.slateMuted)
                            Text("© 2026 A. Alex Mohit. All rights reserved.")
                                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                                .foregroundStyle(MDEsqTheme.gold)
                                .padding(.top, 4)
                        }
                        .padding(16)
                        .background(MDEsqTheme.navyCard)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(MDEsqTheme.borderSubtle, lineWidth: 1)
                        )
                    }
                    .padding(16)
                }
            }
            .navigationTitle("Statutory Codebook")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .fontWeight(.semibold)
                        .foregroundStyle(MDEsqTheme.gold)
                }
            }
        }
    }
}

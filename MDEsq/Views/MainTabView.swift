import SwiftUI
import StoreKit

struct MainTabView: View {
    @AppStorage("mdesq_appearance_mode") private var appearanceModeRaw: String = MDEsqAppearanceMode.sunlit.rawValue
    @State private var selectedTab: Int = 0
    @State private var showCrisisTriageSheet: Bool = false
    @State private var showAICopilotSheet: Bool = false
    @State private var showStatutesAndSettingsSheet: Bool = false

    private var currentAppearance: MDEsqAppearanceMode {
        MDEsqAppearanceMode(rawValue: appearanceModeRaw) ?? .sunlit
    }

    init() {
        let dynamicBarBg = UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(red: 0.06, green: 0.09, blue: 0.16, alpha: 0.96)
                : UIColor(red: 0.96, green: 0.95, blue: 0.92, alpha: 0.96)
        }
        let dynamicTitleColor = UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(red: 0.98, green: 0.98, blue: 0.96, alpha: 1.0)
                : UIColor(red: 0.06, green: 0.09, blue: 0.16, alpha: 1.0)
        }

        let tabAppearance = UITabBarAppearance()
        tabAppearance.configureWithDefaultBackground()
        tabAppearance.backgroundColor = dynamicBarBg
        UITabBar.appearance().standardAppearance = tabAppearance
        UITabBar.appearance().scrollEdgeAppearance = tabAppearance

        let navAppearance = UINavigationBarAppearance()
        navAppearance.configureWithDefaultBackground()
        navAppearance.backgroundColor = dynamicBarBg
        navAppearance.titleTextAttributes = [
            .foregroundColor: dynamicTitleColor,
            .font: UIFont.systemFont(ofSize: 17, weight: .bold)
        ]
        navAppearance.largeTitleTextAttributes = [
            .foregroundColor: dynamicTitleColor
        ]
        UINavigationBar.appearance().standardAppearance = navAppearance
        UINavigationBar.appearance().scrollEdgeAppearance = navAppearance
    }

    private func cycleAppearanceMode() {
        MDEsqHaptics.selection()
        switch currentAppearance {
        case .sunlit:
            appearanceModeRaw = MDEsqAppearanceMode.midnight.rawValue
        case .midnight:
            appearanceModeRaw = MDEsqAppearanceMode.sunlit.rawValue
        case .system:
            appearanceModeRaw = MDEsqAppearanceMode.sunlit.rawValue
        }
    }

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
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

                FMVCalculatorView()
                    .tabItem {
                        Label("FMV & Stark", systemImage: "chart.bar.xaxis")
                    }
                    .tag(4)
            }
            .tint(MDEsqTheme.gold)

            // Floating Executive Command Dock (First-Hour Crisis 911 + AI Counsel + Theme Toggle + Statutes)
            HStack(spacing: 8) {
                Button {
                    MDEsqHaptics.impactMedium()
                    showCrisisTriageSheet = true
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "bolt.shield.fill")
                        Text("Crisis 911")
                            .font(.system(size: 11.5, weight: .bold))
                    }
                    .padding(.horizontal, 11)
                    .padding(.vertical, 9)
                    .background(MDEsqTheme.crimson)
                    .foregroundStyle(Color.white)
                    .clipShape(Capsule())
                }

                Button {
                    MDEsqHaptics.impactMedium()
                    showAICopilotSheet = true
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "sparkles")
                        Text("AI Counsel")
                            .font(.system(size: 11.5, weight: .bold))
                    }
                    .padding(.horizontal, 11)
                    .padding(.vertical, 9)
                    .background(MDEsqTheme.gold)
                    .foregroundStyle(MDEsqTheme.obsidian)
                    .clipShape(Capsule())
                }

                Button {
                    cycleAppearanceMode()
                } label: {
                    Image(systemName: currentAppearance == .midnight ? "sun.max.fill" : "moon.stars.fill")
                        .font(.system(size: 13, weight: .bold))
                        .padding(9)
                        .background(MDEsqTheme.navyCard)
                        .foregroundStyle(MDEsqTheme.gold)
                        .clipShape(Circle())
                        .overlay(
                            Circle()
                                .stroke(MDEsqTheme.borderSubtle, lineWidth: 1)
                        )
                }
                .accessibilityLabel("Toggle Sunlit or Midnight Theme")

                Button {
                    MDEsqHaptics.selection()
                    showStatutesAndSettingsSheet = true
                } label: {
                    Image(systemName: "text.book.closed.fill")
                        .font(.system(size: 13, weight: .bold))
                        .padding(9)
                        .background(MDEsqTheme.navyCard)
                        .foregroundStyle(MDEsqTheme.gold)
                        .clipShape(Circle())
                        .overlay(
                            Circle()
                                .stroke(MDEsqTheme.borderSubtle, lineWidth: 1)
                        )
                }
                .accessibilityLabel("Statutes and Settings")
            }
            .padding(.trailing, 14)
            .padding(.bottom, 62)
            .shadow(color: .black.opacity(0.18), radius: 10, y: 4)
        }
        .sheet(isPresented: $showCrisisTriageSheet) {
            CrisisPlaybookSheetView()
        }
        .sheet(isPresented: $showAICopilotSheet) {
            AILegalCopilotSheetView()
        }
        .sheet(isPresented: $showStatutesAndSettingsSheet) {
            StatutesAndSettingsSheetView()
        }
    }
}

// MARK: - Interactive 2x3 First-Hour Physician Crisis Triage Command Center (Tier 2)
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
        default: return "bolt.shield.fill"
        }
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                MDEsqTheme.obsidian.ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        // Top Executive Triage Header
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Label("FIRST-HOUR PHYSICIAN CRISIS TRIAGE", systemImage: "bolt.shield.fill")
                                    .font(.system(size: 10, weight: .black, design: .monospaced))
                                    .foregroundStyle(MDEsqTheme.crimson)
                                Spacer()
                                Text("TAP SCENARIO")
                                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                                    .foregroundStyle(MDEsqTheme.gold)
                            }
                            Text("What Just Happened? Select Your 60-Minute Protocol")
                                .font(.system(size: 19, weight: .bold, design: .serif))
                                .foregroundStyle(MDEsqTheme.ivory)
                        }
                        .padding(14)
                        .background(MDEsqTheme.navyCard)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(MDEsqTheme.crimson.opacity(0.35), lineWidth: 1)
                        )

                        // Interactive 2x3 Emergency Grid Selector
                        LazyVGrid(columns: gridColumns, spacing: 10) {
                            ForEach(CrisisPlaybookDatabase.allPlaybooks) { item in
                                let isSelected = item.id == selectedPlaybookID
                                Button {
                                    MDEsqHaptics.selection()
                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        selectedPlaybookID = item.id
                                    }
                                } label: {
                                    VStack(alignment: .leading, spacing: 6) {
                                        HStack {
                                            Image(systemName: safeSymbolName(for: item))
                                                .font(.system(size: 16, weight: .bold))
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
                                    .padding(12)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(isSelected ? MDEsqTheme.crimson : MDEsqTheme.navyCard)
                                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 14, style: .continuous)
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
                                    .background(MDEsqTheme.crimson.opacity(0.15))
                                    .foregroundStyle(MDEsqTheme.crimson)
                                    .clipShape(Capsule())
                            }

                            Text(item.title)
                                .font(.system(size: 18, weight: .bold, design: .serif))
                                .foregroundStyle(MDEsqTheme.ivory)

                            // Fatal Trap Box
                            VStack(alignment: .leading, spacing: 4) {
                                Text("FATAL FIRST-HOUR MISTAKE TO AVOID")
                                    .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                                    .foregroundStyle(MDEsqTheme.crimson)
                                Text(item.fatalTrap)
                                    .font(.caption)
                                    .foregroundStyle(MDEsqTheme.parchment)
                            }
                            .padding(12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(MDEsqTheme.crimson.opacity(0.09))
                            .clipShape(RoundedRectangle(cornerRadius: 10))

                            // Action Steps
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
                                            .font(.caption)
                                            .foregroundStyle(MDEsqTheme.ivory)
                                    }
                                }
                            }

                            // Verbatim Script Box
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
                                        Label("Copy Script", systemImage: "doc.on.doc")
                                            .font(.caption2.weight(.bold))
                                            .padding(.horizontal, 9)
                                            .padding(.vertical, 4)
                                            .background(MDEsqTheme.gold.opacity(0.18))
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

                            Text("Statutory Anchor: \(item.statutoryAnchor)")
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
                    .foregroundStyle(MDEsqTheme.obsidian)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(MDEsqTheme.gold)
                    .clipShape(Capsule())
                    .padding(.bottom, 16)
                }
            }
            .navigationTitle("First-Hour Crisis Triage")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(MDEsqTheme.gold)
                }
            }
        }
    }
}

// MARK: - Global Multi-Turn AI Legal Copilot Sheet (Cloudflare Edge + Explicit Offline Disclosure)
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
            text: "MD Esq. Multi-Turn Legal Copilot online. Ask any question regarding Washington non-competes (RCW 49.62 & ESHB 1155), physician invention rights (RCW 49.44.140), WMC 14-day Letters of Cooperation, HCQIA 30-day summary suspensions, or Stark Law FMV safe harbors. Multi-turn context and on-device PHI scrubbing are active.",
            phiRedacted: 0,
            isOfflineFallback: false,
            statusNote: "Ready • Multi-Turn Context Enabled"
        )
    ]
    @State private var isThinking: Bool = false

    private let jurisdictions = ["WA", "OR", "CA", "NY", "Federal"]

    private let quickPrompts = [
        "How do I void a 25-mile hospital non-compete in WA under RCW 49.62 & ESHB 1155?",
        "Can my hospital claim ownership of a medical app I built at home (RCW 49.44.140)?",
        "I just received a 14-day WMC Letter of Cooperation. What are my first 3 steps?",
        "Give me a Reptile defense answer for an incidental durotomy deposition question."
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                MDEsqTheme.obsidian.ignoresSafeArea()

                VStack(spacing: 0) {
                    // HIPAA / PHI Shield Banner
                    HStack(spacing: 8) {
                        Image(systemName: "lock.shield.fill")
                            .foregroundStyle(MDEsqTheme.emerald)
                        Text("On-Device Regex PHI Scrubber • Multi-Turn Cloudflare Edge AI")
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .foregroundStyle(MDEsqTheme.emerald)
                        Spacer()
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(MDEsqTheme.emerald.opacity(0.1))

                    // Jurisdiction Selector Bar
                    HStack(spacing: 6) {
                        ForEach(jurisdictions, id: \.self) { stateCode in
                            let isSelected = selectedJurisdiction == stateCode
                            Button {
                                MDEsqHaptics.selection()
                                selectedJurisdiction = stateCode
                            } label: {
                                Text(stateCode)
                                    .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 6)
                                    .background(isSelected ? MDEsqTheme.gold : MDEsqTheme.navyCard)
                                    .foregroundStyle(isSelected ? MDEsqTheme.obsidian : MDEsqTheme.slateMuted)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 10)

                    ScrollView {
                        VStack(alignment: .leading, spacing: 14) {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(quickPrompts, id: \.self) { preset in
                                        Button {
                                            userQuestion = preset
                                            sendQuestion()
                                        } label: {
                                            Text(preset)
                                                .font(.caption)
                                                .padding(.horizontal, 12)
                                                .padding(.vertical, 8)
                                                .background(MDEsqTheme.navyElevated)
                                                .foregroundStyle(MDEsqTheme.parchment)
                                                .clipShape(Capsule())
                                        }
                                    }
                                }
                            }

                            ForEach(conversationHistory) { msg in
                                VStack(alignment: .leading, spacing: 6) {
                                    HStack {
                                        Text(msg.role == "user" ? "PHYSICIAN INQUIRY" : (msg.isOfflineFallback ? "OFFLINE STATUTORY FALLBACK" : "MD ESQ. LIVE COPILOT"))
                                            .font(.system(size: 9, weight: .bold, design: .monospaced))
                                            .foregroundStyle(msg.role == "user" ? MDEsqTheme.slateMuted : (msg.isOfflineFallback ? MDEsqTheme.amber : MDEsqTheme.gold))
                                        if msg.phiRedacted > 0 {
                                            Text("\(msg.phiRedacted) PHI Scrubbed")
                                                .font(.system(size: 9, weight: .bold, design: .monospaced))
                                                .foregroundStyle(MDEsqTheme.emerald)
                                        }
                                        if let note = msg.statusNote, msg.role == "assistant" {
                                            Text("• \(note)")
                                                .font(.system(size: 9, design: .monospaced))
                                                .foregroundStyle(msg.isOfflineFallback ? MDEsqTheme.amber : MDEsqTheme.emerald)
                                                .lineLimit(1)
                                        }
                                        Spacer()
                                        if msg.role == "assistant" {
                                            Button {
                                                UIPasteboard.general.string = msg.text
                                                MDEsqHaptics.success()
                                            } label: {
                                                Image(systemName: "doc.on.doc")
                                                    .font(.caption2)
                                                    .foregroundStyle(MDEsqTheme.goldLight)
                                            }
                                        }
                                    }

                                    Text(msg.text)
                                        .font(.system(size: 13.5, design: msg.role == "assistant" ? .serif : .default))
                                        .foregroundStyle(MDEsqTheme.ivory)
                                }
                                .padding(14)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(msg.role == "user" ? MDEsqTheme.navyElevated : MDEsqTheme.navyCard)
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14)
                                        .stroke(msg.isOfflineFallback ? MDEsqTheme.amber : (msg.role == "assistant" ? MDEsqTheme.borderSubtle : Color.clear), lineWidth: 1)
                                )
                            }

                            if isThinking {
                                HStack(spacing: 10) {
                                    ProgressView().tint(MDEsqTheme.gold)
                                    Text("Analyzing \(selectedJurisdiction) & Federal Statutory Authority…")
                                        .font(.caption)
                                        .foregroundStyle(MDEsqTheme.goldLight)
                                }
                                .padding(12)
                            }
                        }
                        .padding(16)
                    }

                    // Input Bar
                    HStack(spacing: 10) {
                        TextField("Ask a contract, WMC, peer review, or follow-up question…", text: $userQuestion)
                            .font(.subheadline)
                            .foregroundStyle(MDEsqTheme.ivory)
                            .padding(12)
                            .background(MDEsqTheme.navyCard)
                            .clipShape(RoundedRectangle(cornerRadius: 12))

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
                    .background(MDEsqTheme.navyElevated)
                }
            }
            .navigationTitle("AI Medicolegal Copilot")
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

        // Build multi-turn history excluding the welcome banner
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

// MARK: - Statutory Codebook, Appearance Switcher & Ungated App Store Review Sheet (Rule 7 Compliant)
private struct StatutesAndSettingsSheetView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.requestReview) private var requestReview
    @AppStorage("mdesq_appearance_mode") private var appearanceModeRaw: String = MDEsqAppearanceMode.sunlit.rawValue

    var body: some View {
        NavigationStack {
            ZStack {
                MDEsqTheme.obsidian.ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        // Display & Editorial Theme Picker Card
                        VStack(alignment: .leading, spacing: 10) {
                            Label("EDITORIAL FOLIO APPEARANCE", systemImage: "sun.max.fill")
                                .font(.system(size: 10, weight: .bold, design: .monospaced))
                                .foregroundStyle(MDEsqTheme.gold)
                            Text("Choose between high-contrast Sunlit Alabaster for bright clinic/hospital environments or Midnight Chambers for low-light reading.")
                                .font(.caption)
                                .foregroundStyle(MDEsqTheme.slateMuted)

                            Picker("Appearance Mode", selection: $appearanceModeRaw) {
                                ForEach(MDEsqAppearanceMode.allCases, id: \.rawValue) { mode in
                                    Text(mode.rawValue).tag(mode.rawValue)
                                }
                            }
                            .pickerStyle(.segmented)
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
                            HStack {
                                Image(systemName: "star.bubble.fill")
                                    .font(.title3)
                                    .foregroundStyle(MDEsqTheme.gold)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Built by a Surgeon to Protect Physicians")
                                        .font(.system(size: 16, weight: .bold, design: .serif))
                                        .foregroundStyle(MDEsqTheme.ivory)
                                    Text("MD Esq. is the only native medicolegal survival suite engineered specifically for physicians facing predatory hospital contracts, sham peer review, and courtroom cross-examination.")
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
                                    .foregroundStyle(MDEsqTheme.obsidian)
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                            }
                        }
                        .padding(16)
                        .background(MDEsqTheme.navyCard)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(MDEsqTheme.gold.opacity(0.45), lineWidth: 1)
                        )

                        // Washington State & Federal Statutory Codebook
                        VStack(alignment: .leading, spacing: 12) {
                            Text("WASHINGTON STATE & FEDERAL STATUTORY CODEBOOK")
                                .font(.system(size: 10, weight: .bold, design: .monospaced))
                                .foregroundStyle(MDEsqTheme.gold)

                            ForEach(StatutoryDatabase.allStatutes) { stat in
                                VStack(alignment: .leading, spacing: 6) {
                                    HStack {
                                        Text(stat.jurisdiction)
                                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                                            .padding(.horizontal, 7)
                                            .padding(.vertical, 2)
                                            .background(MDEsqTheme.gold.opacity(0.2))
                                            .foregroundStyle(MDEsqTheme.gold)
                                            .clipShape(Capsule())
                                        Text(stat.code)
                                            .font(.system(size: 12, weight: .bold, design: .monospaced))
                                            .foregroundStyle(MDEsqTheme.goldLight)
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
                                .padding(12)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(MDEsqTheme.navyCard)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(MDEsqTheme.borderSubtle, lineWidth: 1)
                                )
                            }
                        }

                        // Legal Disclaimer & Copyright Footer (Rule 7)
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
                    }
                    .padding(16)
                }
            }
            .navigationTitle("Codebook & Appearance")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(MDEsqTheme.gold)
                }
            }
        }
    }
}

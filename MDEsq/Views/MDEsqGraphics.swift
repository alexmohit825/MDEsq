import SwiftUI

// MARK: - 1. SalishArk Bespoke Geometric Brand Crest (Salish Sea Waves + Surgical Pillar + Judicial Scales)

struct SalishArkCrestView: View {
    var size: CGFloat = 48
    var tint: Color = MDEsqTheme.gold
    var secondaryTint: Color = MDEsqTheme.emerald

    var body: some View {
        Canvas { ctx, sz in
            let w = sz.width
            let h = sz.height
            let cx = w * 0.5

            // Outer architectural double crest ring
            let outerRect = CGRect(x: 2, y: 2, width: w - 4, height: h - 4)
            ctx.stroke(Path(ellipseIn: outerRect), with: .color(tint.opacity(0.28)), lineWidth: max(1.2, w * 0.03))
            let innerRect = outerRect.insetBy(dx: w * 0.08, dy: h * 0.08)
            ctx.stroke(Path(ellipseIn: innerRect), with: .color(tint.opacity(0.16)), lineWidth: max(0.8, w * 0.018))

            // Central upright surgical pillar / scalpel spine
            var pillar = Path()
            pillar.move(to: CGPoint(x: cx, y: h * 0.20))
            pillar.addLine(to: CGPoint(x: cx, y: h * 0.68))
            ctx.stroke(pillar, with: .color(tint), style: StrokeStyle(lineWidth: max(1.8, w * 0.055), lineCap: .round))

            // Apex compass diamond (Salish North Star)
            var star = Path()
            let sy = h * 0.19
            let sr = w * 0.055
            star.move(to: CGPoint(x: cx, y: sy - sr))
            star.addLine(to: CGPoint(x: cx + sr, y: sy))
            star.addLine(to: CGPoint(x: cx, y: sy + sr))
            star.addLine(to: CGPoint(x: cx - sr, y: sy))
            star.closeSubpath()
            ctx.fill(star, with: .color(tint))

            // Balanced judicial scales beam & arcs
            var beam = Path()
            beam.move(to: CGPoint(x: w * 0.26, y: h * 0.36))
            beam.addQuadCurve(to: CGPoint(x: w * 0.74, y: h * 0.36), control: CGPoint(x: cx, y: h * 0.31))
            ctx.stroke(beam, with: .color(tint), style: StrokeStyle(lineWidth: max(1.4, w * 0.04), lineCap: .round))

            // Left & right minimalist scale bowls
            for sideX in [w * 0.27, w * 0.73] {
                var pan = Path()
                pan.move(to: CGPoint(x: sideX - w * 0.075, y: h * 0.49))
                pan.addQuadCurve(
                    to: CGPoint(x: sideX + w * 0.075, y: h * 0.49),
                    control: CGPoint(x: sideX, y: h * 0.57)
                )
                ctx.stroke(pan, with: .color(tint.opacity(0.9)), style: StrokeStyle(lineWidth: max(1.2, w * 0.032), lineCap: .round))

                var hanger = Path()
                hanger.move(to: CGPoint(x: sideX, y: h * 0.36))
                hanger.addLine(to: CGPoint(x: sideX, y: h * 0.49))
                ctx.stroke(hanger, with: .color(tint.opacity(0.45)), lineWidth: max(0.8, w * 0.02))
            }

            // Layered Salish Sea geometric coastal wave arcs at base
            for (idx, yFrac) in [0.69, 0.77].enumerated() {
                var wave = Path()
                let y = h * yFrac
                let span = idx == 0 ? 0.26 : 0.19
                wave.move(to: CGPoint(x: cx - w * span, y: y))
                wave.addQuadCurve(to: CGPoint(x: cx, y: y), control: CGPoint(x: cx - w * span * 0.5, y: y - h * 0.055))
                wave.addQuadCurve(to: CGPoint(x: cx + w * span, y: y), control: CGPoint(x: cx + w * span * 0.5, y: y + h * 0.055))
                ctx.stroke(
                    wave,
                    with: .color(idx == 0 ? secondaryTint : tint.opacity(0.65)),
                    style: StrokeStyle(lineWidth: max(1.3, w * 0.038), lineCap: .round)
                )
            }
        }
        .frame(width: size, height: size)
    }
}

// MARK: - 2. Contracts Tab: Bespoke Legal Folio & Redline Loupe Header Graphic

struct ContractIntakeIllustrationView: View {
    var body: some View {
        Canvas { ctx, size in
            let w = size.width
            let h = size.height

            // Soft radial glow backdrop
            let glowRect = CGRect(x: w * 0.08, y: h * 0.05, width: w * 0.84, height: h * 0.90)
            ctx.fill(Path(ellipseIn: glowRect), with: .color(MDEsqTheme.royalSoft))

            // Stylized folded contract sheet
            let docRect = CGRect(x: w * 0.20, y: h * 0.10, width: w * 0.46, height: h * 0.78)
            ctx.fill(Path(roundedRect: docRect, cornerRadius: 8), with: .color(Color.white))
            ctx.stroke(Path(roundedRect: docRect, cornerRadius: 8), with: .color(MDEsqTheme.borderSubtle), lineWidth: 1.5)

            // Faux statutory text lines + highlighted redline strike & emerald insert
            let lineSpecs: [(CGFloat, CGFloat, Color)] = [
                (0.22, 0.28, MDEsqTheme.ivory.opacity(0.75)),
                (0.32, 0.34, MDEsqTheme.slateMuted.opacity(0.35)),
                (0.42, 0.31, MDEsqTheme.crimson.opacity(0.75)),   // Redlined predatory trap
                (0.52, 0.35, MDEsqTheme.emerald.opacity(0.85)),   // Protective replacement
                (0.62, 0.26, MDEsqTheme.slateMuted.opacity(0.35)),
                (0.72, 0.22, MDEsqTheme.gold.opacity(0.70))
            ]
            for (yFrac, widthFrac, col) in lineSpecs {
                let y = h * yFrac
                var p = Path()
                p.move(to: CGPoint(x: w * 0.26, y: y))
                p.addLine(to: CGPoint(x: w * (0.26 + widthFrac), y: y))
                ctx.stroke(p, with: .color(col), style: StrokeStyle(lineWidth: 3.0, lineCap: .round))
            }

            // Inspection Loupe / Shield overlapping bottom-right
            let loupeCenter = CGPoint(x: w * 0.67, y: h * 0.56)
            let loupeR = min(w, h) * 0.22
            let loupeCircle = CGRect(x: loupeCenter.x - loupeR, y: loupeCenter.y - loupeR, width: loupeR * 2, height: loupeR * 2)
            ctx.fill(Path(ellipseIn: loupeCircle), with: .color(Color.white))
            ctx.stroke(Path(ellipseIn: loupeCircle), with: .color(MDEsqTheme.gold), lineWidth: 2.8)

            // Loupe handle
            var handle = Path()
            handle.move(to: CGPoint(x: loupeCenter.x + loupeR * 0.72, y: loupeCenter.y + loupeR * 0.72))
            handle.addLine(to: CGPoint(x: loupeCenter.x + loupeR * 1.28, y: loupeCenter.y + loupeR * 1.28))
            ctx.stroke(handle, with: .color(MDEsqTheme.gold), style: StrokeStyle(lineWidth: 4.0, lineCap: .round))

            // Precision checkmark inside loupe
            var check = Path()
            check.move(to: CGPoint(x: loupeCenter.x - loupeR * 0.38, y: loupeCenter.y + loupeR * 0.04))
            check.addLine(to: CGPoint(x: loupeCenter.x - loupeR * 0.06, y: loupeCenter.y + loupeR * 0.34))
            check.addLine(to: CGPoint(x: loupeCenter.x + loupeR * 0.44, y: loupeCenter.y - loupeR * 0.26))
            ctx.stroke(check, with: .color(MDEsqTheme.emerald), style: StrokeStyle(lineWidth: 2.6, lineCap: .round, lineJoin: .round))
        }
        .frame(width: 78, height: 68)
    }
}

// MARK: - 3. Contracts Tab: Precision 180-Degree Radial Risk Gauge + 9-Rule Heatmap Strip

struct ContractRiskGaugeView: View {
    let score: Int
    let grade: String
    let rules: [ContractClauseRule]
    let flaggedIDs: Set<String>

    private var gradeColor: Color {
        switch grade {
        case "A", "B": return MDEsqTheme.emerald
        case "C": return MDEsqTheme.amber
        default: return MDEsqTheme.crimson
        }
    }

    var body: some View {
        VStack(spacing: 10) {
            ZStack(alignment: .bottom) {
                Canvas { ctx, size in
                    let w = size.width
                    let h = size.height
                    let center = CGPoint(x: w * 0.5, y: h - 10)
                    let radius = min(w * 0.44, h - 18)

                    // Background 180-deg track
                    var track = Path()
                    track.addArc(center: center, radius: radius, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false)
                    ctx.stroke(track, with: .color(MDEsqTheme.navyElevated), style: StrokeStyle(lineWidth: 11, lineCap: .round))

                    // Subtle calibrated graduation tick marks along inner rim
                    for step in 0...10 {
                        let deg = 180.0 - (Double(step) * 18.0)
                        let rad = deg * .pi / 180.0
                        let rIn = radius - 13
                        let rOut = radius - 8
                        var tick = Path()
                        tick.move(to: CGPoint(x: center.x + CGFloat(cos(rad)) * rIn, y: center.y - CGFloat(sin(rad)) * rIn))
                        tick.addLine(to: CGPoint(x: center.x + CGFloat(cos(rad)) * rOut, y: center.y - CGFloat(sin(rad)) * rOut))
                        ctx.stroke(tick, with: .color(MDEsqTheme.borderSubtle), lineWidth: step % 5 == 0 ? 1.8 : 1.0)
                    }

                    // Active value arc
                    let fraction = max(0.05, min(1.0, Double(score) / 100.0))
                    let endDeg = 180.0 + (fraction * 180.0)
                    var fillArc = Path()
                    fillArc.addArc(center: center, radius: radius, startAngle: .degrees(180), endAngle: .degrees(endDeg), clockwise: false)
                    ctx.stroke(fillArc, with: .color(gradeColor), style: StrokeStyle(lineWidth: 11, lineCap: .round))
                }
                .frame(width: 136, height: 82)

                VStack(spacing: 0) {
                    Text(grade)
                        .font(.system(size: 30, weight: .black, design: .serif))
                        .foregroundStyle(gradeColor)
                    Text("\(score)/100 PTS")
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .foregroundStyle(MDEsqTheme.slateMuted)
                        .contentTransition(.numericText())
                }
                .padding(.bottom, 2)
            }

            // 9-Segment Visual Clause Risk Heatmap Strip
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 3) {
                    ForEach(rules) { rule in
                        let isFlagged = flaggedIDs.contains(rule.id)
                        let segColor: Color = {
                            guard isFlagged else { return MDEsqTheme.emerald.opacity(0.35) }
                            switch rule.severity {
                            case .critical: return MDEsqTheme.crimson
                            case .high: return MDEsqTheme.amber
                            case .moderate: return MDEsqTheme.gold
                            }
                        }()
                        RoundedRectangle(cornerRadius: 3)
                            .fill(segColor)
                            .frame(height: 6)
                    }
                }
                HStack {
                    Text("9-CLAUSE RISK HEATMAP")
                        .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                        .foregroundStyle(MDEsqTheme.slateMuted)
                    Spacer()
                    Text("\(rules.count - flaggedIDs.count) Clear • \(flaggedIDs.count) Flagged")
                        .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                        .foregroundStyle(flaggedIDs.isEmpty ? MDEsqTheme.emerald : MDEsqTheme.crimson)
                }
            }
        }
    }
}

// MARK: - 4. Contracts Tab: Strike -> Insert Editorial Flow Connector

struct RedlineFlowConnectorView: View {
    var body: some View {
        HStack(spacing: 8) {
            Rectangle()
                .fill(MDEsqTheme.borderSubtle)
                .frame(height: 1)
            HStack(spacing: 4) {
                Image(systemName: "arrow.down.circle.fill")
                    .font(.system(size: 11))
                    .foregroundStyle(MDEsqTheme.emerald)
                Text("REPLACE WITH PROTECTIVE CLAUSE")
                    .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                    .foregroundStyle(MDEsqTheme.emerald)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(MDEsqTheme.emeraldSoft)
            .clipShape(Capsule())
            Rectangle()
                .fill(MDEsqTheme.borderSubtle)
                .frame(height: 1)
        }
        .padding(.vertical, 2)
    }
}

// MARK: - 5. Peer Review Tab: Live 30-Day HCQIA NPDB Cliff Runway Graphic

struct NPDB30DayRunwayView: View {
    let suspensionStartDate: Date

    private var elapsedDays: Int {
        let cal = Calendar.current
        let start = cal.startOfDay(for: suspensionStartDate)
        let today = cal.startOfDay(for: Date())
        return cal.dateComponents([.day], from: start, to: today).day ?? 0
    }

    private var clampedProgress: Double {
        max(0.0, min(1.0, Double(elapsedDays) / 31.0))
    }

    private var statusBadgeText: String {
        if elapsedDays < 0 {
            return "Starts in \(-elapsedDays)d"
        } else if elapsedDays <= 29 {
            return "\(30 - elapsedDays)d Remaining Before NPDB Cliff"
        } else {
            return "Day \(elapsedDays) — Past 30-Day NPDB Trigger"
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("30-DAY FEDERAL NPDB RUNWAY")
                    .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                    .foregroundStyle(MDEsqTheme.slateMuted)
                Spacer()
                Text(statusBadgeText)
                    .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background((elapsedDays > 29 ? MDEsqTheme.crimson : (elapsedDays >= 14 ? MDEsqTheme.amber : MDEsqTheme.emerald)).opacity(0.14))
                    .foregroundStyle(elapsedDays > 29 ? MDEsqTheme.crimson : (elapsedDays >= 14 ? MDEsqTheme.amber : MDEsqTheme.emerald))
                    .clipShape(Capsule())
            }

            Canvas { ctx, size in
                let w = size.width
                let barY = size.height * 0.52
                let barH: CGFloat = 10
                let leftPad: CGFloat = 6
                let usableW = w - leftPad * 2

                // Zone 1: Days 0–14 (Abeyance Window - Emerald/Blue)
                let d14X = leftPad + usableW * (14.0 / 31.0)
                let d29X = leftPad + usableW * (29.0 / 31.0)
                let d30X = leftPad + usableW * (30.0 / 31.0)

                ctx.fill(Path(roundedRect: CGRect(x: leftPad, y: barY - barH / 2, width: d14X - leftPad, height: barH), cornerRadius: 5), with: .color(MDEsqTheme.emerald.opacity(0.30)))
                ctx.fill(Path(CGRect(x: d14X, y: barY - barH / 2, width: d29X - d14X, height: barH)), with: .color(MDEsqTheme.amber.opacity(0.35)))
                ctx.fill(Path(roundedRect: CGRect(x: d29X, y: barY - barH / 2, width: (leftPad + usableW) - d29X, height: barH), cornerRadius: 4), with: .color(MDEsqTheme.crimson.opacity(0.85)))

                // Day 14 & Day 30 vertical milestone ticks
                for (xPos, col) in [(d14X, MDEsqTheme.amber), (d30X, MDEsqTheme.crimson)] {
                    var tick = Path()
                    tick.move(to: CGPoint(x: xPos, y: barY - 12))
                    tick.addLine(to: CGPoint(x: xPos, y: barY + 12))
                    ctx.stroke(tick, with: .color(col), style: StrokeStyle(lineWidth: 2, lineCap: .round))
                }

                // Live TODAY Marker Pin
                let pinX = leftPad + usableW * clampedProgress
                var pin = Path()
                pin.move(to: CGPoint(x: pinX, y: barY - 15))
                pin.addLine(to: CGPoint(x: pinX - 5, y: barY - 22))
                pin.addLine(to: CGPoint(x: pinX + 5, y: barY - 22))
                pin.closeSubpath()
                ctx.fill(pin, with: .color(MDEsqTheme.ivory))

                let dotRect = CGRect(x: pinX - 5, y: barY - 5, width: 10, height: 10)
                ctx.fill(Path(ellipseIn: dotRect), with: .color(MDEsqTheme.ivory))
                ctx.stroke(Path(ellipseIn: dotRect), with: .color(Color.white), lineWidth: 2)
            }
            .frame(height: 44)

            HStack {
                Text("Day 0")
                Spacer()
                Text("Day 14 • Abeyance")
                    .foregroundStyle(MDEsqTheme.amber)
                Spacer()
                Text("Day 30 • NPDB Cliff")
                    .foregroundStyle(MDEsqTheme.crimson)
            }
            .font(.system(size: 9, weight: .bold, design: .monospaced))
            .foregroundStyle(MDEsqTheme.slateMuted)
        }
        .padding(12)
        .background(MDEsqTheme.navyElevated)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - 6. Peer Review Tab: Calibrated 3-Zone Sham Peer Review Meter

struct ShamSeverityGaugeBar: View {
    let score: Int

    var body: some View {
        VStack(spacing: 4) {
            GeometryReader { geo in
                let w = geo.size.width
                let clamped = CGFloat(max(0, min(100, score))) / 100.0
                ZStack(alignment: .leading) {
                    HStack(spacing: 2) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(MDEsqTheme.emerald.opacity(0.32))
                            .frame(width: w * 0.20)
                        Rectangle()
                            .fill(MDEsqTheme.amber.opacity(0.35))
                            .frame(width: w * 0.25)
                        RoundedRectangle(cornerRadius: 4)
                            .fill(MDEsqTheme.crimson.opacity(0.35))
                            .frame(maxWidth: .infinity)
                    }
                    .frame(height: 10)

                    // Active fill overlay
                    RoundedRectangle(cornerRadius: 4)
                        .fill(score >= 45 ? MDEsqTheme.crimson : (score >= 20 ? MDEsqTheme.amber : MDEsqTheme.emerald))
                        .frame(width: max(8, w * clamped), height: 10)
                        .animation(.easeOut(duration: 0.25), value: score)
                }
            }
            .frame(height: 12)

            HStack {
                Text("0–19 HCQIA Safe")
                    .foregroundStyle(MDEsqTheme.emerald)
                Spacer()
                Text("20–44 Defects")
                    .foregroundStyle(MDEsqTheme.amber)
                Spacer()
                Text("45+ Bad-Faith / Sham")
                    .foregroundStyle(MDEsqTheme.crimson)
            }
            .font(.system(size: 8.5, weight: .bold, design: .monospaced))
        }
    }
}

// MARK: - 7. FMV Tab: Horizontal Stacked Compensation & Call Subsidy Breakdown Bar

struct CompStackBreakdownBar: View {
    let baseSalary: Int
    let wRVUBonus: Int
    let paidCallComp: Int
    let uncompCallLoss: Int

    private var totalVisualValue: Double {
        Double(max(1, baseSalary + wRVUBonus + paidCallComp + uncompCallLoss))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("COMPENSATION COMPOSITION & CALL DILUTION")
                    .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                    .foregroundStyle(MDEsqTheme.slateMuted)
                Spacer()
                Text("Total Cash: $\((baseSalary + wRVUBonus + paidCallComp).formatted())")
                    .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                    .foregroundStyle(MDEsqTheme.ivory)
            }

            GeometryReader { geo in
                let w = geo.size.width
                let baseW = w * (Double(baseSalary) / totalVisualValue)
                let bonusW = w * (Double(wRVUBonus) / totalVisualValue)
                let callW = w * (Double(paidCallComp) / totalVisualValue)
                let lossW = w * (Double(uncompCallLoss) / totalVisualValue)

                HStack(spacing: 2) {
                    if baseSalary > 0 {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(MDEsqTheme.gold)
                            .frame(width: max(6, baseW))
                    }
                    if wRVUBonus > 0 {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(MDEsqTheme.emerald)
                            .frame(width: max(6, bonusW))
                    }
                    if paidCallComp > 0 {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.cyan)
                            .frame(width: max(6, callW))
                    }
                    if uncompCallLoss > 0 {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(MDEsqTheme.amber.opacity(0.28))
                            .overlay(
                                RoundedRectangle(cornerRadius: 4)
                                    .stroke(MDEsqTheme.amber, style: StrokeStyle(lineWidth: 1.2, dash: [3, 2]))
                            )
                            .frame(width: max(8, lossW))
                    }
                }
            }
            .frame(height: 14)

            HStack(spacing: 10) {
                legendDot(color: MDEsqTheme.gold, label: "Base")
                if wRVUBonus > 0 {
                    legendDot(color: MDEsqTheme.emerald, label: "wRVU +$\(wRVUBonus / 1000)k")
                }
                if paidCallComp > 0 {
                    legendDot(color: .cyan, label: "Call +$\(paidCallComp / 1000)k")
                }
                if uncompCallLoss > 0 {
                    legendDot(color: MDEsqTheme.amber, label: "Unpaid Call -$\(uncompCallLoss / 1000)k")
                }
                Spacer()
            }
        }
        .padding(12)
        .background(MDEsqTheme.navyElevated)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func legendDot(color: Color, label: String) -> some View {
        HStack(spacing: 4) {
            Circle().fill(color).frame(width: 7, height: 7)
            Text(label)
                .font(.system(size: 9.5, weight: .semibold, design: .monospaced))
                .foregroundStyle(MDEsqTheme.parchment)
                .lineLimit(1)
        }
    }
}

// MARK: - 8. Deposition Tab: Dual-Ring Breathing Cadence Radar & Mastery Ring

struct DepositionBreathingRadarView: View {
    let secondsElapsed: Int
    let isRunning: Bool

    var body: some View {
        ZStack {
            Canvas { ctx, size in
                let center = CGPoint(x: size.width / 2, y: size.height / 2)
                let maxR = min(size.width, size.height) * 0.45

                // Concentric calm breathing sonar rings
                for factor in [0.68, 0.84, 1.0] {
                    let r = maxR * factor
                    let rect = CGRect(x: center.x - r, y: center.y - r, width: r * 2, height: r * 2)
                    ctx.stroke(
                        Path(ellipseIn: rect),
                        with: .color((secondsElapsed == 5 ? MDEsqTheme.emerald : MDEsqTheme.gold).opacity(isRunning ? 0.16 : 0.08)),
                        lineWidth: 1.2
                    )
                }

                // 5 perimeter second-tick markers
                for sec in 0..<5 {
                    let angle = (Double(sec) * 72.0 - 90.0) * .pi / 180.0
                    let r = maxR * 0.96
                    let pt = CGPoint(x: center.x + CGFloat(cos(angle)) * r, y: center.y + CGFloat(sin(angle)) * r)
                    let reached = sec < secondsElapsed
                    let dotRect = CGRect(x: pt.x - 4.5, y: pt.y - 4.5, width: 9, height: 9)
                    ctx.fill(
                        Path(ellipseIn: dotRect),
                        with: .color(reached ? (secondsElapsed == 5 ? MDEsqTheme.emerald : MDEsqTheme.gold) : MDEsqTheme.borderSubtle)
                    )
                }
            }
            .frame(width: 224, height: 224)

            Circle()
                .stroke(MDEsqTheme.navyElevated, lineWidth: 13)
                .frame(width: 176, height: 176)

            Circle()
                .trim(from: 0, to: CGFloat(secondsElapsed) / 5.0)
                .stroke(
                    secondsElapsed == 5 ? MDEsqTheme.emerald : MDEsqTheme.gold,
                    style: StrokeStyle(lineWidth: 13, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 0.35), value: secondsElapsed)
                .frame(width: 176, height: 176)

            VStack(spacing: 4) {
                Text("\(secondsElapsed).0s")
                    .font(.system(size: 40, weight: .black, design: .monospaced))
                    .foregroundStyle(secondsElapsed == 5 ? MDEsqTheme.emerald : MDEsqTheme.ivory)
                    .contentTransition(.numericText())
                Text(secondsElapsed == 5 ? "SPEAK NOW" : (isRunning ? "HOLD SILENCE" : "READY"))
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundStyle(secondsElapsed == 5 ? MDEsqTheme.emerald : MDEsqTheme.gold)
            }
        }
    }
}

struct DepositionMasteryRingView: View {
    let mastered: Int
    let total: Int

    var body: some View {
        let progress = total > 0 ? CGFloat(mastered) / CGFloat(total) : 0
        ZStack {
            Circle()
                .stroke(MDEsqTheme.navyElevated, lineWidth: 5)
                .frame(width: 38, height: 38)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(mastered == total ? MDEsqTheme.emerald : MDEsqTheme.gold, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.easeOut(duration: 0.3), value: mastered)
                .frame(width: 38, height: 38)
            Text("\(mastered)/\(total)")
                .font(.system(size: 10, weight: .black, design: .monospaced))
                .foregroundStyle(MDEsqTheme.ivory)
        }
    }
}

// MARK: - 9. Precedents Tab: Miniature Judicial Court Seal & Match Strength Bar

struct JurisdictionCourtSealView: View {
    let jurisdiction: String
    let isSCOTUS: Bool

    private var sealColor: Color {
        if isSCOTUS { return MDEsqTheme.purpleJudicial }
        switch jurisdiction {
        case "WA": return MDEsqTheme.gold
        case "OR": return MDEsqTheme.emerald
        case "CA": return MDEsqTheme.amber
        case "NY": return MDEsqTheme.slateInk
        default: return MDEsqTheme.gold
        }
    }

    var body: some View {
        ZStack {
            Circle()
                .fill(sealColor.opacity(0.11))
                .frame(width: 42, height: 42)
            Circle()
                .stroke(sealColor.opacity(0.45), lineWidth: 1.5)
                .frame(width: 42, height: 42)
            Circle()
                .stroke(sealColor.opacity(0.22), style: StrokeStyle(lineWidth: 1, dash: [2, 2]))
                .frame(width: 34, height: 34)
            VStack(spacing: 1) {
                Image(systemName: "building.columns.fill")
                    .font(.system(size: 9))
                    .foregroundStyle(sealColor)
                Text(isSCOTUS ? "US" : jurisdiction)
                    .font(.system(size: 10, weight: .black, design: .monospaced))
                    .foregroundStyle(sealColor)
            }
        }
    }
}

// MARK: - 10. Regulatory Tab: No Surprises Act (NSA) 30-Bus-Day + 4-Day IDR Runway

struct NSAIDRTimelineRunwayView: View {
    let businessDaysRemainingOpenNeg: Int
    let isExpired: Bool

    private var elapsedBusinessDays: Int {
        max(0, min(34, 30 - businessDaysRemainingOpenNeg))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("FEDERAL NSA BUSINESS-DAY CLOCK (45 C.F.R. § 149.510)")
                    .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                    .foregroundStyle(MDEsqTheme.gold)
                Spacer()
                Text(isExpired ? "WINDOW CLOSED" : "BUS. DAY \(min(30, elapsedBusinessDays)) OF 30")
                    .font(.system(size: 9.5, weight: .black, design: .monospaced))
                    .foregroundStyle(isExpired ? MDEsqTheme.crimson : (businessDaysRemainingOpenNeg <= 7 ? MDEsqTheme.amber : MDEsqTheme.emerald))
            }

            GeometryReader { geo in
                let w = geo.size.width
                let openNegWidth = w * (30.0 / 34.0)
                let idrWidth = max(14, w - openNegWidth)
                let pinRatio = CGFloat(min(34, max(0, elapsedBusinessDays))) / 34.0
                let pinX = max(8, min(w - 8, w * pinRatio))

                ZStack(alignment: .leading) {
                    // 30-business-day Open Negotiation zone
                    RoundedRectangle(cornerRadius: 6)
                        .fill(MDEsqTheme.emerald.opacity(0.20))
                        .frame(width: openNegWidth, height: 14)

                    // Final 4-business-day Federal IDR Filing Cliff
                    RoundedRectangle(cornerRadius: 6)
                        .fill(MDEsqTheme.crimson.opacity(0.26))
                        .frame(width: idrWidth, height: 14)
                        .offset(x: openNegWidth)

                    // Day 30 divider tick
                    Rectangle()
                        .fill(MDEsqTheme.crimson)
                        .frame(width: 2, height: 22)
                        .offset(x: openNegWidth - 1)

                    // Live TODAY marker pin
                    VStack(spacing: 1) {
                        Circle()
                            .fill(isExpired ? MDEsqTheme.crimson : MDEsqTheme.gold)
                            .frame(width: 12, height: 12)
                            .overlay(Circle().stroke(Color.white, lineWidth: 2))
                    }
                    .offset(x: pinX - 6)
                }
            }
            .frame(height: 24)

            HStack {
                Text("Day 0 (EOB)")
                    .font(.system(size: 9, weight: .semibold, design: .monospaced))
                    .foregroundStyle(MDEsqTheme.slateMuted)
                Spacer()
                Text("Day 30 Open Neg Cutoff")
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .foregroundStyle(MDEsqTheme.amber)
                Spacer()
                Text("+4d IDR")
                    .font(.system(size: 9, weight: .black, design: .monospaced))
                    .foregroundStyle(MDEsqTheme.crimson)
            }
        }
        .padding(12)
        .background(MDEsqTheme.navyElevated)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - 11. Regulatory Vault: Circular Expiration Countdown Ring

struct CredentialCountdownRingView: View {
    let daysRemaining: Int
    let urgency: CredentialUrgency

    private var ringColor: Color {
        switch urgency {
        case .expired, .critical: return MDEsqTheme.crimson
        case .upcoming: return MDEsqTheme.amber
        case .current: return MDEsqTheme.emerald
        }
    }

    private var progress: CGFloat {
        if daysRemaining <= 0 { return 1.0 }
        let clamped = min(365.0, Double(daysRemaining))
        return CGFloat(clamped / 365.0)
    }

    var body: some View {
        ZStack {
            Circle()
                .stroke(MDEsqTheme.navyElevated, lineWidth: 5)
                .frame(width: 48, height: 48)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(ringColor, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .frame(width: 48, height: 48)
            VStack(spacing: 0) {
                Text(daysRemaining < 0 ? "EXP" : "\(daysRemaining)")
                    .font(.system(size: daysRemaining >= 100 ? 11 : 12, weight: .black, design: .monospaced))
                    .foregroundStyle(ringColor)
                if daysRemaining >= 0 {
                    Text("DAYS")
                        .font(.system(size: 7, weight: .bold, design: .monospaced))
                        .foregroundStyle(MDEsqTheme.slateMuted)
                }
            }
        }
    }
}

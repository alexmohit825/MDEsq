import Foundation
import SwiftUI
import PDFKit
import Vision
import UIKit
import UniformTypeIdentifiers

@MainActor
final class ContractAnalyzerViewModel: ObservableObject {
    private static let savedTextKey = "mdesq_saved_contract_text"
    private static let savedTitleKey = "mdesq_saved_contract_title"

    @Published var contractText: String = ""
    @Published var documentTitle: String = "Manual Contract Entry"
    @Published var flaggedClauses: [FlaggedClause] = []
    @Published var overallRiskScore: Int = 0
    @Published var overallGrade: String = "A"
    @Published var hasAnalyzed: Bool = false
    @Published var isImportingDocument: Bool = false
    @Published var isProcessingOCR: Bool = false
    @Published var ocrProgressText: String? = nil
    @Published var importErrorMessage: String? = nil
    @Published var aiRewriteByClauseID: [String: String] = [:]
    @Published var isGeneratingAIForClauseID: String? = nil
    @Published var copiedToastMessage: String? = nil

    init() {
        let defaults = UserDefaults.standard
        if let savedText = defaults.string(forKey: Self.savedTextKey), !savedText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            self.contractText = savedText
            self.documentTitle = defaults.string(forKey: Self.savedTitleKey) ?? "Saved Contract Folio"
            analyzeContract(persist: false)
        }
    }

    private func persistState() {
        let defaults = UserDefaults.standard
        defaults.set(contractText, forKey: Self.savedTextKey)
        defaults.set(documentTitle, forKey: Self.savedTitleKey)
    }

    func loadSampleContract() {
        MDEsqHaptics.impactLight()
        documentTitle = "Pacific Northwest Medical System — Physician Agreement.pdf (Sample)"
        contractText = ContractDatabase.sampleHospitalContract
        importErrorMessage = nil
        analyzeContract()
    }

    func clearContract() {
        MDEsqHaptics.selection()
        contractText = ""
        documentTitle = "Manual Contract Entry"
        flaggedClauses = []
        overallRiskScore = 0
        overallGrade = "A"
        hasAnalyzed = false
        aiRewriteByClauseID = [:]
        importErrorMessage = nil
        UserDefaults.standard.removeObject(forKey: Self.savedTextKey)
        UserDefaults.standard.removeObject(forKey: Self.savedTitleKey)
    }

    // MARK: - Native PDF, Text & Vision OCR Import (Tier 2)
    func importDocument(from url: URL) {
        importErrorMessage = nil
        let didAccess = url.startAccessingSecurityScopedResource()
        defer {
            if didAccess {
                url.stopAccessingSecurityScopedResource()
            }
        }

        let ext = url.pathExtension.lowercased()
        documentTitle = url.lastPathComponent

        if ext == "pdf" {
            guard let pdf = PDFDocument(url: url), pdf.pageCount > 0 else {
                importErrorMessage = "Unable to read PDF document. Verify the file is not password-encrypted."
                return
            }
            var extractedPages: [String] = []
            for pageIndex in 0..<pdf.pageCount {
                if let page = pdf.page(at: pageIndex),
                   let pageText = page.string?.trimmingCharacters(in: .whitespacesAndNewlines),
                   !pageText.isEmpty {
                    extractedPages.append("[Page \(pageIndex + 1)]\n\(pageText)")
                }
            }
            if !extractedPages.isEmpty {
                contractText = extractedPages.joined(separator: "\n\n")
                MDEsqHaptics.success()
                analyzeContract()
                return
            }

            // Scanned PDF detected — automatically run on-device Vision OCR across pages
            let pageImages: [UIImage] = (0..<min(pdf.pageCount, 25)).compactMap { idx in
                guard let page = pdf.page(at: idx) else { return nil }
                let bounds = page.bounds(for: .mediaBox)
                let scale: CGFloat = 2.0
                let size = CGSize(width: bounds.width * scale, height: bounds.height * scale)
                let renderer = UIGraphicsImageRenderer(size: size)
                return renderer.image { ctx in
                    UIColor.white.setFill()
                    ctx.fill(CGRect(origin: .zero, size: size))
                    ctx.cgContext.translateBy(x: 0, y: size.height)
                    ctx.cgContext.scaleBy(x: scale, y: -scale)
                    page.draw(with: .mediaBox, to: ctx.cgContext)
                }
            }

            if pageImages.isEmpty {
                importErrorMessage = "Unable to render scanned PDF pages for on-device OCR."
                return
            }

            Task {
                await processScannedImages(pageImages, title: url.lastPathComponent)
            }
        } else {
            do {
                let data = try Data(contentsOf: url)
                // Guard against ZIP-compressed binary Office documents (.docx/.xlsx)
                if data.count >= 4 && data[0] == 0x50 && data[1] == 0x4B && data[2] == 0x03 && data[3] == 0x04 {
                    importErrorMessage = "Word .docx files are compressed archives. Export your contract as PDF (File → Save as PDF) or copy-paste its text below for exact clause extraction."
                    return
                }
                if let utf8Text = String(data: data, encoding: .utf8), !utf8Text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    contractText = utf8Text
                    MDEsqHaptics.success()
                    analyzeContract()
                } else {
                    importErrorMessage = "Unsupported file format. Please import a PDF, plain text (.txt), or use Scan Paper Contract."
                }
            } catch {
                importErrorMessage = "Failed to load file: \(error.localizedDescription)"
            }
        }
    }

    // MARK: - On-Device Vision OCR (Camera Scanner & Scanned PDFs)
    func processScannedImages(_ images: [UIImage], title: String = "Scanned Paper Contract (OCR)") async {
        guard !images.isEmpty else { return }
        importErrorMessage = nil
        isProcessingOCR = true
        ocrProgressText = "Running on-device Vision OCR across \(images.count) page(s)…"
        defer {
            isProcessingOCR = false
            ocrProgressText = nil
        }

        let extracted = await Task.detached(priority: .userInitiated) { () -> String in
            var pages: [String] = []
            for (index, img) in images.enumerated() {
                guard let cgImage = img.cgImage else { continue }
                let request = VNRecognizeTextRequest()
                request.recognitionLevel = .accurate
                request.usesLanguageCorrection = true
                let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
                do {
                    try handler.perform([request])
                    let lines = (request.results ?? []).compactMap { $0.topCandidates(1).first?.string }
                    let body = lines.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
                    if !body.isEmpty {
                        pages.append("[Page \(index + 1)]\n\(body)")
                    }
                } catch {
                    continue
                }
            }
            return pages.joined(separator: "\n\n")
        }.value

        if extracted.isEmpty {
            importErrorMessage = "On-device OCR could not detect readable text. Ensure crisp lighting and flat page alignment."
            MDEsqHaptics.warning()
            return
        }

        documentTitle = title
        contractText = extracted
        MDEsqHaptics.success()
        analyzeContract()
        showToast("OCR extracted \(extracted.count) characters across \(images.count) page(s)")
    }

    // MARK: - Real Paragraph & Section Extraction Engine (Delegates to Single Source of Truth in ContractDatabase)
    func analyzeContract(persist: Bool = true) {
        let result = ContractDatabase.evaluateContract(text: contractText)
        self.flaggedClauses = result.clauses
        self.overallRiskScore = result.riskScore
        self.overallGrade = result.letterGrade
        self.hasAnalyzed = result.hasAnalyzed
        if persist {
            persistState()
        }
    }

    static func evaluateContract(text: String) -> (clauses: [FlaggedClause], riskScore: Int, letterGrade: String, hasAnalyzed: Bool) {
        ContractDatabase.evaluateContract(text: text)
    }

    static func computeLetterGrade(for score: Int) -> String {
        ContractDatabase.computeLetterGrade(for: score)
    }

    // MARK: - Live AI Custom Clause Rewrite (Cloudflare Worker Gemini 3.8 Flash)
    func requestAICustomRedline(for clause: FlaggedClause) async {
        MDEsqHaptics.impactLight()
        isGeneratingAIForClauseID = clause.id
        defer { isGeneratingAIForClauseID = nil }

        let prompt = """
        Draft a surgical, legally enforceable physician defense replacement clause and a 2-sentence verbal CMO negotiation script for the following hospital employment agreement provision:

        Clause Category: \(clause.title) (\(clause.statutoryCitation))
        Section: \(clause.sectionOrPageLabel)
        Actual Contract Language Extracted: "\(clause.actualMatchedExcerpt)"

        Provide:
        1. CUSTOM REPLACEMENT REDLINE CLAUSE (ready to paste into Word Track Changes)
        2. EXECUTIVE NEGOTIATION LEVERAGE POINT (citing \(clause.statutoryCitation))
        """

        let response = await MDEsqEdgeAIClient.shared.askCopilot(
            prompt: prompt,
            systemContext: "Module: Employment Contract Redline Auditor. Focus on Washington State (RCW 49.62, ESHB 1155, RCW 49.44.140, RCW 7.70) & Federal Stark/AKS."
        )
        aiRewriteByClauseID[clause.id] = response
        MDEsqHaptics.success()
    }

    // MARK: - Formatted Multi-Page PDF Executive Redline Dossier (Tier 2 — UIGraphicsPDFRenderer)
    func generateRedlinePDFURL() -> URL? {
        let pageBounds = CGRect(x: 0, y: 0, width: 612, height: 792) // US Letter
        let margin: CGFloat = 44
        let contentWidth = pageBounds.width - (margin * 2)
        let renderer = UIGraphicsPDFRenderer(bounds: pageBounds)

        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .long
        let dateStr = dateFormatter.string(from: Date())

        let data = renderer.pdfData { ctx in
            var cursorY: CGFloat = margin

            func beginNewPage() {
                ctx.beginPage()
                cursorY = margin
                // Top thin cobalt header rule
                UIColor(red: 0.114, green: 0.306, blue: 0.847, alpha: 1.0).setFill()
                ctx.fill(CGRect(x: margin, y: 26, width: contentWidth, height: 2))
            }

            func drawSalishArkPDFSeal(at origin: CGPoint, size s: CGFloat) {
                let cg = ctx.cgContext
                cg.saveGState()
                let cobalt = UIColor(red: 0.114, green: 0.306, blue: 0.847, alpha: 1.0).cgColor
                let emerald = UIColor(red: 0.020, green: 0.588, blue: 0.412, alpha: 1.0).cgColor
                let cx = origin.x + s * 0.5

                cg.setStrokeColor(cobalt)
                cg.setLineWidth(1.2)
                cg.strokeEllipse(in: CGRect(x: origin.x, y: origin.y, width: s, height: s))

                // Central surgical pillar
                cg.setLineWidth(1.6)
                cg.move(to: CGPoint(x: cx, y: origin.y + s * 0.22))
                cg.addLine(to: CGPoint(x: cx, y: origin.y + s * 0.66))
                cg.strokePath()

                // Judicial beam
                cg.setLineWidth(1.2)
                cg.move(to: CGPoint(x: origin.x + s * 0.25, y: origin.y + s * 0.37))
                cg.addLine(to: CGPoint(x: origin.x + s * 0.75, y: origin.y + s * 0.37))
                cg.strokePath()

                // Salish Sea coastal arc
                cg.setStrokeColor(emerald)
                cg.setLineWidth(1.4)
                cg.move(to: CGPoint(x: origin.x + s * 0.24, y: origin.y + s * 0.74))
                cg.addQuadCurve(to: CGPoint(x: origin.x + s * 0.76, y: origin.y + s * 0.74), control: CGPoint(x: cx, y: origin.y + s * 0.64))
                cg.strokePath()
                cg.restoreGState()
            }

            func ensureSpace(_ needed: CGFloat) {
                if cursorY + needed > pageBounds.height - 54 {
                    beginNewPage()
                }
            }

            func drawText(_ text: String, font: UIFont, color: UIColor, spacingAfter: CGFloat = 6, indent: CGFloat = 0) {
                let attrs: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: color]
                let attrStr = NSAttributedString(string: text, attributes: attrs)
                let rect = attrStr.boundingRect(
                    with: CGSize(width: contentWidth - indent, height: .greatestFiniteMagnitude),
                    options: [.usesLineFragmentOrigin, .usesFontLeading],
                    context: nil
                )
                ensureSpace(rect.height + spacingAfter)
                attrStr.draw(in: CGRect(x: margin + indent, y: cursorY, width: contentWidth - indent, height: ceil(rect.height)))
                cursorY += ceil(rect.height) + spacingAfter
            }

            beginNewPage()

            // SalishArk Legal Folio Masthead + Vector Seal
            drawSalishArkPDFSeal(at: CGPoint(x: pageBounds.width - margin - 38, y: 36), size: 36)
            drawText("SALISHARK LEGAL FOLIO  •  MD ESQ.", font: .monospacedSystemFont(ofSize: 8.5, weight: .bold), color: UIColor(red: 0.114, green: 0.306, blue: 0.847, alpha: 1.0), spacingAfter: 2)
            drawText("EXECUTIVE PHYSICIAN CONTRACT REDLINE DOSSIER", font: .boldSystemFont(ofSize: 15), color: UIColor(red: 0.06, green: 0.09, blue: 0.16, alpha: 1.0), spacingAfter: 4)
            drawText("Document Audited: \(documentTitle)   |   Date: \(dateStr)", font: .systemFont(ofSize: 10), color: .darkGray, spacingAfter: 4)
            drawText("Executive Risk Score: \(overallRiskScore)/100 (Grade \(overallGrade))   |   Flagged Clauses: \(flaggedClauses.count)", font: .boldSystemFont(ofSize: 11), color: overallGrade == "A" || overallGrade == "B" ? UIColor(red: 0.02, green: 0.52, blue: 0.36, alpha: 1.0) : UIColor(red: 0.78, green: 0.11, blue: 0.18, alpha: 1.0), spacingAfter: 14)

            if flaggedClauses.isEmpty {
                drawText("No high-risk predatory clauses detected across the 9-point statutory physician audit.", font: .systemFont(ofSize: 11), color: UIColor(red: 0.02, green: 0.52, blue: 0.36, alpha: 1.0), spacingAfter: 12)
            } else {
                for (idx, clause) in flaggedClauses.enumerated() {
                    ensureSpace(130)
                    drawText("[\(idx + 1)] \(clause.title)  —  \(clause.severity.rawValue.uppercased()) (+\(clause.riskPoints) PTS)", font: .boldSystemFont(ofSize: 12.5), color: UIColor(red: 0.06, green: 0.09, blue: 0.16, alpha: 1.0), spacingAfter: 2)
                    drawText("Section: \(clause.sectionOrPageLabel)   •   Authority: \(clause.statutoryCitation)", font: .monospacedSystemFont(ofSize: 9, weight: .semibold), color: UIColor(red: 0.64, green: 0.44, blue: 0.05, alpha: 1.0), spacingAfter: 6)

                    drawText("STRIKE (Extracted Language):", font: .boldSystemFont(ofSize: 9.5), color: UIColor(red: 0.78, green: 0.11, blue: 0.18, alpha: 1.0), spacingAfter: 2, indent: 8)
                    drawText("“\(clause.actualMatchedExcerpt)”", font: .italicSystemFont(ofSize: 10), color: .darkGray, spacingAfter: 6, indent: 8)

                    drawText("LEGAL EXPOSURE:", font: .boldSystemFont(ofSize: 9.5), color: .black, spacingAfter: 2, indent: 8)
                    drawText(clause.legalAnalysis, font: .systemFont(ofSize: 10), color: .black, spacingAfter: 6, indent: 8)

                    drawText("INSERT (Protective Redline Replacement):", font: .boldSystemFont(ofSize: 9.5), color: UIColor(red: 0.02, green: 0.52, blue: 0.36, alpha: 1.0), spacingAfter: 2, indent: 8)
                    let replacement = aiRewriteByClauseID[clause.id] ?? clause.recommendedRedline
                    drawText(replacement, font: .systemFont(ofSize: 10), color: UIColor(red: 0.06, green: 0.09, blue: 0.16, alpha: 1.0), spacingAfter: 6, indent: 8)

                    drawText("CMO NEGOTIATION SCRIPT:", font: .boldSystemFont(ofSize: 9.5), color: UIColor(red: 0.52, green: 0.35, blue: 0.04, alpha: 1.0), spacingAfter: 2, indent: 8)
                    drawText(clause.negotiationScript, font: .italicSystemFont(ofSize: 10), color: .darkGray, spacingAfter: 14, indent: 8)
                }
            }

            ensureSpace(32)
            drawText("Prepared via MD Esq. — Physician Medicolegal & Contract Defense Suite  |  © 2026 A. Alex Mohit. Informational statutory intelligence; confirm final execution with retained counsel.", font: .systemFont(ofSize: 8.5), color: .gray, spacingAfter: 4)
        }

        let safeName = documentTitle
            .replacingOccurrences(of: "[^A-Za-z0-9_-]", with: "_", options: .regularExpression)
            .prefix(32)
        let fileURL = FileManager.default.temporaryDirectory.appendingPathComponent("MDEsq_Redline_\(safeName).pdf")
        do {
            try data.write(to: fileURL, options: .atomic)
            return fileURL
        } catch {
            return nil
        }
    }

    // MARK: - Exportable Attorney-Ready Redline Memorandum (Plain Text)
    func generateRedlineMemorandum() -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .long
        let dateStr = dateFormatter.string(from: Date())

        var lines: [String] = []
        lines.append("====================================================================")
        lines.append("MD ESQ. — EXECUTIVE PHYSICIAN CONTRACT REDLINE MEMORANDUM")
        lines.append("====================================================================")
        lines.append("Document Audited: \(documentTitle)")
        lines.append("Audit Date: \(dateStr)")
        lines.append("Contract Risk Score: \(overallRiskScore)/100 (Executive Grade: \(overallGrade))")
        lines.append("Flagged Predatory / High-Risk Provisions: \(flaggedClauses.count)")
        lines.append("====================================================================\n")

        if flaggedClauses.isEmpty {
            lines.append("No high-risk predatory triggers detected across standard 9-point statutory audit.")
        } else {
            for (idx, clause) in flaggedClauses.enumerated() {
                lines.append("[\(idx + 1)] \(clause.title.uppercased()) — [\(clause.severity.rawValue.uppercased())]")
                lines.append("Location: \(clause.sectionOrPageLabel)")
                lines.append("Statutory Authority: \(clause.statutoryCitation)")
                lines.append("")
                lines.append("CURRENT CONTRACT LANGUAGE (STRIKE):")
                lines.append("\"\(clause.actualMatchedExcerpt)\"")
                lines.append("")
                lines.append("LEGAL & FINANCIAL EXPOSURE:")
                lines.append(clause.legalAnalysis)
                lines.append("")
                lines.append("PROPOSED PHYSICIAN-PROTECTIVE REDLINE (INSERT):")
                if let customAI = aiRewriteByClauseID[clause.id] {
                    lines.append(customAI)
                } else {
                    lines.append("\"\(clause.recommendedRedline)\"")
                }
                lines.append("")
                lines.append("VERBAL NEGOTIATION SCRIPT:")
                lines.append(clause.negotiationScript)
                lines.append("--------------------------------------------------------------------\n")
            }
        }

        lines.append("Prepared via MD Esq. — Physician Medicolegal & Contract Defense Suite")
        lines.append("© 2026 A. Alex Mohit. Informational legal intelligence; confirm final execution with retained counsel.")
        return lines.joined(separator: "\n")
    }

    func showToast(_ text: String) {
        copiedToastMessage = text
        Task {
            try? await Task.sleep(nanoseconds: 2_200_000_000)
            if copiedToastMessage == text {
                copiedToastMessage = nil
            }
        }
    }
}

//
//  PDFExportService.swift
//  SLPNoteApp
//
//  Handles PDF export of clinical notes using PDFKit
//

import Foundation
import PDFKit
import UIKit

class PDFExportService {
    static let shared = PDFExportService()

    // MARK: - PDF Generation
    func generatePDF(
        noteText: String,
        patientName: String,
        sessionDate: Date,
        noteFormat: NoteFormat,
        slpName: String = "",
        slpCredentials: String = ""
    ) -> Data? {
        let pageSize = CGSize(width: 612, height: 792) // US Letter size
        let margin: CGFloat = 50

        let renderer = UIGraphicsPDFRenderer(bounds: CGRect(origin: .zero, size: pageSize))

        let data = renderer.pdfData { context in
            var yPosition: CGFloat = margin

            // Start page
            context.beginPage()

            // Draw header
            yPosition = drawHeader(
                context: context,
                pageSize: pageSize,
                margin: margin,
                patientName: patientName,
                sessionDate: sessionDate,
                noteFormat: noteFormat,
                startY: yPosition
            )

            yPosition += 20

            // Draw note content
            yPosition = drawNoteContent(
                context: context,
                pageSize: pageSize,
                margin: margin,
                noteText: noteText,
                startY: yPosition
            )

            // Draw footer
            drawFooter(
                context: context,
                pageSize: pageSize,
                margin: margin,
                slpName: slpName,
                slpCredentials: slpCredentials,
                yPosition: yPosition
            )
        }

        return data
    }

    // MARK: - Save PDF to File
    func savePDFToFile(_ pdfData: Data, fileName: String) -> URL? {
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let fileURL = documentsPath.appendingPathComponent(fileName)

        do {
            try pdfData.write(to: fileURL)
            return fileURL
        } catch {
            print("Error saving PDF: \(error)")
            return nil
        }
    }

    // MARK: - Drawing Methods
    private func drawHeader(
        context: UIGraphicsPDFRendererContext,
        pageSize: CGSize,
        margin: CGFloat,
        patientName: String,
        sessionDate: Date,
        noteFormat: NoteFormat,
        startY: CGFloat
    ) -> CGFloat {
        var yPosition = startY

        // Title
        let titleFont = UIFont.boldSystemFont(ofSize: 18)
        let title = "SPEECH-LANGUAGE PATHOLOGY SESSION NOTE"
        let titleAttributes: [NSAttributedString.Key: Any] = [
            .font: titleFont,
            .foregroundColor: UIColor.black
        ]

        let titleSize = title.size(withAttributes: titleAttributes)
        let titleX = (pageSize.width - titleSize.width) / 2
        title.draw(at: CGPoint(x: titleX, y: yPosition), withAttributes: titleAttributes)
        yPosition += titleSize.height + 10

        // Divider line
        let dividerPath = UIBezierPath()
        dividerPath.move(to: CGPoint(x: margin, y: yPosition))
        dividerPath.addLine(to: CGPoint(x: pageSize.width - margin, y: yPosition))
        UIColor.black.setStroke()
        dividerPath.lineWidth = 1
        dividerPath.stroke()
        yPosition += 20

        // Patient info
        let infoFont = UIFont.systemFont(ofSize: 12)
        let infoAttributes: [NSAttributedString.Key: Any] = [
            .font: infoFont,
            .foregroundColor: UIColor.black
        ]

        let formatter = DateFormatter()
        formatter.dateStyle = .long
        formatter.timeStyle = .short
        let dateString = formatter.string(from: sessionDate)

        let patientInfo = "Patient: \(patientName)"
        patientInfo.draw(at: CGPoint(x: margin, y: yPosition), withAttributes: infoAttributes)
        yPosition += 20

        let dateInfo = "Date: \(dateString)"
        dateInfo.draw(at: CGPoint(x: margin, y: yPosition), withAttributes: infoAttributes)
        yPosition += 20

        let formatInfo = "Note Type: \(noteFormat.rawValue)"
        formatInfo.draw(at: CGPoint(x: margin, y: yPosition), withAttributes: infoAttributes)
        yPosition += 30

        return yPosition
    }

    private func drawNoteContent(
        context: UIGraphicsPDFRendererContext,
        pageSize: CGSize,
        margin: CGFloat,
        noteText: String,
        startY: CGFloat
    ) -> CGFloat {
        let contentFont = UIFont.systemFont(ofSize: 11)
        let lineHeight: CGFloat = 16
        let maxWidth = pageSize.width - (margin * 2)

        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.lineSpacing = 4

        let contentAttributes: [NSAttributedString.Key: Any] = [
            .font: contentFont,
            .foregroundColor: UIColor.black,
            .paragraphStyle: paragraphStyle
        ]

        let sections = noteText.components(separatedBy: "\n\n")
        var yPosition = startY

        for section in sections {
            if section.isEmpty { continue }

            // Check if we need a new page
            let sectionHeight = section.boundingRect(
                with: CGSize(width: maxWidth, height: .greatestFiniteMagnitude),
                options: [.usesLineFragmentOrigin, .usesFontLeading],
                attributes: contentAttributes,
                context: nil
            ).height

            if yPosition + sectionHeight > pageSize.height - margin - 60 {
                // Start new page
                context.beginPage()
                yPosition = margin
            }

            let rect = CGRect(x: margin, y: yPosition, width: maxWidth, height: sectionHeight)
            section.draw(in: rect, withAttributes: contentAttributes)
            yPosition += sectionHeight + 10
        }

        return yPosition
    }

    private func drawFooter(
        context: UIGraphicsPDFRendererContext,
        pageSize: CGSize,
        margin: CGFloat,
        slpName: String,
        slpCredentials: String,
        yPosition: CGFloat
    ) {
        var footerY = max(yPosition + 30, pageSize.height - margin - 80)

        // Divider line
        let dividerPath = UIBezierPath()
        dividerPath.move(to: CGPoint(x: margin, y: footerY))
        dividerPath.addLine(to: CGPoint(x: pageSize.width - margin, y: footerY))
        UIColor.lightGray.setStroke()
        dividerPath.lineWidth = 0.5
        dividerPath.stroke()
        footerY += 15

        let footerFont = UIFont.systemFont(ofSize: 10)
        let footerAttributes: [NSAttributedString.Key: Any] = [
            .font: footerFont,
            .foregroundColor: UIColor.darkGray
        ]

        // Clinician signature
        if !slpName.isEmpty {
            let signature = "Clinician: \(slpName) \(slpCredentials)"
            signature.draw(at: CGPoint(x: margin, y: footerY), withAttributes: footerAttributes)
            footerY += 15
        }

        // Generation timestamp
        let timestamp = "Document generated: \(Date().formatted())"
        timestamp.draw(at: CGPoint(x: margin, y: footerY), withAttributes: footerAttributes)

        // Page number (right-aligned)
        let pageNumber = "Page 1"
        let pageSize = pageNumber.size(withAttributes: footerAttributes)
        let pageX = pageSize.width - margin - pageSize.width
        pageNumber.draw(at: CGPoint(x: pageX, y: footerY), withAttributes: footerAttributes)
    }
}

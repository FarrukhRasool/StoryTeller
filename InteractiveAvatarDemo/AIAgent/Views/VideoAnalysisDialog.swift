//
//  VideoAnalysisDialog.swift
//  TodoPharma
//
//  Created by Farrukh on 20/07/2025.
//
import SwiftUI

struct VideoAnalysisDialog: View {
    let response: ProcessVideoAPIResponse
    var onDismiss: () -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Video Analysis")
                        .font(.title2).bold()
                        .foregroundColor(.primary)
                    
                    Divider().background(Color.gray.opacity(0.4))
                    
                    Group {
                        Text("Quality Score: \(String(format: "%.2f", response.qualityScore))")
                            .font(.body)
                        
                        Divider().background(Color.gray.opacity(0.4))
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Overall Summary:")
                                .font(.headline)
                            Text(response.analysis.skinAnalysis.overallSummary)
                                .font(.subheadline)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        
                        Divider().background(Color.gray.opacity(0.4))
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Analysis Parameters:")
                                .font(.headline)
                                .foregroundColor(.black)
                            ForEach(Array(response.analysis.skinAnalysis.parameters.sorted(by: { $0.key < $1.key })), id: \.key) { key, value in
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("• Description: \(value.description)")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                    Text("  Severity: \(value.severity)")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                        
                        Divider().background(Color.gray.opacity(0.4))
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Recommendation Focus:")
                                .font(.headline)
                            Text(response.analysis.skinAnalysis.recommendationFocus)
                                .font(.subheadline)
                        }
                    }
                    .foregroundColor(.primary)
                }
                .padding()
            }
            
            Divider()
            
            Button(action: onDismiss) {
                Text("Dismiss")
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 44) // 💡 Reasonable touch target
                    .background(Color.accentColor)
                    .cornerRadius(10)
                    .padding(.horizontal)
                    .padding(.vertical, 8)
            }
        }
        .frame(maxWidth: 380, maxHeight: 500)
        .background(Color(UIColor.systemGray6))
        .cornerRadius(20)
        .shadow(radius: 10)
        .padding()
    }
    
}


//#Preview {
//    VideoAnalysisDialog(response: ProcessVideoAPIResponse(qualityScore: 5.4, analysis: Analysis(skinAnalysis: SkinAnalysis(overallSummary: "", priorityConcerns: [], recommendationFocus: ""), ragQuery: "")), onDismiss: {
//
//    })
//}


//                    Divider().background(Color.gray.opacity(0.4))
//
//                    VStack(alignment: .leading, spacing: 4) {
//                        Text("Analysis Parameters:")
//                            .font(.headline)
//                            .foregroundColor(.black)
//                        ForEach(Array(response.analysis.skinAnalysis.parameters.sorted(by: { $0.key < $1.key })), id: \.key) { key, value in
//                                VStack(alignment: .leading, spacing: 2) {
//                                    Text("• \(key)")
//                                        .font(.subheadline)
//                                        .bold()
//                                        .foregroundColor(.primary)
//                                    Text("  Description: \(value.description)")
//                                        .font(.caption)
//                                        .foregroundColor(.secondary)
//                                    Text("  Severity: \(value.severity)")
//                                        .font(.caption)
//                                        .foregroundColor(.secondary)
//                                }
//                            }
//                    }

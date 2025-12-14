//
//  ProcessVideoAPIResponse.swift
//  TodoPharma
//
//  Created by Farrukh on 20/07/2025.
//

import Foundation

// MARK: - Welcome
struct ProcessVideoAPIResponse: Codable {
    let qualityScore: Double
    let analysis: Analysis
  
    enum CodingKeys: String, CodingKey {
        case qualityScore = "quality_score"
        case analysis
    
    }
}

// MARK: - Analysis
struct Analysis: Codable {
    let skinAnalysis: SkinAnalysis
    let ragQuery: String

    enum CodingKeys: String, CodingKey {
        case skinAnalysis = "skin_analysis"
        case ragQuery = "rag_query"
      
    }
}

// MARK: - SkinAnalysis
struct SkinAnalysis: Codable {
    let overallSummary: String
    let recommendationFocus: String
    let parameters: [String: Parameter]

    enum CodingKeys: String, CodingKey {
        case overallSummary = "overall_summary"
        case recommendationFocus = "recommendation_focus"
        case parameters
    }
    
    struct Parameter: Codable {
        let description: String
        let severity: Int
    }
}




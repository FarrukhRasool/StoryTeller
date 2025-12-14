//
//  AIAgentSelectionViewModel.swift
//  TodoPharma
//
//  Created by Farrukh on 05/07/2025.
// "Consulenza di coaching/terapia per la salute mentale"

import Foundation
import SwiftUI

struct Option: Hashable, Identifiable {
    let id = UUID()
    let key: String
    let value: String
}

struct DropdownData {
    
    static let categories = [
        Option(key: "therapy", value: "Consulenza di coaching"),
        Option(key: "beauty", value: "Consulenza di bellezza"),
        Option(key: "consultation", value: "Consulenza farmaceutica"),
        Option(key: "medical", value: "Medico")
    ]
    
    static func options(for planName: String) -> [Option] {
        let cleanName = planName.trimmingCharacters(in: .whitespacesAndNewlines)
            
            switch cleanName {
            case "Free Plan":
                return categories.filter { $0.key == "beauty" }
            case "Starter Plan":
                return categories.filter { ["beauty", "therapy"].contains($0.key) }
            case "Pro Plan":
                return categories.filter { ["beauty", "therapy", "consultation"].contains($0.key) }
            case "Epic Plan":
                return categories
            default:
                return []
            }
        }
    
    static let ethnicities = [
        Option(key: "hispanic", value: "Ispanico"),
        Option(key: "afroamerican", value: "Afroamericano"),
        Option(key: "asian", value: "Asiatico")
       
    ]
    
    static let genders = [
        Option(key: "male", value: "Maschio"),
        Option(key: "female", value: "Femmina"),
        Option(key: "non_binary", value: "Non binario")
    ]
    
    static let ages = [
        Option(key: "young", value: "Giovane"),
        Option(key: "intermediate", value: "Intermedio"),
        Option(key: "old", value: "Vecchio")
    ]
    
    static let language = [
        Option(key: "eng", value: "Inglese"),
        Option(key: "it", value: "Italiano"),
        Option(key: "fr", value: "Francese")
    ]
}


class AIAgentSelectionViewModel: ObservableObject {
    @Published var selectedEthnicity: Option = DropdownData.ethnicities.first!
    @Published var selectedGender: Option = DropdownData.genders.first!
    @Published var selectedAge: Option = DropdownData.ages.first!
    @Published var selectedLanguage: Option = DropdownData.language.first!
    @Published var selectedCategory: Option
    @Published var showAvatarScreen = false
    
    @Published var avatarId: String?
    var planName: String
    
    init(planName: String) {
        self.planName = planName
        self.selectedCategory = DropdownData.options(for: planName).first!
    }
    
//    Anthony_Chair_Sitting_public : cc2984a6003a4d5194eb58a4ad570337
//    Amina_Chair_Sitting_public : 73c84e2b886940099c5793b085150f2f
//    Alessandra_Chair_Sitting_public : 336b72634e644335ad40bd56462fc780
//    Pedro_ProfessionalLook2_public : Wayne_20240711
    
    func startConversation() {
        if selectedEthnicity.key == "afroamerican" && selectedGender.key == "male" {
            avatarId = "Anthony_Chair_Sitting_public"
        } else if selectedEthnicity.key == "afroamerican" && selectedGender.key == "female" {
            avatarId = "Amina_Chair_Sitting_public"
        } else if selectedEthnicity.key == "asian" && selectedGender.key == "male" {
            avatarId = "eb0a8cc8046f476da551a5559fbb5c82"
        } else if selectedEthnicity.key == "asian" && selectedGender.key == "female" {
            avatarId = "Alessandra_Chair_Sitting_public"
        } else if selectedEthnicity.key == "hispanic" && selectedGender.key == "male" {
            avatarId = "eb0a8cc8046f476da551a5559fbb5c82"
        } else if selectedEthnicity.key == "hispanic" && selectedGender.key == "female" {
            avatarId = "37f4d912aa564663a1cf8d63acd0e1ab"
        } else {
            avatarId = "cc2984a6003a4d5194eb58a4ad570337"
        }
        showAvatarScreen = true
    }
    
    func avatarModel() -> InteractiveAvatarPreview? {
        guard let avatarId = self.avatarId  else {
            return nil
        }
        return InteractiveAvatarPreview(quality: "high", avatarId: "Santa_Fireplace_Front_public",
                                               previewImg: "https://files2.heygen.ai/avatar/v3/3b4e464bf15f4194b082be0e631354c6_46860/preview_target.webp",
                                               needRemoveBackground: false,
                                               knowledgeBaseId: "",
                                               shareCode: "",
                                               username: "",
                                               voiceId: "83f8d11946b24588857a491e1841c667",
                                               source: "app",
                                               avatarName: "Santa")
    }
}

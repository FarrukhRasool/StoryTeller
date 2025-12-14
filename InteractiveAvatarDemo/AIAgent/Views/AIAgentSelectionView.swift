//
//  AIAgentSelectionView.swift
//  TodoPharma
//
//  Created by Farrukh on 21/06/2025.
//

import SwiftUI


struct AIAgentSelectionView: View {
    @ObservedObject var viewModel: AIAgentSelectionViewModel
    
    var body: some View {
        VStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    Text("Seleziona le tue opzioni preferite qui sotto e inizia a conversare con l'assistente AI. La nostra missione è semplificare l'accesso ai migliori prodotti e servizi di bellezza. Fin dalla nostra fondazione, ci siamo dedicati con passione a fornire una piattaforma di riferimento per gli amanti del benessere.")
                        .font(.body)
                        .foregroundColor(.secondary)
                    
                    CustomDropdown(title: "Scegli Categoria", options: DropdownData.options(for: self.viewModel.planName), selection: $viewModel.selectedCategory)
                    CustomDropdown(title: "Etnia", options: DropdownData.ethnicities, selection: $viewModel.selectedEthnicity)
                    CustomDropdown(title: "Seleziona genere", options: DropdownData.genders, selection: $viewModel.selectedGender)
                    CustomDropdown(title: "Seleziona età", options: DropdownData.ages, selection: $viewModel.selectedAge)
                    CustomDropdown(title: "Seleziona lingua", options: DropdownData.language, selection: $viewModel.selectedLanguage)
                    Spacer()
                }
                .padding()
            }
            
            VStack(spacing: 8) {
                Button(action: viewModel.startConversation) {
                    Text("Inizia la conversazione")
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.accentColor)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
                
            }.padding()
        }
        .sheet(isPresented: $viewModel.showAvatarScreen) {
            if let avatar = self.viewModel.avatarModel() {
                InteractiveAvatarView(preview: avatar,category: self.viewModel.selectedCategory.key, language: self.viewModel.selectedLanguage.key ,onCloseTap: {
                  viewModel.showAvatarScreen = false
              })
            }
        }
    }
}


// MARK: - Reusable Dropdown View
struct CustomDropdown: View {
    let title: String
    let options: [Option]
    @Binding var selection: Option

    var body: some View {
        VStack(alignment: .leading) {
            Text(title)
                .font(.headline)
            Menu {
                ForEach(options) { option in
                    Button(action: {
                        handleOptionSelection(option)
                    }) {
                        HStack {
                            if selection == option {
                                Image(systemName: "checkmark")
                            }
                            Text(option.value)
                        }
                    }
                }
            } label: {
                HStack {
                    Text(selection.value)
                        .foregroundColor(selection != nil ? .primary : .gray)
                    Spacer()
                    Image(systemName: "chevron.down")
                        .foregroundColor(.gray)
                }
                .padding()
                .background(RoundedRectangle(cornerRadius: 8).stroke(Color.blue, lineWidth: 1))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.accentColor, lineWidth: 1)
                )
            }
        }
    }
    
    func handleOptionSelection(_ option: Option) {
            self.selection = option
    }
}

#Preview {
    AIAgentSelectionView(viewModel: AIAgentSelectionViewModel(planName: "Free plan"))
}


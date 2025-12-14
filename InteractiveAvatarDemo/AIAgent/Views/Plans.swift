//
//  Plans.swift
//  TodoPharma
//
//  Created by Farrukh on 11/10/2025.
//

enum Plan: CaseIterable {
    case intail, pro, epic

    var title: String {
        switch self {
        case .intail: return "INIZIALE"
        case .pro: return "PRO"
        case .epic: return "EPIC"
        }
    }

    var price: String {
        switch self {
        case .intail: return "9"
        case .pro: return "29"
        case .epic: return "49"
        }
    }

    var idealFor: String {
        switch self {
        case .intail: return "Ideale per chi inizia ad esplorare le funzionalità di base"
        case .pro: return "Ideale per chi desidera approfondire e ottenere più personalizzazione"
        case .epic: return "Ideale per professionisti che necessitano di pieno accesso e supporto prioritario"
        }
    }

    var options: [String] {
        switch self {
        case .intail:
            return ["Bellezza"]
        case .pro:
            return ["Salute Mentale", "Bellezza", "Farmaceutico"]
        case .epic:
            return ["Salute Mentale", "Bellezza", "Farmaceutico", "Consulto Medico"]
        }
    }

    var defaultOption: String {
        switch self {
        case .intail: return "Bellezza"
        case .pro: return "Bellezza"
        case .epic: return "Salute Mentale"
        }
    }

    var features: [String] {
        switch self {
        case .intail:
            return [
                "Risposte basate su IA di livello base",
                "Fino a 5 domande al giorno",
                "Accesso limitato a una sola categoria"
            ]
        case .pro:
            return [
                "Risposte basate su IA con personalizzazione",
                "Domande illimitate nella categoria scelta",
                "Accesso 24/7 via web o app"
            ]
        case .epic:
            return [
                "Personalizzazione avanzata tramite IA",
                "Accesso illimitato a tutte le categorie",
                "Supporto prioritario e accesso anticipato alle nuove funzionalità"
            ]
        }
    }

    var purchaseLink: String {
        switch self {
        case .intail: return "https://todopharma.it/pricing#iniziale"
        case .pro: return "https://todopharma.it/pricing#pro"
        case .epic: return "https://todopharma.it/pricing#epic"
        }
    }
}

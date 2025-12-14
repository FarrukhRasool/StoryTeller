import SwiftUI

struct PackagesPitchView: View {
    @Environment(\.openURL) private var openURL
    @State private var selectedPlan: Plan = .pro

    var body: some View {
        VStack(spacing: 16) {
            // MARK: - Plan Tabs
            HStack(spacing: 16) {
                ForEach(Plan.allCases, id: \.self) { plan in
                    PlanTab(
                        title: plan.title,
                        isSelected: selectedPlan == plan
                    )
                    .onTapGesture {
                        withAnimation(.easeInOut) {
                            selectedPlan = plan
                        }
                    }
                }
            }

            // MARK: - Card View
            VStack(alignment: .leading, spacing: 16) {
                // Header
                ZStack(alignment: .center) {
                    Color.accentColor
                        .frame(height: 80)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    Text(selectedPlan.title)
                        .font(.headline)
                        .foregroundColor(.white)
                }

                // Price
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text("€")
                        .font(.title2)
                        .bold()
                    Text(selectedPlan.price)
                        .font(.system(size: 40, weight: .bold))
                    Text("/MESE")
                        .font(.headline)
                        .foregroundColor(.gray)
                }
                .padding(.horizontal)

                // Ideal For
                VStack(alignment: .leading, spacing: 4) {
                    Text("Ideale per:")
                        .foregroundColor(.teal)
                        .font(.headline)
                    Text(selectedPlan.idealFor)
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                .padding(.horizontal)

                Divider()

                // Choose One
                VStack(alignment: .leading, spacing: 12) {
                    Text("Scegline uno:")
                        .foregroundColor(.teal)
                        .font(.headline)
                    
                    ForEach(selectedPlan.options, id: \.self) { option in
                        ChooseOptionRow(
                            title: option,
                            isSelected: option == selectedPlan.defaultOption
                        )
                    }
                }
                .padding(.horizontal)

                Divider()

                // Features
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(selectedPlan.features, id: \.self) { feature in
                        FeatureRow(title: feature)
                    }
                }
                .padding(.horizontal)

                // Button
                Button(action: {
                    if let url = URL(string: selectedPlan.purchaseLink) {
                        openURL(url)
                    }
                }) {
                    Text("Acquista ora")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.accentColor)
                        .foregroundColor(.white)
                        .cornerRadius(16)
                }
                .padding(.horizontal)
                .padding(.vertical)
            }
            .background(Color.white)
            .cornerRadius(16)
            .shadow(radius: 5)
            .padding()

            Spacer()
        }
        .padding(.top, 40)
    }
}


struct PlanTab: View {
    let title: String
    let isSelected: Bool
    
    var body: some View {
        Text(title)
            .font(.subheadline)
            .padding(.vertical, 8)
            .padding(.horizontal, 16)
            .background(isSelected ? Color.teal : Color.white)
            .foregroundColor(isSelected ? .white : .black)
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.accentColor.opacity(0.5), lineWidth: 1)
            )
    }
}

struct ChooseOptionRow: View {
    let title: String
    let isSelected: Bool
    
    var body: some View {
        HStack {
            Image(systemName: isSelected ? "checkmark.circle" : "circle")
                .foregroundColor(isSelected ? .teal : .gray)
            Text(title)
                .font(.subheadline)
        }
    }
}

struct FeatureRow: View {
    let title: String
    
    var body: some View {
        HStack(alignment: .top) {
            Image(systemName: "checkmark.circle")
                .foregroundColor(.teal)
            Text(title)
                .font(.subheadline)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

import SwiftUI

struct BankingCardView: View {
    let cardNumber: String
    let cardHolderName: String
    let expirationDate: String
    let cvv: String
    let cardType: String // "DEBIT" or "CREDIT"
    let status: String // "ACTIVE" or "BLOCKED"
    let gradientStyle: GradientStyle
    let isDark: Bool
    
    enum GradientStyle {
        case cobalt
        case obsidian
        case emerald
        case gold
        case sunset
        
        var gradient: LinearGradient {
            switch self {
            case .cobalt: return Theme.Gradients.tealDeep
            case .obsidian: return Theme.Gradients.obsidian
            case .emerald: return Theme.Gradients.emeraldGreen
            case .gold: return Theme.Gradients.luxuryGold
            case .sunset: return Theme.Gradients.platinum
            }
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Card Header
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("BankSphere")
                        .font(.system(size: 18, weight: .black, design: .rounded))
                        .italic()
                        .foregroundColor(.white)
                    Text(cardType.uppercased())
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .foregroundColor(.white.opacity(0.8))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(.white.opacity(0.2))
                        .cornerRadius(4)
                }
                Spacer()
                Image(systemName: "contact.sensor..fill")
                    .font(.title2)
                    .foregroundColor(.white.opacity(0.8))
                    .rotationEffect(.degrees(90))
            }
            .padding(.top, 20)
            .padding(.horizontal, 20)
            
            Spacer()
            
            // Chip Graphic
            Image(systemName: "cpu")
                .font(.system(size: 32))
                .foregroundColor(Color(hex: "F59E0B"))
                .padding(.horizontal, 20)
                .padding(.bottom, 12)
            
            // Card Number
            Text(formattedCardNumber)
                .font(.system(size: 20, weight: .semibold, design: .monospaced))
                .foregroundColor(.white)
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
            
            // Footer
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("CARD HOLDER")
                        .font(.system(size: 8, weight: .semibold, design: .rounded))
                        .foregroundColor(.white.opacity(0.6))
                    Text(cardHolderName.uppercased())
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .lineLimit(1)
                }
                Spacer()
                HStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("EXPIRES")
                            .font(.system(size: 8, weight: .semibold, design: .rounded))
                            .foregroundColor(.white.opacity(0.6))
                        Text(expirationDate)
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        Text("CVV")
                            .font(.system(size: 8, weight: .semibold, design: .rounded))
                            .foregroundColor(.white.opacity(0.6))
                        Text(cvv)
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
        }
        .frame(height: 200)
        .background(gradientStyle.gradient)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.15), radius: 10, x: 0, y: 8)
        .overlay(
            Group {
                if status == "BLOCKED" {
                    ZStack {
                        Color.black.opacity(0.6)
                            .cornerRadius(16)
                        VStack(spacing: 8) {
                            Image(systemName: "lock.fill")
                                .font(.system(size: 28))
                                .foregroundColor(.white)
                            Text("CARD BLOCKED")
                                .font(.system(size: 14, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                                .tracking(2)
                        }
                    }
                }
            }
        )
    }
    
    private var formattedCardNumber: String {
        guard cardNumber.count == 16 else { return "•••• •••• •••• ••••" }
        let index4 = cardNumber.index(cardNumber.startIndex, offsetBy: 4)
        let index8 = cardNumber.index(cardNumber.startIndex, offsetBy: 8)
        let index12 = cardNumber.index(cardNumber.startIndex, offsetBy: 12)
        
        let p1 = cardNumber[..<index4]
        let p2 = cardNumber[index4..<index8]
        let p3 = cardNumber[index8..<index12]
        let p4 = cardNumber[index12...]
        
        return "\(p1) \(p2) \(p3) \(p4)"
    }
}

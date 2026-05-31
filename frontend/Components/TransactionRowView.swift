import SwiftUI

struct TransactionRowView: View {
    let title: String
    let description: String
    let amount: Double
    let transactionType: String // "DEBIT", "CREDIT", "TRANSFER", "DEPOSIT", "WITHDRAWAL"
    let status: String // "SUCCESS", "FAILED"
    let date: Date
    let isDark: Bool
    
    var body: some View {
        HStack(spacing: 12) {
            // Icon
            ZStack {
                Circle()
                    .fill(iconBackgroundColor.opacity(0.15))
                    .frame(width: 44, height: 44)
                
                Image(systemName: iconName)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(iconColor)
            }
            
            // Text Details
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundColor(Theme.Colors.textPrimary(isDark: isDark))
                
                Text(formattedDate)
                    .font(.system(size: 12, design: .rounded))
                    .foregroundColor(Theme.Colors.textSecondary(isDark: isDark))
            }
            
            Spacer()
            
            // Amount and Status
            VStack(alignment: .trailing, spacing: 4) {
                Text(amountString)
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundColor(amountColor)
                
                if status == "FAILED" {
                    Text("FAILED")
                        .font(.system(size: 9, weight: .bold, design: .rounded))
                        .foregroundColor(Theme.Colors.danger)
                        .padding(.horizontal, 4)
                        .padding(.vertical, 2)
                        .background(Theme.Colors.danger.opacity(0.1))
                        .cornerRadius(4)
                }
            }
        }
        .padding(.vertical, 8)
    }
    
    // MARK: - Format Helpers
    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
    
    private var isCredit: Bool {
        transactionType == "CREDIT" || transactionType == "DEPOSIT"
    }
    
    private var amountString: String {
        let sign = isCredit ? "+" : "-"
        return "\(sign)$\(String(format: "%.2f", amount))"
    }
    
    private var amountColor: Color {
        if status == "FAILED" {
            return Theme.Colors.textSecondary(isDark: isDark)
        }
        return isCredit ? Theme.Colors.accent : Theme.Colors.textPrimary(isDark: isDark)
    }
    
    private var iconName: String {
        switch transactionType {
        case "DEPOSIT":
            return "arrow.down.right.circle.fill"
        case "WITHDRAWAL":
            return "arrow.up.left.circle.fill"
        case "TRANSFER":
            return "arrow.left.arrow.right.circle.fill"
        case "CREDIT":
            return "plus.circle.fill"
        default:
            return "minus.circle.fill"
        }
    }
    
    private var iconColor: Color {
        switch transactionType {
        case "DEPOSIT", "CREDIT":
            return Theme.Colors.accent
        case "WITHDRAWAL":
            return Theme.Colors.danger
        case "TRANSFER":
            return Theme.Colors.primary
        default:
            return Theme.Colors.textSecondary(isDark: isDark)
        }
    }
    
    private var iconBackgroundColor: Color {
        iconColor
    }
}

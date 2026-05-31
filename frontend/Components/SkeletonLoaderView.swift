import SwiftUI

struct ShimmerModifier: ViewModifier {
    @State private var phase: CGFloat = 0
    let isDark: Bool
    
    func body(content: Content) -> some View {
        content
            .overlay(
                GeometryReader { geo in
                    let base = Theme.Colors.skeletonBase(isDark: isDark)
                    let highlight = Theme.Colors.skeletonHighlight(isDark: isDark)
                    
                    LinearGradient(
                        colors: [base, highlight, base],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .rotationEffect(.degrees(20))
                    .offset(x: -geo.size.width + (phase * geo.size.width * 2))
                    .onAppear {
                        withAnimation(.linear(duration: 1.5).repeatForever(autoreverses: false)) {
                            phase = 1.0
                        }
                    }
                }
            )
            .mask(content)
    }
}

extension View {
    func shimmer(isDark: Bool) -> some View {
        modifier(ShimmerModifier(isDark: isDark))
    }
}

struct SkeletonBlockView: View {
    let width: CGFloat?
    let height: CGFloat
    let cornerRadius: CGFloat
    let isDark: Bool
    
    init(width: CGFloat? = nil, height: CGFloat = 20, cornerRadius: CGFloat = 8, isDark: Bool) {
        self.width = width
        self.height = height
        self.cornerRadius = cornerRadius
        self.isDark = isDark
    }
    
    var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius)
            .fill(Theme.Colors.skeletonBase(isDark: isDark))
            .frame(width: width, height: height)
            .shimmer(isDark: isDark)
    }
}

struct TransactionSkeletonRow: View {
    let isDark: Bool
    
    var body: some View {
        HStack(spacing: 12) {
            SkeletonBlockView(width: 48, height: 48, cornerRadius: 24, isDark: isDark)
            
            VStack(alignment: .leading, spacing: 6) {
                SkeletonBlockView(width: 140, height: 16, isDark: isDark)
                SkeletonBlockView(width: 80, height: 12, isDark: isDark)
            }
            
            Spacer()
            
            SkeletonBlockView(width: 60, height: 16, isDark: isDark)
        }
        .padding(.vertical, 8)
    }
}

struct DashboardSkeletonView: View {
    let isDark: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 8) {
                    SkeletonBlockView(width: 120, height: 14, isDark: isDark)
                    SkeletonBlockView(width: 200, height: 28, isDark: isDark)
                }
                Spacer()
                SkeletonBlockView(width: 44, height: 44, cornerRadius: 22, isDark: isDark)
            }
            
            // Balance Card
            SkeletonBlockView(height: 180, cornerRadius: Theme.Layout.cornerRadius, isDark: isDark)
            
            // Quick Actions
            HStack(spacing: 12) {
                ForEach(0..<4) { _ in
                    SkeletonBlockView(height: 60, cornerRadius: Theme.Layout.innerCornerRadius, isDark: isDark)
                }
            }
            
            // Transactions header
            SkeletonBlockView(width: 150, height: 22, isDark: isDark)
            
            // List of transactions
            VStack(spacing: 16) {
                ForEach(0..<4) { _ in
                    TransactionSkeletonRow(isDark: isDark)
                }
            }
        }
        .padding(Theme.Layout.padding)
    }
}

import SwiftUI

struct KycDetails: Codable, Identifiable {
    let id: String
    let customerId: String
    let panNumber: String
    let aadharNumber: String
    let verified: Bool
    let createdAt: String
}

struct KycVerificationView: View {
    @Environment(\.colorScheme) var systemScheme
    
    @State private var panNumber = ""
    @State private var aadharNumber = ""
    @State private var currentKyc: KycDetails? = nil
    
    @State private var isLoading = false
    @State private var isSubmitting = false
    @State private var errorMessage: String? = nil
    
    var body: some View {
        ZStack {
            Theme.Colors.background(isDark: isDark)
                .ignoresSafeArea()
            
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    headerSection
                    
                    if isLoading {
                        VStack {
                            ProgressView()
                                .padding()
                            Text("Fetching verification status...")
                                .font(.system(size: 14, design: .rounded))
                                .foregroundColor(Theme.Colors.textSecondary(isDark: isDark))
                        }
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.vertical, 40)
                    } else if let kyc = currentKyc {
                        // Display verified details
                        kycStatusCard(kyc: kyc)
                    } else {
                        // Form to submit KYC
                        kycFormSection
                    }
                    
                    if let error = errorMessage {
                        Text(error)
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundColor(Theme.Colors.danger)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity)
                    }
                }
                .padding(.horizontal, Theme.Layout.padding)
            }
        }
        .navigationTitle("KYC Verification")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await fetchKycStatus()
        }
    }
    
    private var isDark: Bool {
        systemScheme == .dark
    }
    
    // MARK: - Subviews
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("KYC Verification")
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundColor(Theme.Colors.textPrimary(isDark: isDark))
            Text("Verify your identity with standard documents to activate premium transfers.")
                .font(.system(size: 14, design: .rounded))
                .foregroundColor(Theme.Colors.textSecondary(isDark: isDark))
        }
        .padding(.top, 10)
    }
    
    private func kycStatusCard(kyc: KycDetails) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                ZStack {
                    Circle()
                        .fill((kyc.verified ? Theme.Colors.accent : Theme.Colors.warning).opacity(0.15))
                        .frame(width: 50, height: 50)
                    Image(systemName: kyc.verified ? "checkmark.shield.fill" : "hourglass.badge.plus")
                        .font(.title3)
                        .foregroundColor(kyc.verified ? Theme.Colors.accent : Theme.Colors.warning)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(kyc.verified ? "IDENTITY VERIFIED" : "VERIFICATION PENDING")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundColor(kyc.verified ? Theme.Colors.accent : Theme.Colors.warning)
                    Text(kyc.verified ? "Your profile is fully verified." : "Our team is reviewing your details.")
                        .font(.system(size: 12, design: .rounded))
                        .foregroundColor(Theme.Colors.textSecondary(isDark: isDark))
                }
                Spacer()
            }
            
            Divider()
                .background(Theme.Colors.border(isDark: isDark))
            
            VStack(alignment: .leading, spacing: 10) {
                detailRow(title: "PAN CARD NUMBER", value: kyc.panNumber)
                detailRow(title: "AADHAAR NUMBER", value: "•••• •••• " + String(kyc.aadharNumber.suffix(4)))
                detailRow(title: "SUBMISSION ID", value: kyc.id)
            }
        }
        .padding(20)
        .background(Theme.Colors.cardBackground(isDark: isDark))
        .cornerRadius(Theme.Layout.cornerRadius)
        .overlay(
            RoundedRectangle(cornerRadius: Theme.Layout.cornerRadius)
                .stroke(Theme.Colors.border(isDark: isDark), lineWidth: 1)
        )
    }
    
    private func detailRow(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: 10, weight: .bold, design: .rounded))
                .foregroundColor(Theme.Colors.textSecondary(isDark: isDark))
            Text(value)
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundColor(Theme.Colors.textPrimary(isDark: isDark))
        }
    }
    
    private var kycFormSection: some View {
        VStack(spacing: 20) {
            CustomTextField(
                title: "PAN CARD NUMBER (10 CHARACTERS)",
                placeholder: "e.g. ABCDE1234F",
                text: $panNumber,
                iconName: "creditcard.fill",
                isDark: isDark
            )
            .onChange(of: panNumber) { _, newValue in
                panNumber = newValue.uppercased()
            }
            
            CustomTextField(
                title: "AADHAAR CARD NUMBER (12 DIGITS)",
                placeholder: "e.g. 123456789012",
                text: $aadharNumber,
                iconName: "person.text.rectangle.fill",
                keyboardType: .numberPad,
                isDark: isDark
            )
            
            CustomButton(
                title: "Submit Documents",
                isLoading: isSubmitting,
                style: .filled,
                isDark: isDark
            ) {
                Task {
                    await submitKyc()
                }
            }
        }
        .padding(20)
        .background(Theme.Colors.cardBackground(isDark: isDark))
        .cornerRadius(Theme.Layout.cornerRadius)
        .overlay(
            RoundedRectangle(cornerRadius: Theme.Layout.cornerRadius)
                .stroke(Theme.Colors.border(isDark: isDark), lineWidth: 1)
        )
    }
    
    // MARK: - Logic
    private func fetchKycStatus() async {
        guard let customerId = KeychainManager.shared.customerId else { return }
        
        isLoading = true
        errorMessage = nil
        
        do {
            let wrapper: GatewayResponse<KycDetails> = try await NetworkManager.shared.request(
                urlPath: APIEndpoints.kycByCustomer(customerId: customerId),
                method: "GET",
                useAuth: true
            )
            
            if wrapper.success {
                self.currentKyc = wrapper.data
            }
        } catch {
            // Note: If no KYC exists, API usually returns 404 which is normal, so don't show error
            print("No KYC profile found for this customer.")
        }
        isLoading = false
    }
    
    private func submitKyc() async {
        guard let customerId = KeychainManager.shared.customerId else { return }
        
        guard panNumber.count == 10 else {
            errorMessage = "PAN number must be exactly 10 characters."
            return
        }
        guard aadharNumber.count == 12, Int64(aadharNumber) != nil else {
            errorMessage = "Aadhaar number must be exactly 12 digits."
            return
        }
        
        isSubmitting = true
        errorMessage = nil
        
        do {
            let urlString = APIEndpoints.createKyc(
                customerId: customerId,
                panNumber: panNumber,
                aadharNumber: aadharNumber
            )
            
            let wrapper: GatewayResponse<KycDetails> = try await NetworkManager.shared.request(
                urlPath: urlString,
                method: "POST",
                useAuth: true
            )
            
            if wrapper.success, let kyc = wrapper.data {
                // Link KYC to Customer profile
                let updateKycUrl = APIEndpoints.updateKycId(customerId: customerId, kycId: kyc.id)
                let _: GatewayResponse<CustomerDTO> = try await NetworkManager.shared.request(
                    urlPath: updateKycUrl,
                    method: "PUT",
                    useAuth: true
                )
                
                self.currentKyc = kyc
            } else {
                throw NetworkError.httpError(statusCode: 400, message: wrapper.message ?? "KYC submission failed")
            }
        } catch {
            errorMessage = error.localizedDescription
        }
        isSubmitting = false
    }
}

import SwiftUI

struct NotificationItem: Codable, Identifiable {
    let id: String
    let type: String // "TRANSACTION", "SYSTEM", etc.
    let title: String
    let message: String
    var isRead: Bool
    let createdAt: String
}

// Spring Boot Pageable wrapper DTO
struct NotificationPageWrapper: Codable {
    let content: [NotificationItem]
    let totalElements: Int
    let totalPages: Int
    let last: Bool
}

struct NotificationListView: View {
    @Environment(\.colorScheme) var systemScheme
    @AppStorage("isDarkModeEnabled") private var isDarkModeEnabled = false
    
    @State private var notifications: [NotificationItem] = []
    @State private var isLoading = false
    @State private var errorMessage: String? = nil
    
    var body: some View {
        ZStack {
            Theme.Colors.background(isDark: isDark)
                .ignoresSafeArea()
            
            VStack {
                if isLoading && notifications.isEmpty {
                    ProgressView("Loading alerts...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if notifications.isEmpty {
                    emptyNotificationsView
                } else {
                    List {
                        ForEach(notifications) { item in
                            notificationRow(item: item)
                                .listRowBackground(Theme.Colors.cardBackground(isDark: isDark))
                                .listRowSeparatorTint(Theme.Colors.border(isDark: isDark))
                        }
                    }
                    .listStyle(PlainListStyle())
                    .refreshable {
                        await fetchNotifications()
                    }
                }
            }
        }
        .navigationTitle("Notifications")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                if !notifications.isEmpty {
                    Button("Read All") {
                        Task {
                            await markAllAsRead()
                        }
                    }
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundColor(Theme.Colors.primary)
                }
            }
        }
        .task {
            await fetchNotifications()
        }
    }
    
    private var isDark: Bool {
        isDarkModeEnabled
    }
    
    // MARK: - Subviews
    private var emptyNotificationsView: some View {
        VStack(spacing: 12) {
            Spacer()
            ZStack {
                Circle()
                    .fill(Theme.Colors.primary.opacity(0.12))
                    .frame(width: 80, height: 80)
                Image(systemName: "bell.slash.fill")
                    .font(.system(size: 32))
                    .foregroundColor(Theme.Colors.textSecondary(isDark: isDark))
            }
            Text("All Caught Up")
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundColor(Theme.Colors.textPrimary(isDark: isDark))
            Text("You have no new alerts or transactions to review.")
                .font(.system(size: 13, design: .rounded))
                .foregroundColor(Theme.Colors.textSecondary(isDark: isDark))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 30)
            Spacer()
        }
    }
    
    private func notificationRow(item: NotificationItem) -> some View {
        Button(action: {
            if !item.isRead {
                Task {
                    await markAsRead(id: item.id)
                }
            }
        }) {
            HStack(alignment: .top, spacing: 12) {
                // Read/Unread Blue Dot Indicator
                Circle()
                    .fill(item.isRead ? Color.clear : Theme.Colors.primary)
                    .frame(width: 8, height: 8)
                    .padding(.top, 6)
                
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text(item.title)
                            .font(.system(size: 14, weight: item.isRead ? .medium : .bold, design: .rounded))
                            .foregroundColor(Theme.Colors.textPrimary(isDark: isDark))
                        Spacer()
                        Text(formattedTime(dateString: item.createdAt))
                            .font(.system(size: 10, design: .rounded))
                            .foregroundColor(Theme.Colors.textSecondary(isDark: isDark))
                    }
                    
                    Text(item.message)
                        .font(.system(size: 13, design: .rounded))
                        .foregroundColor(Theme.Colors.textSecondary(isDark: isDark))
                        .multilineTextAlignment(.leading)
                        .lineLimit(3)
                }
            }
            .padding(.vertical, 4)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    // MARK: - Format Helpers
    private func formattedTime(dateString: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSZ"
        if let date = formatter.date(from: dateString) {
            let relativeFormatter = RelativeDateTimeFormatter()
            relativeFormatter.unitsStyle = .full
            return relativeFormatter.localizedString(for: date, relativeTo: Date())
        }
        return "Recent"
    }
    
    // MARK: - Logic
    private func fetchNotifications() async {
        isLoading = true
        errorMessage = nil
        
        do {
            // Get all notifications page wrapper
            let wrapper: GatewayResponse<NotificationPageWrapper> = try await NetworkManager.shared.request(
                urlPath: APIEndpoints.notificationsList(page: 0, size: 40),
                method: "GET",
                useAuth: true
            )
            
            if wrapper.success, let data = wrapper.data {
                self.notifications = data.content
            }
        } catch {
            errorMessage = error.localizedDescription
            // Fallback mock alerts if microservice registry hasn't populated database yet
            loadMockNotifications()
        }
        isLoading = false
    }
    
    private func loadMockNotifications() {
        self.notifications = [
            NotificationItem(id: "1", type: "TRANSACTION", title: "Deposit Successful", message: "A deposit of $500.00 has been credited to your Savings Account.", isRead: false, createdAt: ISO8601DateFormatter().string(from: Date().addingTimeInterval(-60))),
            NotificationItem(id: "2", type: "SYSTEM", title: "KYC Update Required", message: "Please verify your PAN or Aadhaar card details to activate unlimited transfers.", isRead: false, createdAt: ISO8601DateFormatter().string(from: Date().addingTimeInterval(-3600))),
            NotificationItem(id: "3", type: "TRANSACTION", title: "Transfer Dispatched", message: "Successfully sent $100.00 to Jane Smith's partner account.", isRead: true, createdAt: ISO8601DateFormatter().string(from: Date().addingTimeInterval(-72000)))
        ]
    }
    
    private func markAsRead(id: String) async {
        do {
            let wrapper: GatewayResponse<ObjectDTO> = try await NetworkManager.shared.request(
                urlPath: APIEndpoints.markNotificationRead(id: id),
                method: "PUT",
                useAuth: true
            )
            
            if wrapper.success {
                if let index = notifications.firstIndex(where: { $0.id == id }) {
                    notifications[index].isRead = true
                }
            }
        } catch {
            print("Failed to mark notification read: \(error.localizedDescription)")
        }
    }
    
    private func markAllAsRead() async {
        do {
            let wrapper: GatewayResponse<ObjectDTO> = try await NetworkManager.shared.request(
                urlPath: APIEndpoints.markAllNotificationsRead,
                method: "PUT",
                useAuth: true
            )
            
            if wrapper.success {
                for index in 0..<notifications.count {
                    notifications[index].isRead = true
                }
            }
        } catch {
            print("Failed to mark all read: \(error.localizedDescription)")
            for index in 0..<notifications.count {
                notifications[index].isRead = true
            }
        }
    }
}

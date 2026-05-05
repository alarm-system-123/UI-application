import SwiftUI

struct AddHubSheet: View {
    @Environment(SecuritySystemManager.self) private var manager
    @Environment(\.dismiss) var dismiss
    
    @State private var macAddress = ""
    @State private var password = ""
    @State private var showError = false
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Дані пристрою"), footer: Text("Введіть MAC-адресу та буквено-цифровий пароль, вказаний у паспорті пристрою.")) {
                    
                    TextField("MAC Адреса", text: $macAddress)
                        .textInputAutocapitalization(.characters)
                        .autocorrectionDisabled()
                    
                    SecureField("Пароль", text: $password)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.none)
                        .keyboardType(.default)
                }
                
                // Відображення помилки, якщо пароль невірний
                if let error = manager.errorMessage, showError {
                    Text(error)
                        .foregroundColor(.red)
                        .font(.caption)
                }
            }
            .navigationTitle("Новий хаб")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Скасувати") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Додати") {
                        Task {
                            // Ховаємо попередню помилку перед новим запитом
                            showError = false
                            
                            let success = await manager.addNewHub(macAddress: macAddress, password: password)
                            if success {
                                dismiss()
                            } else {
                                showError = true
                            }
                        }
                    }
                    .disabled(macAddress.isEmpty || password.isEmpty || manager.isProcessing)
                }
            }
            // Показуємо індикатор завантаження під час перевірки
            .overlay {
                if manager.isProcessing {
                    ProgressView("Перевірка...")
                        .padding()
                        .background(Color(.systemBackground).opacity(0.8))
                        .cornerRadius(10)
                        .shadow(radius: 10)
                }
            }
        }
    }
}

import SwiftUI

struct LoginView: View {
    @Environment(SkillSwapStore.self) private var store

    @State private var isSignUpMode = false
    @State private var fullName = ""
    @State private var major = "Computer Science"
    @State private var email = ""
    @State private var password = ""
    @State private var showPassword = false

    private var isFormValid: Bool {
        let hasEmail = !email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        let hasPassword = !password.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        if isSignUpMode {
            return hasEmail && hasPassword && !fullName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
        return hasEmail && hasPassword
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    brandHeader

                    modePicker

                    credentialsCard

                    demoAccessCard
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 28)
            }
            .background(AppSurface.groupedBackground)
        }
    }

    private var brandHeader: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.indigo.opacity(0.22), .teal.opacity(0.18)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 96, height: 96)

                Image(systemName: "arrow.triangle.2.circlepath.circle.fill")
                    .font(.system(size: 52))
                    .foregroundStyle(.indigo)
            }

            Text("SkillSwap")
                .font(.system(size: 34, weight: .bold, design: .rounded))

            Text("Learn ↔ Teach ↔ Exchange Skills\nZero course fees. Powered by student peers.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.top, 8)
    }

    private var modePicker: some View {
        Picker("Auth Mode", selection: $isSignUpMode.animation(.snappy)) {
            Text("Login").tag(false)
            Text("Sign Up").tag(true)
        }
        .pickerStyle(.segmented)
    }

    private var credentialsCard: some View {
        VStack(spacing: 14) {
            if isSignUpMode {
                inputField(
                    title: "Full Name",
                    symbol: "person.fill",
                    text: $fullName,
                    isSecure: false
                )
                inputField(
                    title: "Major / Department",
                    symbol: "graduationcap.fill",
                    text: $major,
                    isSecure: false
                )
            }

            inputField(
                title: "Student Email",
                symbol: "envelope.fill",
                text: $email,
                isSecure: false
            )
            .emailInputStyle()

            HStack(spacing: 10) {
                Image(systemName: "lock.fill")
                    .foregroundStyle(.indigo)
                    .frame(width: 20)
                if showPassword {
                    TextField("Password", text: $password)
                } else {
                    SecureField("Password", text: $password)
                }
                Button {
                    showPassword.toggle()
                } label: {
                    Image(systemName: showPassword ? "eye.slash" : "eye")
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(showPassword ? "Hide password" : "Show password")
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(AppSurface.subtleBackground, in: RoundedRectangle(cornerRadius: 12, style: .continuous))

            Button {
                withAnimation(.spring) {
                    if isSignUpMode {
                        store.signUp(name: fullName, email: email, major: major)
                    } else {
                        store.login(email: email, password: password)
                    }
                }
            } label: {
                Text(isSignUpMode ? "Create Account & Pick Skills" : "Login")
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .disabled(!isFormValid)
            .padding(.top, 4)

            Button {
                withAnimation(.snappy) {
                    isSignUpMode.toggle()
                }
            } label: {
                Text(isSignUpMode ? "Already have an account? Login" : "New student? Sign up free")
                    .font(.subheadline.weight(.medium))
            }
        }
        .padding(18)
        .background(AppSurface.cardBackground, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    private var demoAccessCard: some View {
        VStack(spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "sparkles")
                    .foregroundStyle(.orange)
                Text("Swift Student Challenge Quick Access")
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)
            }

            Button {
                withAnimation(.spring) {
                    store.signInAsDemoStudent()
                }
            } label: {
                Label("Continue as Demo Student (Alex Rivera)", systemImage: "person.badge.shield.checkmark.fill")
                    .font(.subheadline.weight(.semibold))
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .tint(.indigo)
            .controlSize(.large)
        }
        .padding(16)
        .background(AppSurface.cardBackground, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    @ViewBuilder
    private func inputField(title: String, symbol: String, text: Binding<String>, isSecure: Bool) -> some View {
        HStack(spacing: 10) {
            Image(systemName: symbol)
                .foregroundStyle(.indigo)
                .frame(width: 20)
            if isSecure {
                SecureField(title, text: text)
            } else {
                TextField(title, text: text)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(AppSurface.subtleBackground, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

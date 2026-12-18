//
//  LoginView1.swift
//  XpertAlertsNewV
//
//  Created by IOS DEV on 12/11/26.
//

import SwiftUI
import Combine

struct LoginView: View {

    @StateObject private var viewModel: LoginViewModel

    @State private var visible = false
    @FocusState private var focusedField: LoginField?
    
    
    private var isUsernameActive: Bool {
        focusedField == .username || !viewModel.email.isEmpty
    }

    private var isPasswordActive: Bool {
        focusedField == .password || !viewModel.password.isEmpty
    }

    private enum LoginField {
        case username
        case password
    }

    @EnvironmentObject private var toastManager: ToastManager

    @Environment(\.horizontalSizeClass)
    private var horizontalSizeClass

    let coordinator: AppCoordinator
    let container: DIContainer

// Responsive Sizes

    @ScaledMetric(relativeTo: .body)
    private var taglineSize: CGFloat = 15

    @ScaledMetric(relativeTo: .body)
    private var serverTextSize: CGFloat = 12

    @ScaledMetric(relativeTo: .caption)
    private var versionTextSize: CGFloat = 11

    @ScaledMetric(relativeTo: .body)
    private var settingsIconSize: CGFloat = 22

    @ScaledMetric(relativeTo: .body)
    private var settingsButtonSize: CGFloat = 44

    init(
        container: DIContainer,
        coordinator: AppCoordinator
    ) {
        self.container = container
        self.coordinator = coordinator

        _viewModel = StateObject(
            wrappedValue: container.makeLoginViewModel()
        )
    }

    var body: some View {

        GeometryReader { geometry in

            ZStack {

                AppBackground()

                ScrollView {

                    VStack(spacing: 22) {

                // Settings Button

                        HStack {

                            Spacer()

                            Button {

                                coordinator.showBuildSettings()

                            } label: {

                                Image(systemName: "gearshape.fill")
                                    .font(
                                        .system(
                                            size: settingsIconSize,
                                            weight: .semibold
                                        )
                                    )
                                    .foregroundStyle(Color.themeGreen)
                                    .frame(
                                        width: settingsButtonSize,
                                        height: settingsButtonSize
                                    )
                                    .contentShape(Rectangle())
                            }
                        }

                   // Logo

                        VStack(spacing: 8) {

                            Image("XpertAlerts")
                                .resizable()
                                .scaledToFit()
                                .frame(
                                    maxWidth: min(
                                        280,
                                        geometry.size.width - 80
                                    ),
                                    maxHeight: 120
                                )

                            Text("Secure business alert management")
                                .font(.avenirRegular(size: taglineSize))
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.center)
                                .fixedSize(
                                    horizontal: false,
                                    vertical: true
                                )
                        }
                        .padding(.top, 4)

                   // Login Card

                        AppCard {

                            VStack(spacing: 16) {

                                SectionTitle(
                                    title: "Sign in",
                                    subtitle:
                                        "Use your XpertAlerts account credentials.",
                                    icon: "person.crop.circle"
                                )

                                loginField(
                                    "person.fill",
                                    "User ID / Email",
                                    text: $viewModel.email,
                                    secure: false,
                                    focus: .username,
                                    isActive: isUsernameActive
                                )
                                

                                loginField(
                                    "lock.fill",
                                    "Password",
                                    text: $viewModel.password,
                                    secure: !visible,
                                    focus: .password,
                                    isActive: isPasswordActive
                                ) {
                                    visible.toggle()
                                }

                                PrimaryButton(
                                    title: viewModel.isLoading
                                    ? "Signing in…"
                                    : "Login",
                                    systemImage: "arrow.right.circle.fill"
                                ) {

                                    viewModel.login()
                                }
                                .disabled(viewModel.isLoading)
                            }
                        }

                //Server Status

                        HStack(
                            alignment: .top,
                            spacing: 8
                        ) {

                            Image(
                                systemName:
                                    UserDefaults.standard.bool(
                                        forKey: "BaseURLVerified"
                                    )
                                ? "checkmark.seal.fill"
                                : "exclamationmark.triangle.fill"
                            )
                            .foregroundStyle(
                                UserDefaults.standard.bool(
                                    forKey: "BaseURLVerified"
                                )
                                ? Color.themeGreen
                                : Color.themeOrange
                            )

                            Text(
                                UserDefaults.standard.bool(
                                    forKey: "BaseURLVerified"
                                )
                                ? "Server verified for this session."
                                : "Test the server connection in Settings before login."
                            )
                            .font(.avenirRegular(size: serverTextSize))
                            .foregroundStyle(.secondary)
                            .fixedSize(
                                horizontal: false,
                                vertical: true
                            )
                        }
                        .frame(maxWidth: .infinity, alignment: .center)
                        .multilineTextAlignment(.center)

             //Version

                        Text("App Version · v1.0")
                            .font(.avenirRegular(size: versionTextSize))
                            .foregroundStyle(.tertiary)
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 18)

                    // iPad: Keep the login content centered
                    // and prevent it from becoming too wide.

                    .frame(
                        maxWidth: horizontalSizeClass == .regular
                        ? 480
                        : .infinity
                    )
                    .frame(
                        maxWidth: .infinity,
                        minHeight: geometry.size.height,
                        alignment: .top
                    )
                }
            }
        }
        .navigationBarHidden(true)

//Login Error

        //Login Error
        //Login Error

//        .alert(
//            "Authentication Failed",
//            isPresented: Binding(
//                get: {
//                    viewModel.errorMessage != nil
//                },
//                set: {
//                    if !$0 {
//                        viewModel.errorMessage = nil
//                    }
//                }
//            )
//        ) {
//
//            Button("OK", role: .cancel) {}
//
//        } message: {
//
//            Text(
//                viewModel.errorMessage
//                ?? "An error occurred."
//            )
//        }
        
        
        
        // Login Error Toast

        // Login Error Toast - Red

        .onReceive(
            viewModel.$errorMessage.compactMap { $0 }
        ) { message in
            toastManager.showError(message)
        }

        // Login Warning Toast - Orange

        .onReceive(
            viewModel.$warningMessage.compactMap { $0 }
        ) { message in
            toastManager.showWarning(message)
        }

// Login Result

        .onReceive(viewModel.$loginResult) { result in

            guard let result else {
                return
            }

            toastManager.showSuccess("Login successful")
            coordinator.showAlerts()
        }
    }

// Login Field

    @ViewBuilder
    private func loginField(
        _ icon: String,
        _ title: String,
        text: Binding<String>,
        secure: Bool,
        focus: LoginField,
        isActive: Bool,
        action: (() -> Void)? = nil
    ) -> some View {

        HStack(spacing: 12) {

            Image(systemName: icon)
                .foregroundStyle(Color.themeGreen)
                .frame(width: 20)

            if secure {

                SecureField(
                    title,
                    text: text
                )
                .focused($focusedField, equals: focus)
                .submitLabel(.done)

            } else {

                TextField(
                    title,
                    text: text
                )
                .focused($focusedField, equals: focus)
                .submitLabel(focus == .username ? .next : .done)
                .onSubmit {
                    if focus == .username {
                        focusedField = .password
                    }
                }
            }

            if let action {

                Button(action: action) {

                    Image(
                        systemName: visible
                        ? "eye.slash.fill"
                        : "eye.fill"
                    )
                    .foregroundStyle(.secondary)
                }
            }
        }
//        .textInputAutocapitalization(.never)
//        .autocorrectionDisabled()
//        .padding(14)
//        .background(
//            Color(.secondarySystemGroupedBackground),
//            in: RoundedRectangle(
//                cornerRadius: 14
//            )
//        )
        
   
        .animation(.easeInOut(duration: 0.2), value: focusedField)
        
        .textInputAutocapitalization(.never)
        .autocorrectionDisabled()
        .padding(14)
        .background(
            Color(.secondarySystemGroupedBackground),
            in: RoundedRectangle(cornerRadius: 14)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(
                    isActive
                        ? Color.themeGreen
                        : Color.gray.opacity(0.25),
                    lineWidth: isActive ? 2 : 1
                )
        )
        .animation(.easeInOut(duration: 0.2), value: isActive)
        
//        .overlay {
//            RoundedRectangle(cornerRadius: 14)
//                .strokeBorder(
//                    AngularGradient(
//                        stops: [
//                            .init(color: .themeOrange, location: 0.0),
//                            .init(color: .themeOrange, location: 0.5),
//                            .init(color: .themeGreen, location: 0.5),
//                            .init(color: .themeGreen, location: 1.0)
//                        ],
//                        center: .center,
//                        startAngle: .degrees(0),
//                        endAngle: .degrees(360)
//                    ),
//                    lineWidth: isActive ? 2 : 1
//                )
//        }
//        .animation(.easeInOut(duration: 0.2), value: isActive)

        
    }
}

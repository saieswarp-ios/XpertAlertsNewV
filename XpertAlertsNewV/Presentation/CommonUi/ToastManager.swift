
import SwiftUI
import Combine

// MARK: - Toast Type

enum ToastType {

    case success
    case error
    case warning

    var color: Color {
        switch self {
        case .success:
            return Color.green

        case .error:
            return Color.red

        case .warning:
            return Color.orange
        }
    }

    var icon: String {
        switch self {
        case .success:
            return "checkmark.circle.fill"

        case .error:
            return "xmark.circle.fill"

        case .warning:
            return "exclamationmark.triangle.fill"
        }
    }
}

// MARK: - Toast Manager

@MainActor
final class ToastManager: ObservableObject {

    @Published var message: String?
    @Published var type: ToastType?

    private var hideTask: Task<Void, Never>?

    func showSuccess(_ message: String) {
        display(message, type: .success)
    }

    func showError(_ message: String) {
        display(message, type: .error)
    }

    func showWarning(_ message: String) {
        display(message, type: .warning)
    }

    // Keep existing show() calls working
    func show(_ message: String) {
        showSuccess(message)
    }

    private func display(_ message: String, type: ToastType) {

        hideTask?.cancel()

        self.message = message
        self.type = type

        hideTask = Task { [weak self] in

            try? await Task.sleep(
                nanoseconds: 2_500_000_000
            )

            guard !Task.isCancelled else {
                return
            }

            self?.message = nil
            self?.type = nil
        }
    }

    func dismiss() {
        hideTask?.cancel()
        message = nil
        type = nil
    }
}

// MARK: - Toast Banner

private struct ToastBanner: View {

    let message: String
    let type: ToastType

    var body: some View {

        HStack(spacing: 10) {

            Image(systemName: type.icon)

            Text(message)
                .font(.avenirMedium(size: 15))
                .multilineTextAlignment(.leading)

            Spacer()
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            type.color.opacity(0.95),
            in: RoundedRectangle(cornerRadius: 14)
        )
        .shadow(radius: 5)
        .padding(.horizontal, 20)
        .padding(.bottom, 20)
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Toast Presenter

struct ToastPresenter: ViewModifier {

    @ObservedObject var manager: ToastManager

    func body(content: Content) -> some View {

        content
            .overlay(alignment: .bottom) {

                if let message = manager.message,
                   let type = manager.type {

                    ToastBanner(
                        message: message,
                        type: type
                    )
                    .transition(
                        .move(edge: .bottom)
                            .combined(with: .opacity)
                    )
                    .onTapGesture {
                        manager.dismiss()
                    }
                }
            }
            .animation(
                .easeInOut(duration: 0.25),
                value: manager.message
            )
    }
}


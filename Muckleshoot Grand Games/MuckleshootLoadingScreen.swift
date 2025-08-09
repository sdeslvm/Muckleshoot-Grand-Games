import SwiftUI

// MARK: - Протоколы для улучшения расширяемости

protocol ProgressDisplayable {
    var progressPercentage: Int { get }
}

protocol BackgroundProviding {
    associatedtype BackgroundContent: View
    func makeBackground() -> BackgroundContent
}

// MARK: - Расширенная структура загрузки

struct MuckleshootLoadingOverlay: View, ProgressDisplayable {
    let progress: Double
    @State private var pulse = false
    var progressPercentage: Int { Int(progress * 100) }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Фон: logo + затемнение
                Image("logo")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()
                    .ignoresSafeArea()
                    .overlay(Color.black.opacity(0.45))

                VStack {
                    Spacer()
                    // Пульсирующий логотип
                    Image("logo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: geo.size.width * 0.38)
                        .scaleEffect(pulse ? 1.02 : 0.82)
                        .shadow(color: .black.opacity(0.25), radius: 16, y: 8)
                        .animation(
                            Animation.easeInOut(duration: 1.1).repeatForever(autoreverses: true),
                            value: pulse
                        )
                        .onAppear { pulse = true }
                        .padding(.bottom, 36)
                    // Прогрессбар и проценты
                    VStack(spacing: 14) {
                        Text("Loading \(progressPercentage)%")
                            .font(.system(size: 24, weight: .medium))
                            .foregroundColor(.white)
                            .shadow(radius: 1)
                        MuckleshootProgressBar(value: progress)
                            .frame(width: geo.size.width * 0.52, height: 10)
                    }
                    .padding(14)
                    .background(Color.black.opacity(0.22))
                    .cornerRadius(14)
                    .padding(.bottom, geo.size.height * 0.18)
                    Spacer()
                }
                .frame(width: geo.size.width, height: geo.size.height)
            }
        }
    }
}

// MARK: - Фоновые представления

struct MuckleshootBackground: View, BackgroundProviding {
    func makeBackground() -> some View {
        Image("background")
            .resizable()
            .scaledToFill()
            .ignoresSafeArea()
    }

    var body: some View {
        makeBackground()
    }
}

// MARK: - Индикатор прогресса с анимацией

struct MuckleshootProgressBar: View {
    let value: Double
    @State private var shimmerOffset: CGFloat = -200
    @State private var pulseIntensity: Double = 0.8
    @State private var neonGlow: Double = 1.0

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                // Background track with subtle glow
                backgroundTrack(height: geometry.size.height)

                // Main progress track with neon effect
                neonProgressTrack(in: geometry)

                // Animated shimmer effect
                shimmerEffect(in: geometry)
            }
        }
        .onAppear {
            startAnimations()
        }
    }

    private func backgroundTrack(height: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: height / 2)
            .fill(
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(hex: "#0A0F1C"), Color(hex: "#1A1F2E"), Color(hex: "#0A0F1C"),
                    ]),
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .frame(height: height)
            .overlay(
                RoundedRectangle(cornerRadius: height / 2)
                    .stroke(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color(hex: "#00FFFF").opacity(0.3),
                                Color(hex: "#FF00FF").opacity(0.2),
                                Color(hex: "#00FFFF").opacity(0.3),
                            ]),
                            startPoint: .leading,
                            endPoint: .trailing
                        ),
                        lineWidth: 1.5
                    )
            )
            .shadow(color: Color(hex: "#00FFFF").opacity(0.1), radius: 4, y: 0)
    }

    private func neonProgressTrack(in geometry: GeometryProxy) -> some View {
        let width = CGFloat(value) * geometry.size.width
        let height = geometry.size.height

        return ZStack {
            // Outer glow
            RoundedRectangle(cornerRadius: height / 2)
                .fill(
                    RadialGradient(
                        gradient: Gradient(colors: [
                            Color(hex: "#00FFFF").opacity(0.4 * neonGlow),
                            Color(hex: "#FF00FF").opacity(0.3 * neonGlow),
                            Color.clear,
                        ]),
                        center: .center,
                        startRadius: 0,
                        endRadius: height * 1.5
                    )
                )
                .frame(width: width + height, height: height * 2.5)
                .blur(radius: 8)

            // Main progress bar with animated gradient
            RoundedRectangle(cornerRadius: height / 2)
                .fill(
                    LinearGradient(
                        gradient: Gradient(stops: [
                            .init(color: Color(hex: "#00FFFF"), location: 0.0),
                            .init(color: Color(hex: "#0099FF"), location: 0.3),
                            .init(color: Color(hex: "#9900FF"), location: 0.7),
                            .init(color: Color(hex: "#FF00FF"), location: 1.0),
                        ]),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(width: width, height: height)
                .scaleEffect(y: pulseIntensity)
                .shadow(color: Color(hex: "#00FFFF").opacity(0.8), radius: 6, y: 0)
                .shadow(color: Color(hex: "#FF00FF").opacity(0.6), radius: 12, y: 0)

            // Inner highlight
            RoundedRectangle(cornerRadius: height / 2)
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color.white.opacity(0.8),
                            Color.white.opacity(0.2),
                            Color.clear,
                        ]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: width, height: height * 0.4)
                .offset(y: -height * 0.15)
                .blur(radius: 1)
        }
        .animation(.easeInOut(duration: 0.3), value: value)
    }

    private func shimmerEffect(in geometry: GeometryProxy) -> some View {
        let width = CGFloat(value) * geometry.size.width
        let height = geometry.size.height

        return RoundedRectangle(cornerRadius: height / 2)
            .fill(
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color.clear,
                        Color.white.opacity(0.6),
                        Color(hex: "#00FFFF").opacity(0.8),
                        Color.white.opacity(0.6),
                        Color.clear,
                    ]),
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .frame(width: 40, height: height)
            .offset(x: shimmerOffset)
            .clipShape(RoundedRectangle(cornerRadius: height / 2))
            .frame(width: width, height: height, alignment: .leading)
            .clipped()
    }

    private func startAnimations() {
        // Shimmer animation
        withAnimation(Animation.linear(duration: 2.0).repeatForever(autoreverses: false)) {
            shimmerOffset = 300
        }

        // Pulse animation
        withAnimation(Animation.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
            pulseIntensity = 1.1
        }

        // Neon glow animation
        withAnimation(Animation.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
            neonGlow = 1.3
        }
    }
}

// MARK: - Превью

#Preview("Vertical") {
    MuckleshootLoadingOverlay(progress: 0.2)
}

#Preview("Horizontal") {
    MuckleshootLoadingOverlay(progress: 0.2)
        .previewInterfaceOrientation(.landscapeRight)
}

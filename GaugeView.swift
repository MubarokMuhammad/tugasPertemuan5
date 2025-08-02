import SwiftUI

struct GaugeView: View {
    @State private var currentValue: Double = 15200
    @State private var animationAmount: Double = 0
    
    let maxValue: Double = 100000
    let minValue: Double = 0
    
    private var normalizedValue: Double {
        (currentValue - minValue) / (maxValue - minValue)
    }
    
    private var needleAngle: Angle {
        let startAngle: Double = 135 // Start from bottom-left
        let endAngle: Double = 45   // End at bottom-right
        let totalAngle = endAngle - startAngle + 360
        let valueAngle = totalAngle * normalizedValue
        return Angle(degrees: startAngle + valueAngle)
    }
    
    var body: some View {
        ZStack {
            // Background
            Color.black
                .ignoresSafeArea()
            
            VStack {
                ZStack {
                    // Outer ring with gradient
                    Circle()
                        .stroke(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    Color.blue.opacity(0.3),
                                    Color.blue.opacity(0.7),
                                    Color.blue
                                ]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 12
                        )
                        .frame(width: 280, height: 280)
                    
                    // Main gauge background
                    Circle()
                        .fill(
                            RadialGradient(
                                gradient: Gradient(colors: [
                                    Color.gray.opacity(0.8),
                                    Color.gray.opacity(0.4),
                                    Color.black.opacity(0.8)
                                ]),
                                center: .center,
                                startRadius: 20,
                                endRadius: 140
                            )
                        )
                        .frame(width: 260, height: 260)
                    
                    // Scale marks and labels
                    ForEach(0..<6) { index in
                        let angle = Angle(degrees: 135 + Double(index) * 54) // 270 degrees total, 5 intervals
                        let values = ["0", "1k", "5k", "10k", "25k", "50k", "100k+"]
                        
                        VStack {
                            Rectangle()
                                .fill(Color.white.opacity(0.8))
                                .frame(width: 2, height: index == 0 || index == 5 ? 25 : 20)
                            
                            Spacer()
                                .frame(height: 15)
                            
                            if index < values.count {
                                Text(values[index])
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(.white.opacity(0.9))
                            }
                            
                            Spacer()
                        }
                        .frame(height: 120)
                        .rotationEffect(angle)
                        .offset(y: -60)
                    }
                    
                    // Center hub
                    Circle()
                        .fill(
                            RadialGradient(
                                gradient: Gradient(colors: [
                                    Color.black,
                                    Color.gray.opacity(0.8)
                                ]),
                                center: .center,
                                startRadius: 2,
                                endRadius: 25
                            )
                        )
                        .frame(width: 50, height: 50)
                    
                    // Needle
                    Rectangle()
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    Color.blue.opacity(0.3),
                                    Color.blue,
                                    Color.cyan
                                ]),
                                startPoint: .bottom,
                                endPoint: .top
                            )
                        )
                        .frame(width: 4, height: 100)
                        .offset(y: -50)
                        .rotationEffect(needleAngle)
                        .animation(.easeInOut(duration: 1.5), value: animationAmount)
                    
                    // Center dot
                    Circle()
                        .fill(Color.blue)
                        .frame(width: 12, height: 12)
                }
                
                Spacer()
                    .frame(height: 40)
                
                // Value display
                VStack(spacing: 8) {
                    Text(formatValue(currentValue))
                        .font(.system(size: 48, weight: .light, design: .rounded))
                        .foregroundColor(.blue)
                        .animation(.easeInOut(duration: 1.0), value: currentValue)
                    
                    Text("Current Value")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white.opacity(0.7))
                }
            }
        }
        .onAppear {
            animationAmount = 1
        }
    }
    
    private func formatValue(_ value: Double) -> String {
        if value >= 1000 {
            return String(format: "%.1fk", value / 1000)
        } else {
            return String(format: "%.0f", value)
        }
    }
}

// Demo view with controls
struct GaugeDemo: View {
    @State private var sliderValue: Double = 15200
    
    var body: some View {
        VStack {
            GaugeView()
            
            VStack(spacing: 20) {
                Slider(value: $sliderValue, in: 0...100000, step: 100)
                    .accentColor(.blue)
                    .padding(.horizontal, 40)
                
                HStack {
                    Button("Random") {
                        withAnimation(.easeInOut(duration: 1.5)) {
                            sliderValue = Double.random(in: 0...100000)
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.blue)
                    
                    Spacer()
                    
                    Button("Reset") {
                        withAnimation(.easeInOut(duration: 1.5)) {
                            sliderValue = 15200
                        }
                    }
                    .buttonStyle(.bordered)
                }
                .padding(.horizontal, 40)
            }
            .padding(.bottom, 40)
        }
        .background(Color.black.ignoresSafeArea())
    }
}

#Preview {
    GaugeDemo()
}
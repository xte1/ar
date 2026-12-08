import SwiftUI

struct FloatingAppWindowView: View {
    @Binding var item: FloatingWindowItem
    var onClose: () -> Void
    
    @State private var dragOffset: CGSize = .zero
    @State private var currentScale: CGFloat = 1.0
    @State private var noteText: String = "اكتب ملاحظاتك المكانية هنا..."
    @State private var calcDisplay: String = "0"
    @State private var urlInput: String = ""
    
    var body: some View {
        VStack(spacing: 0) {
            // VisionOS-style Glass Window Header
            HStack(spacing: 10) {
                Button(action: onClose) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 18))
                        .foregroundStyle(.white.opacity(0.85))
                }
                
                Image(systemName: item.type.icon)
                    .foregroundStyle(item.type.color)
                
                Text(item.type.rawValue)
                    .font(.subheadline.bold())
                    .foregroundStyle(.white)
                
                Spacer()
                
                Image(systemName: "arrow.up.left.and.arrow.down.right")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.6))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(.ultraThinMaterial)
            
            Divider().background(Color.white.opacity(0.25))
            
            // Window Body
            Group {
                switch item.type {
                case .browser, .youtube:
                    VStack(spacing: 6) {
                        HStack {
                            TextField("أدخل الرابط...", text: $urlInput)
                                .textFieldStyle(.roundedBorder)
                                .font(.caption)
                                .autocapitalization(.none)
                            Button("اذهب") {
                                if !urlInput.isEmpty {
                                    let formatted = urlInput.hasPrefix("http") ? urlInput : "https://\(urlInput)"
                                    item.urlString = formatted
                                }
                            }
                            .font(.caption.bold())
                            .padding(.horizontal, 8)
                            .padding(.vertical, 5)
                            .background(Color.blue.opacity(0.8))
                            .foregroundColor(.white)
                            .cornerRadius(6)
                        }
                        .padding(.horizontal, 8)
                        .padding(.top, 6)
                        
                        WebViewWrapper(urlString: item.urlString)
                    }
                    
                case .notes:
                    TextEditor(text: $noteText)
                        .scrollContentBackground(.hidden)
                        .padding(10)
                        .foregroundColor(.white)
                        .font(.body)
                    
                case .calculator:
                    MiniCalculatorView()
                }
            }
            .frame(width: 300, height: 340)
            .background(.ultraThinMaterial.opacity(0.85))
        }
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [.white.opacity(0.6), .white.opacity(0.1)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.2
                )
        )
        .shadow(color: .black.opacity(0.45), radius: 20, x: 0, y: 12)
        .scaleEffect(item.scale * currentScale)
        .offset(
            x: item.offset.width + dragOffset.width,
            y: item.offset.height + dragOffset.height
        )
        .gesture(
            DragGesture()
                .onChanged { value in
                    dragOffset = value.translation
                }
                .onEnded { value in
                    item.offset.width += value.translation.width
                    item.offset.height += value.translation.height
                    dragOffset = .zero
                }
        )
        .simultaneousGesture(
            MagnificationGesture()
                .onChanged { value in
                    currentScale = value
                }
                .onEnded { value in
                    item.scale = max(0.6, min(1.6, item.scale * value))
                    currentScale = 1.0
                }
        )
        .onAppear {
            urlInput = item.urlString
        }
    }
}

struct MiniCalculatorView: View {
    @State private var display = "0"
    let buttons = [
        ["7", "8", "9", "÷"],
        ["4", "5", "6", "×"],
        ["1", "2", "3", "-"],
        ["C", "0", "=", "+"]
    ]
    
    var body: some View {
        VStack(spacing: 10) {
            HStack {
                Spacer()
                Text(display)
                    .font(.system(size: 32, weight: .light, design: .rounded))
                    .foregroundColor(.white)
                    .lineLimit(1)
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            
            ForEach(buttons, id: \.self) { row in
                HStack(spacing: 10) {
                    ForEach(row, id: \.self) { btn in
                        Button(action: { handleTap(btn) }) {
                            Text(btn)
                                .font(.title3.bold())
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                                .background(Color.white.opacity(0.18))
                                .foregroundColor(.white)
                                .clipShape(Circle())
                        }
                    }
                }
            }
        }
        .padding(12)
    }
    
    private func handleTap(_ btn: String) {
        if btn == "C" {
            display = "0"
        } else if btn == "=" {
            let exprString = display
                .replacingOccurrences(of: "×", with: "*")
                .replacingOccurrences(of: "÷", with: "/")
            let expr = NSExpression(format: exprString)
            if let result = expr.expressionValue(with: nil, context: nil) as? NSNumber {
                display = "\(result)"
            }
        } else {
            if display == "0" {
                display = btn
            } else {
                display += btn
            }
        }
    }
}

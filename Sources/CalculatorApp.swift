import SwiftUI

@main
struct CalculatorApp: App {
    var body: some Scene {
        WindowGroup { ContentView() }
    }
}

enum Op: String { case add = "+", sub = "−", mul = "×", div = "÷" }

enum Key: Hashable {
    case digit(String), dot, op(Op), equals, clear, sign, percent
}

struct CalcState {
    var display = "0"
    var accumulator: Double? = nil
    var pending: Op? = nil
    var startNew = false
    var justEvaluated = false
    var isError = false

    var value: Double { Double(display) ?? 0 }
    var canClearEntry: Bool { display != "0" && !isError && !(startNew && accumulator != nil) }

    var shown: String {
        if isError || display.contains("e") { return display }
        let neg = display.hasPrefix("-")
        let body = neg ? String(display.dropFirst()) : display
        let parts = body.split(separator: ".", omittingEmptySubsequences: false)
        let intPart = String(parts[0])
        var grouped = ""
        for (i, ch) in intPart.reversed().enumerated() {
            if i > 0 && i % 3 == 0 { grouped.append(",") }
            grouped.append(ch)
        }
        grouped = String(grouped.reversed())
        return (neg ? "-" : "") + grouped + (parts.count > 1 ? "." + String(parts[1]) : "")
    }

    var expression: String {
        guard let acc = accumulator, let p = pending else { return "" }
        return format(acc) + " " + p.rawValue
    }

    func format(_ n: Double) -> String {
        if n == n.rounded() && abs(n) < 1e12 { return String(Int64(n)) }
        return String(format: "%.10g", n)
    }

    func compute(_ a: Double, _ b: Double, _ op: Op) -> Double? {
        var r: Double
        switch op {
        case .add: r = a + b
        case .sub: r = a - b
        case .mul: r = a * b
        case .div:
            if b == 0 { return nil }
            r = a / b
        }
        return r.isFinite ? r : nil
    }

    mutating func fail() {
        isError = true; display = "Error"
        accumulator = nil; pending = nil; startNew = true; justEvaluated = false
    }

    mutating func resetAll() {
        display = "0"; accumulator = nil; pending = nil
        startNew = false; justEvaluated = false; isError = false
    }

    mutating func prepareEntry() {
        if isError { resetAll() }
        if startNew || justEvaluated {
            display = "0"
            startNew = false
            if justEvaluated { accumulator = nil; pending = nil; justEvaluated = false }
        }
    }

    mutating func press(_ key: Key) {
        switch key {
        case .digit(let d):
            prepareEntry()
            if display.filter({ $0.isNumber }).count >= 12 { return }
            display = display == "0" ? d : display + d
        case .dot:
            prepareEntry()
            if !display.contains(".") { display += "." }
        case .op(let o):
            if isError { return }
            justEvaluated = false
            if let acc = accumulator, let p = pending, !startNew {
                guard let r = compute(acc, value, p) else { fail(); return }
                accumulator = r; display = format(r)
            } else if accumulator == nil || pending == nil {
                accumulator = value
            }
            pending = o
            startNew = true
        case .equals:
            guard !isError, let acc = accumulator, let p = pending else { return }
            guard let r = compute(acc, value, p) else { fail(); return }
            display = format(r)
            accumulator = nil; pending = nil
            justEvaluated = true; startNew = false
        case .percent:
            if isError { return }
            display = format(value / 100)
        case .sign:
            if isError || display == "0" { return }
            display = display.hasPrefix("-") ? String(display.dropFirst()) : "-" + display
        case .clear:
            if canClearEntry { display = "0"; justEvaluated = false } else { resetAll() }
        }
    }
}

struct ContentView: View {
    @State private var calc = CalcState()
    private let gap: CGFloat = 12

    private var rows: [[Key]] {
        [[.clear, .sign, .percent, .op(.div)],
         [.digit("7"), .digit("8"), .digit("9"), .op(.mul)],
         [.digit("4"), .digit("5"), .digit("6"), .op(.sub)],
         [.digit("1"), .digit("2"), .digit("3"), .op(.add)]]
    }

    private func title(_ k: Key) -> String {
        switch k {
        case .digit(let d): return d
        case .dot: return "."
        case .op(let o): return o.rawValue
        case .equals: return "="
        case .clear: return calc.canClearEntry || calc.accumulator != nil ? "C" : "AC"
        case .sign: return "+/−"
        case .percent: return "%"
        }
    }

    private func colors(_ k: Key) -> (Color, Color) {
        switch k {
        case .op: return (Color(red: 0.31, green: 0.56, blue: 0.49), .white)
        case .equals: return (Color(red: 0.88, green: 0.40, blue: 0.30), .white)
        case .clear, .sign, .percent: return (Color(white: 0.32), .white)
        default: return (Color(white: 0.2), .white)
        }
    }

    private func button(_ k: Key, width: CGFloat, height: CGFloat) -> some View {
        let c = colors(k)
        return Button { calc.press(k) } label: {
            Text(title(k))
                .font(.system(size: 30, weight: .regular, design: .rounded))
                .frame(width: width, height: height)
                .background(c.0)
                .foregroundColor(c.1)
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
    }

    var body: some View {
        GeometryReader { geo in
            let w = (geo.size.width - gap * 5) / 4
            let h = min(w, (geo.size.height * 0.5 - gap * 5) / 5)
            VStack(spacing: gap) {
                Spacer(minLength: 0)
                VStack(alignment: .trailing, spacing: 4) {
                    Text(calc.expression)
                        .font(.system(size: 22, design: .rounded))
                        .foregroundColor(.gray)
                        .lineLimit(1)
                    Text(calc.shown)
                        .font(.system(size: 72, weight: .light, design: .rounded))
                        .minimumScaleFactor(0.3)
                        .lineLimit(1)
                        .foregroundColor(.white)
                }
                .frame(maxWidth: .infinity, alignment: .trailing)
                .padding(.horizontal, gap + 8)
                ForEach(0..<rows.count, id: \.self) { r in
                    HStack(spacing: gap) {
                        ForEach(rows[r], id: \.self) { k in button(k, width: w, height: h) }
                    }
                }
                HStack(spacing: gap) {
                    button(.digit("0"), width: w * 2 + gap, height: h)
                    button(.dot, width: w, height: h)
                    button(.equals, width: w, height: h)
                }
            }
            .padding(.horizontal, gap)
            .padding(.bottom, gap)
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .background(Color.black.ignoresSafeArea())
        .preferredColorScheme(.dark)
    }
}

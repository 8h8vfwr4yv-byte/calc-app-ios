import SwiftUI

// 四则运算状态模型：维护显示文本、左操作数、运算符、是否等待输入新数字
final class CalculatorModel: ObservableObject {
    @Published var display: String = "0"

    private var leftOperand: Double?
    private var pendingOperator: Operator?
    private var typingNewNumber = true

    enum Operator {
        case add, subtract, multiply, divide
    }

    // 数字 0-9 与小数点输入
    func inputDigit(_ digit: String) {
        if typingNewNumber {
            display = digit == "." ? "0." : digit
            typingNewNumber = false
        } else {
            if digit == ".", display.contains(".") { return }
            if display == "0", digit != "." { display = digit }
            else { display += digit }
        }
    }

    // 运算符：记录左操作数与待执行运算符
    func inputOperator(_ op: Operator) {
        let value = Double(display) ?? 0
        leftOperand = value
        pendingOperator = op
        typingNewNumber = true
    }

    // 等号：完成计算
    func equals() {
        guard let left = leftOperand, let op = pendingOperator,
              let right = Double(display) else { return }

        let result: Double
        switch op {
        case .add: result = left + right
        case .subtract: result = left - right
        case .multiply: result = left * right
        case .divide:
            result = right == 0 ? 0 : left / right
        }

        display = format(result)
        leftOperand = nil
        pendingOperator = nil
        typingNewNumber = true
    }

    // 清空全部
    func clear() {
        display = "0"
        leftOperand = nil
        pendingOperator = nil
        typingNewNumber = true
    }

    // 正负号切换
    func toggleSign() {
        guard let value = Double(display) else { return }
        display = format(-value)
    }

    // 百分比
    func percent() {
        guard let value = Double(display) else { return }
        display = format(value / 100)
    }

    private func format(_ number: Double) -> String {
        if number.truncatingRemainder(dividingBy: 1) == 0 {
            return String(Int(number))
        }
        return String(number)
    }
}

struct CalculatorView: View {
    @StateObject private var model = CalculatorModel()

    private let buttons: [[String]] = [
        ["AC", "±", "%", "÷"],
        ["7", "8", "9", "×"],
        ["4", "5", "6", "−"],
        ["1", "2", "3", "+"],
        ["0", ".", "="]
    ]

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Spacer()
                Text(model.display)
                    .font(.system(size: 56, weight: .light))
                    .minimumScaleFactor(0.4)
                    .lineLimit(1)
                    .padding(.trailing, 20)
            }
            .padding(.top, 40)

          GlassEffectContainer(spacing: 12) {
            VStack(spacing: 12) {
            ForEach(buttons, id: \.self) { row in
                HStack(spacing: 12) {
                    ForEach(row, id: \.self) { title in
                        button(for: title)
                    }
                }
            }
            }
          }
            Spacer()
        }
        .padding()
        .background {
            ZStack {
                Color.black
                Circle().fill(Color.blue.opacity(0.45)).frame(width: 340, height: 340).blur(radius: 90).offset(x: -110, y: -260)
                Circle().fill(Color.purple.opacity(0.4)).frame(width: 300, height: 300).blur(radius: 90).offset(x: 130, y: 240)
                Circle().fill(Color.orange.opacity(0.22)).frame(width: 220, height: 220).blur(radius: 80).offset(x: 120, y: -60)
            }
            .ignoresSafeArea()
        }
        .preferredColorScheme(.dark)
    }

    @ViewBuilder
    private func button(for title: String) -> some View {
        let isOperator = ["÷", "×", "−", "+", "="].contains(title)
        Button {
            handle(title)
        } label: {
            Text(title)
                .font(.system(size: 28, weight: .medium))
                .foregroundColor(title == "AC" ? .red : .white)
                .frame(maxWidth: .infinity, maxHeight: 64)
                .glassEffect(
                    isOperator
                        ? .regular.tint(.orange.opacity(0.7)).interactive()
                        : .regular.interactive(),
                    in: RoundedRectangle(cornerRadius: 16)
                )
        }
    }

    private func handle(_ title: String) {
        switch title {
        case "AC": model.clear()
        case "±": model.toggleSign()
        case "%": model.percent()
        case "÷": model.inputOperator(.divide)
        case "×": model.inputOperator(.multiply)
        case "−": model.inputOperator(.subtract)
        case "+": model.inputOperator(.add)
        case "=": model.equals()
        default: model.inputDigit(title)
        }
    }
}

#Preview {
    CalculatorView()
}

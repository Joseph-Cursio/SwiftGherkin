import Gherkin
import Testing

/// What one of the small project's step definitions does, in the words a feature's table uses.
enum BasketAction: String, CaseIterable {
    case putNumber = "puts that many apples in the basket"
    case putTable = "puts the fruit in its table in the basket"
    case takeNumber = "takes that many out"
    case checkNumber = "checks that so many are there"
    case checkNumberWithMacro = "checks that so many are there, with #expect"
    case checkTable = "checks that the basket holds the fruit in its table"
    case keep = "keeps what it is given"
    case throwError = "throws an error of its own"

    /// An error that isn't a `StepFailure`, as code under test might throw.
    enum BasketError: Error {
        case handleBroke
    }

    /// Does it. `line` is the definition's, in the file that the features call MySteps.swift.
    func run(in basket: Basket, _ context: StepContext, line: Int) throws {
        switch self {
        case .putNumber:
            basket.fruit += Array(repeating: "apple", count: try Self.number(context))

        case .putTable:
            basket.fruit += try context.dataTable().singleColumn()

        case .takeNumber:
            basket.fruit.removeLast(min(try Self.number(context), basket.fruit.count))

        case .checkNumber:
            try expectEqual(basket.fruit.count, try Self.number(context), what: "The fruit in the basket")

        case .checkNumberWithMacro:
            let expected = try Self.number(context)
            #expect(basket.fruit.count == expected, sourceLocation: MySpecs.location("MySteps.swift", line: line))

        case .checkTable:
            try expectEqual(rows: basket.fruit.map { [$0] }, try context.dataTable().rows, what: "The basket")

        case .keep:
            basket.given.add(context)

        case .throwError:
            throw BasketError.handleBroke
        }
    }

    private static func number(_ context: StepContext) throws -> Int {
        guard case let .int(number)? = context.arguments.first else {
            throw StepFailure("\"\(context.step.text)\" needs an {int} in its phrase.")
        }
        return number
    }
}

/// The world of the small project that the features run: what is in a basket, and what its steps were given.
final class Basket {
    var fruit: [String] = []
    var given: GivenLog

    init(given: GivenLog) {
        self.given = given
    }
}

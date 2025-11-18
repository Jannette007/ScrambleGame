import Foundation

// ANSI Color Support
struct Color {
    static let reset  = "\u{001B}[0m"
    static let red    = "\u{001B}[31m"
    static let green  = "\u{001B}[32m"
    static let yellow = "\u{001B}[33m"
    static let blue   = "\u{001B}[34m"
}

// WordBank
class WordBank {
    private let originalWords: [String]
    private var words: [String]

    init(words: [String]) {
        self.originalWords = words
        self.words = words
    }

    func randomWord() -> String {
        return words.randomElement()!
    }

    func removeWord(_ word: String) {
        if let idx = words.firstIndex(of: word) {
            words.remove(at: idx)
        }
    }

    func reset() {
        words = originalWords
    }
}

// Round
struct Round {
    let correctWord: String
    let scrambledWord: String

    init(word: String) {
        self.correctWord = word
        self.scrambledWord = Round.scramble(word)
    }

    private static func scramble(_ word: String) -> String {
        var chars = Array(word)
        for _ in 0..<10 {
            chars.shuffle()
            if String(chars) != word { return String(chars) }
        }
        return String(chars)
    }
}

// Game
class Game {
    private var score = 0
    private var totalRounds = 3
    private var wordBank: WordBank!

    func start() {
        repeat {
            runCategorySelection()
            playGame()
        } while promptPlayAgain()

        print("\(Color.blue)Thanks for playing! Goodbye! 👋\(Color.reset)")
    }

    // Category Selection
    private func runCategorySelection() {
        let categories: [String: [String]] = [
            "Movies": ["rango", "nemo", "inception", "frozen", "avatar"],
            "Animals": ["tiger", "eagle", "shark", "panda", "giraffe"],
            "Foods": ["macaroni", "burger", "sushi", "taco", "mushroom"],
            "Countries": ["canada", "brazil", "mexico", "germany", "japan"]
        ]

        print("\n\(Color.blue)Choose a category:\(Color.reset)")

        let names = Array(categories.keys)
        for (i, name) in names.enumerated() {
            print("\(i+1). \(name)")
        }

        var choiceIndex: Int?

        while choiceIndex == nil {
            print("Enter number: ", terminator: "")
            if let input = readLine(), let num = Int(input), num >= 1, num <= names.count {
                choiceIndex = num - 1
            } else {
                print("\(Color.red)Invalid input. Try again.\(Color.reset)")
            }
        }

        let selectedCategory = names[choiceIndex!]
        print("\nSelected: \(Color.yellow)\(selectedCategory)\(Color.reset)\n")

        let words = categories[selectedCategory]!
        self.wordBank = WordBank(words: words)
    }

    // Game Logic
    private func playGame() {
        score = 0
        wordBank.reset()

        print("\(Color.blue)===================================\(Color.reset)")
        print("\(Color.blue)        Scramble Time!!!         \(Color.reset)")
        print("\(Color.blue)===================================\(Color.reset)\n")

        for roundNumber in 1...totalRounds {
            let word = wordBank.randomWord()
            let round = Round(word: word)

            print("Round \(roundNumber) of \(totalRounds)")
            print("Unscramble: \(Color.yellow)\(round.scrambledWord)\(Color.reset)")

            let wasCorrect = playRound(round)

            if wasCorrect {
                wordBank.removeWord(word)
            }

            print("-----------------------------------\n")
        }

        print("\(Color.blue)Game Over! Final Score: \(score)/\(totalRounds)\n\(Color.reset)")
    }

    private func playRound(_ round: Round) -> Bool {
        // FIRST ATTEMPT
        let guess1 = prompt("Your guess: ").lowercased()
        if guess1 == round.correctWord.lowercased() {
            print("\(Color.green)✅ Correct!\(Color.reset)")
            score += 1
            return true
        }

        // SECOND ATTEMPT
        print("\(Color.yellow)Try again!\(Color.reset)")
        let guess2 = prompt("Second chance: ").lowercased()

        if guess2 == round.correctWord.lowercased() {
            print("\(Color.green)✅ Correct on the second try!\(Color.reset)")
            score += 1
            return true
        }

        print("\(Color.red)❌ Wrong! The word was: \(round.correctWord)\(Color.reset)")
        return false
    }

    // MARK: Input Helpers
    private func prompt(_ message: String) -> String {
        while true {
            print(message, terminator: "")
            if let input = readLine(),
               !input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                return input.trimmingCharacters(in: .whitespacesAndNewlines)
            }
            print("\(Color.red)Input cannot be empty.\(Color.reset)")
        }
    }

    private func promptPlayAgain() -> Bool {
        while true {
            print("Play again? (y/n): ", terminator: "")
            if let input = readLine()?.lowercased() {
                if input == "y" { return true }
                if input == "n" { return false }
            }
            print("Enter 'y' or 'n'.")
        }
    }
}

// MARK: - Start Game
let game = Game()
game.start()

public import Foundation
import Synchronization

#if canImport(SwiftSyntax509)
    @_spi(Internals) public import SnapshotTesting
    import SwiftParser
    public import SwiftSyntax
    import SwiftSyntaxBuilder
    // swift-linter:disable:next xctest import
    // REASON: Point-Free's API takes XCTest's types (XCTAttachment, XCTestCase, XCTWaiter); the fork keeps that API.
    import XCTest

    public func assertInlineSnapshot<Value>(
        of value: @autoclosure () throws -> Value?,
        as snapshotting: Snapshotting<Value, String>,
        message: @autoclosure () -> String = "",
        record: SnapshotTestingConfiguration.Record? = nil,
        timeout: TimeInterval = 5,
        syntaxDescriptor: InlineSnapshotSyntaxDescriptor = InlineSnapshotSyntaxDescriptor(),
        matches expected: (() -> String)? = nil,
        fileID: StaticString = #fileID,
        file filePath: StaticString = #filePath,
        function: StaticString = #function,
        line: UInt = #line,
        column: UInt = #column
    ) {
        let record = record ?? SnapshotTestingConfiguration.current?.record ?? _record
        withSnapshotTesting(record: record) {
            let _: Void = installTestObserver
            do throws(any Swift.Error) {
                var actual: String?
                let expectation = XCTestExpectation()
                if let value = try value() {
                    snapshotting.snapshot(value).run {
                        actual = $0
                        expectation.fulfill()
                    }
                    switch XCTWaiter.wait(for: [expectation], timeout: timeout) {
                    case .completed:
                        break

                    case .timedOut:
                        recordIssue(
                            """
                            Exceeded timeout of \(timeout) seconds waiting for snapshot.

                            This can happen when an asynchronously loaded value (like a network response) has not \
                            loaded. If a timeout is unavoidable, consider setting the "timeout" parameter of
                            "assertInlineSnapshot" to a higher value.
                            """,
                            fileID: fileID,
                            filePath: filePath,
                            line: line,
                            column: column
                        )
                        return

                    case .incorrectOrder, .interrupted, .invertedFulfillment:
                        recordIssue(
                            "Couldn't snapshot value",
                            fileID: fileID,
                            filePath: filePath,
                            line: line,
                            column: column
                        )
                        return

                    @unknown default:
                        recordIssue(
                            "Couldn't snapshot value",
                            fileID: fileID,
                            filePath: filePath,
                            line: line,
                            column: column
                        )
                        return
                    }
                }
                let expected = expected?()
                func recordSnapshot() {
                    let labels = syntaxDescriptor.deprecatedTrailingClosureLabels
                    let label = syntaxDescriptor.trailingClosureLabel
                    let offset = syntaxDescriptor.trailingClosureOffset
                    inlineSnapshotState.withLock { [actual] in
                        $0[File(path: filePath), default: []].append(
                            InlineSnapshot(
                                expected: expected,
                                actual: actual,
                                wasRecording: record == .all || record == .failed,
                                syntaxDescriptor: InlineSnapshotSyntaxDescriptor(
                                    deprecatedTrailingClosureLabels: labels,
                                    trailingClosureLabel: label,
                                    trailingClosureOffset: offset
                                ),
                                function: "\(function)",
                                line: line,
                                column: column
                            )
                        )
                    }
                }
                guard
                    record != .all,
                    (record != .missing && record != .failed) || expected != nil
                else {
                    recordSnapshot()

                    var failure: String =
                        if syntaxDescriptor.trailingClosureLabel
                            == InlineSnapshotSyntaxDescriptor.defaultTrailingClosureLabel
                        {
                            "Automatically recorded a new snapshot."
                        } else {
                            """
                            Automatically recorded a new snapshot for "\(syntaxDescriptor.trailingClosureLabel)".
                            """
                        }
                    if let difference = snapshotting.diffing.diffV2(expected ?? "", actual ?? "")?.0 {
                        failure += " Difference: …\n\n\(difference.indenting(by: 2))"
                    }
                    recordIssue(
                        """
                        \(failure)

                        Re-run "\(function)" to assert against the newly-recorded snapshot.
                        """,
                        fileID: fileID,
                        filePath: filePath,
                        line: line,
                        column: column
                    )
                    return
                }

                guard let expected
                else {
                    var failure = "No expected value to assert against."
                    if let actual {
                        failure += " Actual: …\n\n\(actual.indenting(by: 2))"
                    }
                    recordIssue(
                        failure,
                        fileID: fileID,
                        filePath: filePath,
                        line: line,
                        column: column
                    )
                    return
                }
                guard
                    let difference = snapshotting.diffing.diffV2(expected, actual ?? "")?.0
                else { return }

                let message = message()
                var failureMessage = """
                    \(message.isEmpty ? "Snapshot did not match. Difference: …" : message)

                    \(difference.indenting(by: 2))
                    """

                if record == .failed {
                    recordSnapshot()
                    failureMessage += "\n\nA new snapshot was automatically recorded."
                }

                syntaxDescriptor.fail(
                    failureMessage,
                    fileID: fileID,
                    file: filePath,
                    line: line,
                    column: column
                )
            } catch {
                recordIssue(
                    "Threw error: \(error)",
                    fileID: fileID,
                    filePath: filePath,
                    line: line,
                    column: column
                )
            }
        }
    }
#endif

public struct InlineSnapshotSyntaxDescriptor: Hashable {
    public var deprecatedTrailingClosureLabels: [String]

    public var trailingClosureLabel: String

    public var trailingClosureOffset: Int

    public init(
        deprecatedTrailingClosureLabels: [String] = [],
        trailingClosureLabel: String = Self.defaultTrailingClosureLabel,
        trailingClosureOffset: Int = 0
    ) {
        self.deprecatedTrailingClosureLabels = deprecatedTrailingClosureLabels
        self.trailingClosureLabel = trailingClosureLabel
        self.trailingClosureOffset = trailingClosureOffset
    }
}

extension InlineSnapshotSyntaxDescriptor {
    #if canImport(SwiftSyntax509)
        public func fail(
            _ message: @autoclosure () -> String = "",
            fileID: StaticString,
            file filePath: StaticString,
            line: UInt,
            column: UInt
        ) {
            var trailingClosureLine: Int?
            do {
                let loaded = try testSource(file: File(path: filePath))
                let visitor = SnapshotVisitor(
                    functionCallLine: Int(line),
                    functionCallColumn: Int(column),
                    sourceLocationConverter: loaded.sourceLocationConverter,
                    syntaxDescriptor: self
                )
                visitor.walk(loaded.sourceFile)
                trailingClosureLine = visitor.trailingClosureLine
            } catch {}
            recordIssue(
                message(),
                fileID: fileID,
                filePath: filePath,
                line: trailingClosureLine.map(UInt.init) ?? line,
                column: column
            )
        }
        fileprivate func contains(_ label: String) -> Bool {
            self.trailingClosureLabel == label || self.deprecatedTrailingClosureLabels.contains(label)
        }
    #endif
}

#if canImport(SwiftSyntax509)
    private let installTestObserver: Void = {
        atexit {
            writeInlineSnapshots()
        }
    }()

    @_spi(Internals)
    public var inlineSnapshotState: LockIsolated<[File: [InlineSnapshot]]> {
        get { recordedInlineSnapshots.withLock { $0 } }
        set { recordedInlineSnapshots.withLock { $0 = newValue } }
    }

    // SAFETY: parallel tests record their inline snapshots synchronously, from any thread.
    private let recordedInlineSnapshots = Mutex(LockIsolated<[File: [InlineSnapshot]]>([:]))

    private struct TestSource: Sendable {
        let source: String
        let sourceFile: SourceFileSyntax
        let sourceLocationConverter: SourceLocationConverter
    }

    private func testSource(file: File) throws -> TestSource {
        let filePath = "\(file.path)"
        guard let testSource = testSourceCache.withLock({ $0[filePath] })
        else {
            let source = try String(contentsOfFile: filePath, encoding: .utf8)
            let sourceFile = Parser.parse(source: source)
            let sourceLocationConverter = SourceLocationConverter(fileName: filePath, tree: sourceFile)
            let testSource = TestSource(
                source: source,
                sourceFile: sourceFile,
                sourceLocationConverter: sourceLocationConverter
            )
            testSourceCache.withLock { $0[filePath] = testSource }
            return testSource
        }
        return testSource
    }

    // SAFETY: parallel tests read and fill the cache synchronously, from any thread.
    private let testSourceCache = Mutex<[String: TestSource]>([:])

    private func writeInlineSnapshots() {
        inlineSnapshotState.withLock { inlineSnapshotState in
            defer { inlineSnapshotState.removeAll() }
            for (file, snapshots) in inlineSnapshotState {
                let line = snapshots.first?.line ?? 1
                let loaded: TestSource
                do {
                    loaded = try testSource(file: file)
                } catch {
                    snapshotNotLoaded(file: file.path, line: line)
                }
                let snapshotRewriter = SnapshotRewriter(
                    file: file,
                    snapshots: snapshots.sorted {
                        $0.line != $1.line
                            ? $0.line < $1.line
                            : $0.syntaxDescriptor.trailingClosureOffset < $1.syntaxDescriptor.trailingClosureOffset
                    },
                    sourceLocationConverter: loaded.sourceLocationConverter
                )
                let updatedSource = snapshotRewriter.visit(loaded.sourceFile).description
                do throws(any Swift.Error) {
                    if loaded.source != updatedSource {
                        try updatedSource.write(toFile: "\(file.path)", atomically: true, encoding: .utf8)
                    }
                } catch {
                    snapshotNotWritten(error, file: file.path, line: line)
                }
            }
        }
    }

    private final class SnapshotRewriter: SyntaxRewriter {
        let file: File
        var function: String?
        let indent: String
        let line: UInt?
        var newRecordings: [(snapshot: InlineSnapshot, line: UInt)] = []
        var snapshots: [InlineSnapshot]
        let sourceLocationConverter: SourceLocationConverter
        let wasRecording: Bool

        init(
            file: File,
            snapshots: [InlineSnapshot],
            sourceLocationConverter: SourceLocationConverter
        ) {
            self.file = file
            self.line = snapshots.first?.line
            self.wasRecording = snapshots.first?.wasRecording ?? false
            self.indent = String(
                sourceLocationConverter.sourceLines
                    .first { $0.first?.isWhitespace == true && $0.contains { !$0.isWhitespace } }?
                    .prefix { $0.isWhitespace }
                    ?? "    "
            )
            self.snapshots = snapshots
            self.sourceLocationConverter = sourceLocationConverter
        }

        override func visit(_ functionCallExpr: FunctionCallExprSyntax) -> ExprSyntax {
            let location = functionCallExpr.calledExpression
                .endLocation(converter: self.sourceLocationConverter, afterTrailingTrivia: true)
            let snapshots = self.snapshots.prefix { snapshot in
                Int(snapshot.line) == location.line && Int(snapshot.column) == location.column
            }

            guard !snapshots.isEmpty
            else { return super.visit(functionCallExpr) }

            defer { self.snapshots.removeFirst(snapshots.count) }

            var functionCallExpr = functionCallExpr
            for snapshot in snapshots {
                guard snapshot.expected != snapshot.actual else { continue }

                self.function =
                    self.function
                    ?? functionCallExpr.calledExpression.as(DeclReferenceExprSyntax.self)?.baseName.text

                let leadingTrivia = String(
                    self.sourceLocationConverter.sourceLines[Int(snapshot.line) - 1]
                        .prefix(while: { $0 == " " || $0 == "\t" })
                )
                let delimiter = String(
                    repeating: "#",
                    count: (snapshot.actual ?? "").hashCount(isMultiline: true)
                )
                let leadingIndent = leadingTrivia + self.indent
                let snapshotLabel = TokenSyntax(
                    stringLiteral: snapshot.syntaxDescriptor.trailingClosureLabel
                )
                let snapshotClosure = snapshot.actual.map { actual in
                    ClosureExprSyntax(
                        leftBrace: .leftBraceToken(trailingTrivia: .newline),
                        statements: CodeBlockItemListSyntax {
                            StringLiteralExprSyntax(
                                leadingTrivia: Trivia(stringLiteral: leadingIndent),
                                openingPounds: .rawStringPoundDelimiter(delimiter),
                                openingQuote: .multilineStringQuoteToken(trailingTrivia: .newline),
                                segments: [
                                    .stringSegment(
                                        StringSegmentSyntax(
                                            content: .stringSegment(
                                                actual
                                                    .replacingOccurrences(of: "\r", with: #"\\#(delimiter)r"#)
                                                    .indenting(with: leadingIndent)
                                            )
                                        )
                                    )
                                ],
                                closingQuote: .multilineStringQuoteToken(
                                    leadingTrivia: .newline + Trivia(stringLiteral: leadingIndent)
                                ),
                                closingPounds: .rawStringPoundDelimiter(delimiter)
                            )
                        },
                        rightBrace: .rightBraceToken(
                            leadingTrivia: .newline + Trivia(stringLiteral: leadingTrivia)
                        )
                    )
                }

                let arguments = functionCallExpr.arguments
                let firstTrailingClosureOffset =
                    arguments
                    .enumerated()
                    .reversed()
                    .prefix(while: { $0.element.expression.is(ClosureExprSyntax.self) })
                    .last?
                    .offset
                    ?? arguments.count

                let trailingClosureOffset =
                    firstTrailingClosureOffset
                    + snapshot.syntaxDescriptor.trailingClosureOffset

                let centeredTrailingClosureOffset = trailingClosureOffset - arguments.count

                switch centeredTrailingClosureOffset {
                case ..<0:
                    let index = arguments.index(arguments.startIndex, offsetBy: trailingClosureOffset)
                    if let snapshotClosure {
                        functionCallExpr.arguments[index].label = snapshotLabel
                        functionCallExpr.arguments[index].expression = ExprSyntax(snapshotClosure)
                    } else {
                        functionCallExpr.arguments.remove(at: index)
                    }

                case 0:
                    if snapshot.wasRecording || functionCallExpr.trailingClosure == nil {
                        functionCallExpr.rightParen?.trailingTrivia = .space
                        let trailingClosureTrivia = functionCallExpr.trailingClosure?.trailingTrivia
                        if let snapshotClosure {
                            functionCallExpr.trailingClosure =
                                if let trailingClosureTrivia, trailingClosureTrivia.count > 0 {
                                    snapshotClosure.with(
                                        \.trailingTrivia,
                                        snapshotClosure.trailingTrivia + trailingClosureTrivia
                                    )
                                } else {
                                    snapshotClosure
                                }
                        } else if !functionCallExpr.additionalTrailingClosures.isEmpty {
                            let additionalTrailingClosure = functionCallExpr.additionalTrailingClosures.remove(
                                at: functionCallExpr.additionalTrailingClosures.startIndex
                            )
                            functionCallExpr.trailingClosure =
                                if let trailingClosureTrivia, trailingClosureTrivia.count > 0 {
                                    additionalTrailingClosure.closure.with(
                                        \.trailingTrivia,
                                        additionalTrailingClosure.closure.trailingTrivia + trailingClosureTrivia
                                    )
                                } else {
                                    additionalTrailingClosure.closure
                                }
                        } else {
                            functionCallExpr.rightParen?.trailingTrivia = ""
                            functionCallExpr.trailingClosure = nil
                        }
                    } else {
                        noTrailingClosureCandidate()
                    }

                case 1...:
                    var newElement: MultipleTrailingClosureElementSyntax? {
                        snapshotClosure.map { snapshotClosure in
                            MultipleTrailingClosureElementSyntax(
                                label: snapshotLabel,
                                closure: snapshotClosure.with(
                                    \.leadingTrivia,
                                    snapshotClosure.leadingTrivia + .space
                                )
                            )
                        }
                    }

                    if !functionCallExpr.additionalTrailingClosures.isEmpty,
                        let endIndex = functionCallExpr.additionalTrailingClosures.index(
                            functionCallExpr.additionalTrailingClosures.endIndex,
                            offsetBy: -1,
                            limitedBy: functionCallExpr.additionalTrailingClosures.startIndex
                        ),
                        let index = functionCallExpr.additionalTrailingClosures.index(
                            functionCallExpr.additionalTrailingClosures.startIndex,
                            offsetBy: centeredTrailingClosureOffset - 1,
                            limitedBy: endIndex
                        )
                    {
                        if snapshot.syntaxDescriptor.contains(
                            functionCallExpr.additionalTrailingClosures[index].label.text
                        ) {
                            if snapshot.wasRecording {
                                if let snapshotClosure {
                                    functionCallExpr.additionalTrailingClosures[index].label = snapshotLabel
                                    let trailingTrivia = functionCallExpr.additionalTrailingClosures[index].closure
                                        .trailingTrivia
                                    functionCallExpr.additionalTrailingClosures[index].closure =
                                        if trailingTrivia.count > 0 {
                                            snapshotClosure.with(
                                                \.trailingTrivia,
                                                snapshotClosure.trailingTrivia + trailingTrivia
                                            )
                                        } else {
                                            snapshotClosure
                                        }
                                } else {
                                    functionCallExpr.additionalTrailingClosures.remove(at: index)
                                }
                            }
                        } else if let newElement,
                            snapshot.wasRecording || index == functionCallExpr.additionalTrailingClosures.endIndex
                        {
                            functionCallExpr.additionalTrailingClosures.insert(
                                newElement.with(\.trailingTrivia, .space),
                                at: index
                            )
                        }
                    } else if centeredTrailingClosureOffset >= 1, let newElement {
                        if let index = functionCallExpr.additionalTrailingClosures.index(
                            functionCallExpr.additionalTrailingClosures.endIndex,
                            offsetBy: -1,
                            limitedBy: functionCallExpr.additionalTrailingClosures.startIndex
                        ) {
                            functionCallExpr.additionalTrailingClosures[index].trailingTrivia = .space
                        } else {
                            functionCallExpr.trailingClosure?.trailingTrivia = .space
                        }
                        functionCallExpr.additionalTrailingClosures.append(newElement)
                    } else {
                        noClosureToAppend()
                    }

                default:
                    argumentNotReplaceable()
                }
            }

            if functionCallExpr.arguments.isEmpty,
                functionCallExpr.trailingClosure != nil,
                functionCallExpr.leftParen != nil,
                functionCallExpr.rightParen != nil
            {
                functionCallExpr.leftParen = nil
                functionCallExpr.rightParen = nil
                functionCallExpr.calledExpression.trailingTrivia = .space
            }

            return ExprSyntax(functionCallExpr)
        }
    }

    private final class SnapshotVisitor: SyntaxVisitor {
        let functionCallColumn: Int
        let functionCallLine: Int
        let sourceLocationConverter: SourceLocationConverter
        let syntaxDescriptor: InlineSnapshotSyntaxDescriptor
        var trailingClosureLine: Int?

        init(
            functionCallLine: Int,
            functionCallColumn: Int,
            sourceLocationConverter: SourceLocationConverter,
            syntaxDescriptor: InlineSnapshotSyntaxDescriptor
        ) {
            self.functionCallColumn = functionCallColumn
            self.functionCallLine = functionCallLine
            self.sourceLocationConverter = sourceLocationConverter
            self.syntaxDescriptor = syntaxDescriptor
            super.init(viewMode: .all)
        }

        override func visit(_ functionCallExpr: FunctionCallExprSyntax) -> SyntaxVisitorContinueKind {
            let location = functionCallExpr.calledExpression
                .endLocation(converter: self.sourceLocationConverter, afterTrailingTrivia: true)
            guard
                self.functionCallLine == location.line,
                self.functionCallColumn == location.column
            else { return .visitChildren }

            let arguments = functionCallExpr.arguments
            let firstTrailingClosureOffset =
                arguments
                .enumerated()
                .reversed()
                .prefix(while: { $0.element.expression.is(ClosureExprSyntax.self) })
                .last?
                .offset
                ?? arguments.count

            let trailingClosureOffset =
                firstTrailingClosureOffset
                + self.syntaxDescriptor.trailingClosureOffset

            let centeredTrailingClosureOffset = trailingClosureOffset - arguments.count

            switch centeredTrailingClosureOffset {
            case ..<0:
                let index = arguments.index(arguments.startIndex, offsetBy: trailingClosureOffset)
                self.trailingClosureLine =
                    arguments[index]
                    .startLocation(converter: self.sourceLocationConverter)
                    .line

            case 0:
                self.trailingClosureLine = functionCallExpr.trailingClosure.map {
                    $0
                        .startLocation(converter: self.sourceLocationConverter)
                        .line
                }

            case 1...:
                let index = functionCallExpr.additionalTrailingClosures.index(
                    functionCallExpr.additionalTrailingClosures.startIndex,
                    offsetBy: centeredTrailingClosureOffset - 1
                )
                if centeredTrailingClosureOffset - 1 < functionCallExpr.additionalTrailingClosures.count {
                    self.trailingClosureLine =
                        functionCallExpr.additionalTrailingClosures[index]
                        .startLocation(converter: self.sourceLocationConverter)
                        .line
                }

            default:
                break
            }
            return .skipChildren
        }
    }

    extension String {
        fileprivate func indenting(by count: Int) -> String {
            self.indenting(with: String(repeating: " ", count: count))
        }

        fileprivate func indenting(with prefix: String) -> String {
            guard !prefix.isEmpty else { return self }
            return self.replacingOccurrences(
                of: #"([^\n]+)"#,
                with: "\(prefix)$1",
                options: .regularExpression
            )
        }

        fileprivate func hashCount(isMultiline: Bool) -> Int {
            let (quote, offset) = isMultiline ? ("\"\"\"", 2) : ("\"", 0)
            var substring = self[...]
            var hashCount = self.contains(#"\"#) ? 1 : 0
            let pattern = "(\(quote)[#]*)"
            while let range = substring.range(of: pattern, options: .regularExpression) {
                let count = substring.distance(from: range.lowerBound, to: range.upperBound) - offset
                hashCount = max(count, hashCount)
                substring = substring[range.upperBound...]
            }
            return hashCount
        }
    }

    extension File {
        public static func == (lhs: Self, rhs: Self) -> Bool {
            "\(lhs.path)" == "\(rhs.path)"
        }
        public func hash(into hasher: inout Hasher) {
            hasher.combine("\(self.path)")
        }
    }
#endif

extension InlineSnapshotSyntaxDescriptor {
    public static let defaultTrailingClosureLabel = "matches"
}

private func snapshotNotLoaded(file: StaticString, line: UInt) -> Never {
    fatalError("Couldn't load snapshot from disk", file: file, line: line)
}

private func snapshotNotWritten(_ error: any Swift.Error, file: StaticString, line: UInt) -> Never {
    fatalError("Threw error: \(error)", file: file, line: line)
}

private func noTrailingClosureCandidate(
    file: StaticString = #file,
    line: UInt = #line
) -> Never {
    fatalError("No closure can take the trailing place", file: file, line: line)
}

private func noClosureToAppend(
    file: StaticString = #file,
    line: UInt = #line
) -> Never {
    fatalError("No closure to append", file: file, line: line)
}

private func argumentNotReplaceable(
    file: StaticString = #file,
    line: UInt = #line
) -> Never {
    fatalError("The argument is not a kind a closure replaces", file: file, line: line)
}

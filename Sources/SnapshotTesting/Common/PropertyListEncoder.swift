public import Foundation

extension DecodingError {
    internal static func _typeMismatch(
        at path: [any CodingKey],
        expectation: Any.Type,
        reality: Any
    )
        -> DecodingError
    {
        let description = "Expected to decode \(expectation) but found \(type(of: reality)) instead."
        return .typeMismatch(expectation, Context(codingPath: path, debugDescription: description))
    }
}

let kCFBooleanTrue = NSNumber(value: true)
let kCFBooleanFalse = NSNumber(value: false)
let _plistNull = "$null"
var _plistNullNSString: NSString { NSString(string: _plistNull) }

open class PropertyListEncoder {
    open var outputFormat: PropertyListSerialization.PropertyListFormat = .binary

    open var userInfo: [CodingUserInfoKey: Any] = [:]

    public init() {}

    open func encode<Value: Encodable>(_ value: Value) throws -> Data {
        let topLevel = try encodeToTopLevelContainer(value)
        if topLevel is NSNumber {
            throw EncodingError.invalidValue(
                value,
                EncodingError.Context(
                    codingPath: [],
                    debugDescription: "Top-level \(Value.self) encoded as number property list fragment."
                )
            )
        } else if topLevel is NSString {
            throw EncodingError.invalidValue(
                value,
                EncodingError.Context(
                    codingPath: [],
                    debugDescription: "Top-level \(Value.self) encoded as string property list fragment."
                )
            )
        } else if topLevel is NSDate {
            throw EncodingError.invalidValue(
                value,
                EncodingError.Context(
                    codingPath: [],
                    debugDescription: "Top-level \(Value.self) encoded as date property list fragment."
                )
            )
        }

        do throws(any Swift.Error) {
            return try PropertyListSerialization.data(
                fromPropertyList: topLevel,
                format: self.outputFormat,
                options: 0
            )
        } catch {
            throw EncodingError.invalidValue(
                value,
                EncodingError.Context(
                    codingPath: [],
                    debugDescription: "Unable to encode the given top-level value as a property list",
                    underlyingError: error
                )
            )
        }
    }
}

extension PropertyListEncoder {
    fileprivate var options: _Options {
        return _Options(outputFormat: outputFormat, userInfo: userInfo)
    }

    internal func encodeToTopLevelContainer<Value: Encodable>(_ value: Value) throws -> Any {
        let encoder = _PlistEncoder(options: self.options)
        guard let topLevel = try encoder.box_(value) else {
            throw EncodingError.invalidValue(
                value,
                EncodingError.Context(
                    codingPath: [],
                    debugDescription: "Top-level \(Value.self) did not encode any values."
                )
            )
        }

        return topLevel
    }
}

extension PropertyListEncoder {
    fileprivate struct _Options {
        let outputFormat: PropertyListSerialization.PropertyListFormat
        let userInfo: [CodingUserInfoKey: Any]
    }
}

private class _PlistEncoder: Encoder {
    fileprivate var storage: _PlistEncodingStorage

    fileprivate let options: PropertyListEncoder._Options

    public fileprivate(set) var codingPath: [any CodingKey]

    fileprivate init(options: PropertyListEncoder._Options, codingPath: [any CodingKey] = []) {
        self.options = options
        self.storage = _PlistEncodingStorage()
        self.codingPath = codingPath
    }

    fileprivate var canEncodeNewValue: Bool {
        return self.storage.count == self.codingPath.count
    }
}

extension _PlistEncoder {
    public var userInfo: [CodingUserInfoKey: Any] {
        return self.options.userInfo
    }

    public func container<Key>(keyedBy: Key.Type) -> KeyedEncodingContainer<Key> {
        let topContainer: NSMutableDictionary
        if self.canEncodeNewValue {
            topContainer = self.storage.pushKeyedContainer()
        } else {
            guard let container = self.storage.containers.last as? NSMutableDictionary else {
                preconditionFailure(
                    "Attempt to push new keyed encoding container when already previously encoded at this path."
                )
            }

            topContainer = container
        }

        let container = _PlistKeyedEncodingContainer<Key>(
            referencing: self,
            codingPath: self.codingPath,
            wrapping: topContainer
        )
        return KeyedEncodingContainer(container)
    }

    public func unkeyedContainer() -> any UnkeyedEncodingContainer {
        let topContainer: NSMutableArray
        if self.canEncodeNewValue {
            topContainer = self.storage.pushUnkeyedContainer()
        } else {
            guard let container = self.storage.containers.last as? NSMutableArray else {
                preconditionFailure(
                    "Attempt to push new unkeyed encoding container when already previously encoded at this path."
                )
            }

            topContainer = container
        }

        return _PlistUnkeyedEncodingContainer(
            referencing: self,
            codingPath: self.codingPath,
            wrapping: topContainer
        )
    }

    public func singleValueContainer() -> any SingleValueEncodingContainer {
        return self
    }
}

private struct _PlistEncodingStorage {

    fileprivate private(set) var containers: [NSObject] = []
}

private struct _PlistKeyedEncodingContainer<K: CodingKey>: KeyedEncodingContainerProtocol {

    private let encoder: _PlistEncoder

    private let container: NSMutableDictionary

    public private(set) var codingPath: [any CodingKey]

    fileprivate init(
        referencing encoder: _PlistEncoder,
        codingPath: [any CodingKey],
        wrapping container: NSMutableDictionary
    ) {
        self.encoder = encoder
        self.codingPath = codingPath
        self.container = container
    }
}

private struct _PlistUnkeyedEncodingContainer: UnkeyedEncodingContainer {

    private let encoder: _PlistEncoder

    private let container: NSMutableArray

    public private(set) var codingPath: [any CodingKey]

    fileprivate init(
        referencing encoder: _PlistEncoder,
        codingPath: [any CodingKey],
        wrapping container: NSMutableArray
    ) {
        self.encoder = encoder
        self.codingPath = codingPath
        self.container = container
    }
}

extension _PlistEncoder: SingleValueEncodingContainer {

    private func assertCanEncodeNewValue() {
        precondition(
            self.canEncodeNewValue,
            "Attempt to encode value through single value container when previously value already encoded."
        )
    }

    public func encodeNil() throws {
        assertCanEncodeNewValue()
        self.storage.push(container: _plistNullNSString)
    }

    public func encode(_ value: Bool) throws {
        assertCanEncodeNewValue()
        self.storage.push(container: self.box(value))
    }

    public func encode(_ value: Int) throws {
        assertCanEncodeNewValue()
        self.storage.push(container: self.box(value))
    }

    public func encode(_ value: Int8) throws {
        assertCanEncodeNewValue()
        self.storage.push(container: self.box(value))
    }

    public func encode(_ value: Int16) throws {
        assertCanEncodeNewValue()
        self.storage.push(container: self.box(value))
    }

    public func encode(_ value: Int32) throws {
        assertCanEncodeNewValue()
        self.storage.push(container: self.box(value))
    }

    public func encode(_ value: Int64) throws {
        assertCanEncodeNewValue()
        self.storage.push(container: self.box(value))
    }

    public func encode(_ value: UInt) throws {
        assertCanEncodeNewValue()
        self.storage.push(container: self.box(value))
    }

    public func encode(_ value: UInt8) throws {
        assertCanEncodeNewValue()
        self.storage.push(container: self.box(value))
    }

    public func encode(_ value: UInt16) throws {
        assertCanEncodeNewValue()
        self.storage.push(container: self.box(value))
    }

    public func encode(_ value: UInt32) throws {
        assertCanEncodeNewValue()
        self.storage.push(container: self.box(value))
    }

    public func encode(_ value: UInt64) throws {
        assertCanEncodeNewValue()
        self.storage.push(container: self.box(value))
    }

    public func encode(_ value: String) throws {
        assertCanEncodeNewValue()
        self.storage.push(container: self.box(value))
    }

    public func encode(_ value: Float) throws {
        assertCanEncodeNewValue()
        self.storage.push(container: self.box(value))
    }

    public func encode(_ value: Double) throws {
        assertCanEncodeNewValue()
        self.storage.push(container: self.box(value))
    }

    public func encode<T: Encodable>(_ value: T) throws {
        assertCanEncodeNewValue()
        try self.storage.push(container: self.box(value))
    }
}

extension _PlistEncoder {

    fileprivate func box(_ value: Bool) -> NSObject { return NSNumber(value: value) }
    fileprivate func box(_ value: Int) -> NSObject { return NSNumber(value: value) }
    fileprivate func box(_ value: Int8) -> NSObject { return NSNumber(value: value) }
    fileprivate func box(_ value: Int16) -> NSObject { return NSNumber(value: value) }
    fileprivate func box(_ value: Int32) -> NSObject { return NSNumber(value: value) }
    fileprivate func box(_ value: Int64) -> NSObject { return NSNumber(value: value) }
    fileprivate func box(_ value: UInt) -> NSObject { return NSNumber(value: value) }
    fileprivate func box(_ value: UInt8) -> NSObject { return NSNumber(value: value) }
    fileprivate func box(_ value: UInt16) -> NSObject { return NSNumber(value: value) }
    fileprivate func box(_ value: UInt32) -> NSObject { return NSNumber(value: value) }
    fileprivate func box(_ value: UInt64) -> NSObject { return NSNumber(value: value) }
    fileprivate func box(_ value: Float) -> NSObject { return NSNumber(value: value) }
    fileprivate func box(_ value: Double) -> NSObject { return NSNumber(value: value) }
    fileprivate func box(_ value: String) -> NSObject { return NSString(string: value) }

    fileprivate func box<T: Encodable>(_ value: T) throws -> NSObject {
        return try self.box_(value) ?? NSDictionary()
    }

    fileprivate func box_<T: Encodable>(_ value: T) throws -> NSObject? {
        if T.self == Date.self || T.self == NSDate.self, let date = value as? NSDate {
            return date
        } else if T.self == Data.self || T.self == NSData.self, let data = value as? NSData {
            return data
        }

        let depth = self.storage.count
        do {
            try value.encode(to: self)
        } catch let error {
            if self.storage.count > depth {
                let _ = self.storage.popContainer()
            }

            throw error
        }

        guard self.storage.count > depth else {
            return nil
        }

        return self.storage.popContainer()
    }
}

private class _PlistReferencingEncoder: _PlistEncoder {

    private let encoder: _PlistEncoder

    private let reference: Reference

    fileprivate init(
        referencing encoder: _PlistEncoder,
        at index: Int,
        wrapping array: NSMutableArray
    ) {
        self.encoder = encoder
        self.reference = .array(array, index)
        super.init(options: encoder.options, codingPath: encoder.codingPath)

        self.codingPath.append(_PlistKey(index: index))
    }

    fileprivate init(
        referencing encoder: _PlistEncoder,
        at key: some CodingKey,
        wrapping dictionary: NSMutableDictionary
    ) {
        self.encoder = encoder
        self.reference = .dictionary(dictionary, key.stringValue)
        super.init(options: encoder.options, codingPath: encoder.codingPath)

        self.codingPath.append(key)
    }

    override fileprivate var canEncodeNewValue: Bool {
        return self.codingPath.count - self.encoder.codingPath.count == self.storage.count + 1
    }

    deinit {
        let value: Any
        switch self.storage.count {
        case 0: value = NSDictionary()
        case 1: value = self.storage.popContainer()
        default: multipleContainersOnStack()
        }

        switch self.reference {
        case .array(let array, let index):
            array.insert(value, at: index)

        case .dictionary(let dictionary, let key):
            dictionary[NSString(string: key)] = value
        }
    }
}

extension _PlistEncodingStorage {

    fileprivate var count: Int {
        return self.containers.count
    }

    fileprivate mutating func pushKeyedContainer() -> NSMutableDictionary {
        let dictionary = NSMutableDictionary()
        self.containers.append(dictionary)
        return dictionary
    }

    fileprivate mutating func pushUnkeyedContainer() -> NSMutableArray {
        let array = NSMutableArray()
        self.containers.append(array)
        return array
    }

    fileprivate mutating func push(container: __owned NSObject) {
        self.containers.append(container)
    }

    fileprivate mutating func popContainer() -> NSObject {
        precondition(!self.containers.isEmpty, "Empty container stack.")
        guard let container = self.containers.popLast() else { preconditionFailure("Empty container stack.") }
        return container
    }
}

extension _PlistKeyedEncodingContainer {
    typealias Key = K

    public mutating func encodeNil(forKey key: Key) throws {
        self.container[key.stringValue] = _plistNullNSString
    }
    public mutating func encode(_ value: Bool, forKey key: Key) throws {
        self.container[key.stringValue] = self.encoder.box(value)
    }
    public mutating func encode(_ value: Int, forKey key: Key) throws {
        self.container[key.stringValue] = self.encoder.box(value)
    }
    public mutating func encode(_ value: Int8, forKey key: Key) throws {
        self.container[key.stringValue] = self.encoder.box(value)
    }
    public mutating func encode(_ value: Int16, forKey key: Key) throws {
        self.container[key.stringValue] = self.encoder.box(value)
    }
    public mutating func encode(_ value: Int32, forKey key: Key) throws {
        self.container[key.stringValue] = self.encoder.box(value)
    }
    public mutating func encode(_ value: Int64, forKey key: Key) throws {
        self.container[key.stringValue] = self.encoder.box(value)
    }
    public mutating func encode(_ value: UInt, forKey key: Key) throws {
        self.container[key.stringValue] = self.encoder.box(value)
    }
    public mutating func encode(_ value: UInt8, forKey key: Key) throws {
        self.container[key.stringValue] = self.encoder.box(value)
    }
    public mutating func encode(_ value: UInt16, forKey key: Key) throws {
        self.container[key.stringValue] = self.encoder.box(value)
    }
    public mutating func encode(_ value: UInt32, forKey key: Key) throws {
        self.container[key.stringValue] = self.encoder.box(value)
    }
    public mutating func encode(_ value: UInt64, forKey key: Key) throws {
        self.container[key.stringValue] = self.encoder.box(value)
    }
    public mutating func encode(_ value: String, forKey key: Key) throws {
        self.container[key.stringValue] = self.encoder.box(value)
    }
    public mutating func encode(_ value: Float, forKey key: Key) throws {
        self.container[key.stringValue] = self.encoder.box(value)
    }
    public mutating func encode(_ value: Double, forKey key: Key) throws {
        self.container[key.stringValue] = self.encoder.box(value)
    }

    public mutating func encode<T: Encodable>(_ value: T, forKey key: Key) throws {
        self.encoder.codingPath.append(key)
        defer { self.encoder.codingPath.removeLast() }
        self.container[key.stringValue] = try self.encoder.box(value)
    }

    public mutating func nestedContainer<NestedKey>(
        keyedBy keyType: NestedKey.Type,
        forKey key: Key
    )
        -> KeyedEncodingContainer<NestedKey>
    {
        let dictionary = NSMutableDictionary()
        self.container[key.stringValue] = dictionary

        self.codingPath.append(key)
        defer { self.codingPath.removeLast() }

        let container = _PlistKeyedEncodingContainer<NestedKey>(
            referencing: self.encoder,
            codingPath: self.codingPath,
            wrapping: dictionary
        )
        return KeyedEncodingContainer(container)
    }

    public mutating func nestedUnkeyedContainer(forKey key: Key) -> any UnkeyedEncodingContainer {
        let array = NSMutableArray()
        self.container[key.stringValue] = array

        self.codingPath.append(key)
        defer { self.codingPath.removeLast() }
        return _PlistUnkeyedEncodingContainer(
            referencing: self.encoder,
            codingPath: self.codingPath,
            wrapping: array
        )
    }

    public mutating func superEncoder() -> any Encoder {
        return _PlistReferencingEncoder(
            referencing: self.encoder,
            at: _PlistKey.super,
            wrapping: self.container
        )
    }

    public mutating func superEncoder(forKey key: Key) -> any Encoder {
        return _PlistReferencingEncoder(referencing: self.encoder, at: key, wrapping: self.container)
    }
}

extension _PlistUnkeyedEncodingContainer {

    public var count: Int {
        return self.container.count
    }

    public mutating func encodeNil() throws { self.container.add(_plistNullNSString) }
    public mutating func encode(_ value: Bool) throws { self.container.add(self.encoder.box(value)) }
    public mutating func encode(_ value: Int) throws { self.container.add(self.encoder.box(value)) }
    public mutating func encode(_ value: Int8) throws { self.container.add(self.encoder.box(value)) }
    public mutating func encode(_ value: Int16) throws { self.container.add(self.encoder.box(value)) }
    public mutating func encode(_ value: Int32) throws { self.container.add(self.encoder.box(value)) }
    public mutating func encode(_ value: Int64) throws { self.container.add(self.encoder.box(value)) }
    public mutating func encode(_ value: UInt) throws { self.container.add(self.encoder.box(value)) }
    public mutating func encode(_ value: UInt8) throws { self.container.add(self.encoder.box(value)) }
    public mutating func encode(_ value: UInt16) throws {
        self.container.add(self.encoder.box(value))
    }
    public mutating func encode(_ value: UInt32) throws {
        self.container.add(self.encoder.box(value))
    }
    public mutating func encode(_ value: UInt64) throws {
        self.container.add(self.encoder.box(value))
    }
    public mutating func encode(_ value: Float) throws { self.container.add(self.encoder.box(value)) }
    public mutating func encode(_ value: Double) throws {
        self.container.add(self.encoder.box(value))
    }
    public mutating func encode(_ value: String) throws {
        self.container.add(self.encoder.box(value))
    }

    public mutating func encode<T: Encodable>(_ value: T) throws {
        self.encoder.codingPath.append(_PlistKey(index: self.count))
        defer { self.encoder.codingPath.removeLast() }
        self.container.add(try self.encoder.box(value))
    }

    public mutating func nestedContainer<NestedKey>(
        keyedBy keyType: NestedKey.Type
    )
        -> KeyedEncodingContainer<NestedKey>
    {
        self.codingPath.append(_PlistKey(index: self.count))
        defer { self.codingPath.removeLast() }

        let dictionary = NSMutableDictionary()
        self.container.add(dictionary)

        let container = _PlistKeyedEncodingContainer<NestedKey>(
            referencing: self.encoder,
            codingPath: self.codingPath,
            wrapping: dictionary
        )
        return KeyedEncodingContainer(container)
    }

    public mutating func nestedUnkeyedContainer() -> any UnkeyedEncodingContainer {
        self.codingPath.append(_PlistKey(index: self.count))
        defer { self.codingPath.removeLast() }

        let array = NSMutableArray()
        self.container.add(array)
        return _PlistUnkeyedEncodingContainer(
            referencing: self.encoder,
            codingPath: self.codingPath,
            wrapping: array
        )
    }

    public mutating func superEncoder() -> any Encoder {
        return _PlistReferencingEncoder(
            referencing: self.encoder,
            at: self.container.count,
            wrapping: self.container
        )
    }
}

extension _PlistReferencingEncoder {

    private enum Reference {
        case array(NSMutableArray, Int)

        case dictionary(NSMutableDictionary, String)
    }
}

private func multipleContainersOnStack(
    file: StaticString = #file,
    line: UInt = #line
) -> Never {
    fatalError("Referencing encoder deallocated with multiple containers on stack.", file: file, line: line)
}

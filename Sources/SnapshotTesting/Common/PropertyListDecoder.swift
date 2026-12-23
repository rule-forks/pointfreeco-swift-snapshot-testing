public import Foundation

open class PropertyListDecoder {
    open var userInfo: [CodingUserInfoKey: Any] = [:]

    public init() {}

    open func decode<T: Decodable>(_ type: T.Type, from data: Data) throws -> T {
        var format: PropertyListSerialization.PropertyListFormat = .binary
        return try decode(type, from: data, format: &format)
    }

    open func decode<T: Decodable>(
        _ type: T.Type,
        from data: Data,
        format: inout PropertyListSerialization.PropertyListFormat
    ) throws -> T {
        let topLevel: Any
        do throws(any Swift.Error) {
            topLevel = unsafe try PropertyListSerialization.propertyList(
                from: data,
                options: [],
                format: &format
            )
        } catch {
            throw DecodingError.dataCorrupted(
                DecodingError.Context(
                    codingPath: [],
                    debugDescription: "The given data was not a valid property list.",
                    underlyingError: error
                )
            )
        }

        return try decode(type, fromTopLevel: topLevel)
    }
}

extension PropertyListDecoder {
    fileprivate var options: _Options {
        return _Options(userInfo: userInfo)
    }

    internal func decode<T: Decodable>(_ type: T.Type, fromTopLevel container: Any) throws -> T {
        let decoder = _PlistDecoder(referencing: container, options: self.options)
        guard let value = try decoder.unbox(container, as: type) else {
            throw DecodingError.valueNotFound(
                type,
                DecodingError.Context(
                    codingPath: [],
                    debugDescription: "The given data did not contain a top-level value."
                )
            )
        }

        return value
    }
}

extension PropertyListDecoder {
    fileprivate struct _Options {
        let userInfo: [CodingUserInfoKey: Any]
    }
}

private class _PlistDecoder: Decoder {

    fileprivate var storage: _PlistDecodingStorage

    fileprivate let options: PropertyListDecoder._Options

    public fileprivate(set) var codingPath: [any CodingKey]

    fileprivate init(
        referencing container: Any,
        at codingPath: [any CodingKey] = [],
        options: PropertyListDecoder._Options
    ) {
        self.storage = _PlistDecodingStorage()
        self.storage.push(container: container)
        self.codingPath = codingPath
        self.options = options
    }
}

private struct _PlistDecodingStorage {

    fileprivate private(set) var containers: [Any] = []
}

private struct _PlistKeyedDecodingContainer<K: CodingKey>: KeyedDecodingContainerProtocol {

    private let decoder: _PlistDecoder

    private let container: [String: Any]

    public private(set) var codingPath: [any CodingKey]

    fileprivate init(referencing decoder: _PlistDecoder, wrapping container: [String: Any]) {
        self.decoder = decoder
        self.container = container
        self.codingPath = decoder.codingPath
    }
}

private struct _PlistUnkeyedDecodingContainer: UnkeyedDecodingContainer {

    private let decoder: _PlistDecoder

    private let container: [Any]

    public private(set) var codingPath: [any CodingKey]

    public private(set) var currentIndex: Int

    fileprivate init(referencing decoder: _PlistDecoder, wrapping container: [Any]) {
        self.decoder = decoder
        self.container = container
        self.codingPath = decoder.codingPath
        self.currentIndex = 0
    }
}

extension _PlistDecoder: SingleValueDecodingContainer {

    private func expectNonNull<T>(_ type: T.Type) throws(DecodingError) {
        guard !self.decodeNil() else {
            throw DecodingError.valueNotFound(
                type,
                DecodingError.Context(
                    codingPath: self.codingPath,
                    debugDescription: "Expected \(type) but found null value instead."
                )
            )
        }
    }

    public func decodeNil() -> Bool {
        guard let string = self.storage.topContainer as? String else {
            return false
        }

        return string == _plistNull
    }

    public func decode(_ type: Bool.Type) throws -> Bool {
        try expectNonNull(Bool.self)
        guard let value = try self.unbox(self.storage.topContainer, as: Bool.self) else {
            throw DecodingError.valueNotFound(
                Bool.self,
                DecodingError.Context(codingPath: self.codingPath, debugDescription: "Expected a value but found null instead.")
            )
        }
        return value
    }

    public func decode(_ type: Int.Type) throws -> Int {
        try expectNonNull(Int.self)
        guard let value = try self.unbox(self.storage.topContainer, as: Int.self) else {
            throw DecodingError.valueNotFound(
                Int.self,
                DecodingError.Context(codingPath: self.codingPath, debugDescription: "Expected a value but found null instead.")
            )
        }
        return value
    }

    public func decode(_ type: Int8.Type) throws -> Int8 {
        try expectNonNull(Int8.self)
        guard let value = try self.unbox(self.storage.topContainer, as: Int8.self) else {
            throw DecodingError.valueNotFound(
                Int8.self,
                DecodingError.Context(codingPath: self.codingPath, debugDescription: "Expected a value but found null instead.")
            )
        }
        return value
    }

    public func decode(_ type: Int16.Type) throws -> Int16 {
        try expectNonNull(Int16.self)
        guard let value = try self.unbox(self.storage.topContainer, as: Int16.self) else {
            throw DecodingError.valueNotFound(
                Int16.self,
                DecodingError.Context(codingPath: self.codingPath, debugDescription: "Expected a value but found null instead.")
            )
        }
        return value
    }

    public func decode(_ type: Int32.Type) throws -> Int32 {
        try expectNonNull(Int32.self)
        guard let value = try self.unbox(self.storage.topContainer, as: Int32.self) else {
            throw DecodingError.valueNotFound(
                Int32.self,
                DecodingError.Context(codingPath: self.codingPath, debugDescription: "Expected a value but found null instead.")
            )
        }
        return value
    }

    public func decode(_ type: Int64.Type) throws -> Int64 {
        try expectNonNull(Int64.self)
        guard let value = try self.unbox(self.storage.topContainer, as: Int64.self) else {
            throw DecodingError.valueNotFound(
                Int64.self,
                DecodingError.Context(codingPath: self.codingPath, debugDescription: "Expected a value but found null instead.")
            )
        }
        return value
    }

    public func decode(_ type: UInt.Type) throws -> UInt {
        try expectNonNull(UInt.self)
        guard let value = try self.unbox(self.storage.topContainer, as: UInt.self) else {
            throw DecodingError.valueNotFound(
                UInt.self,
                DecodingError.Context(codingPath: self.codingPath, debugDescription: "Expected a value but found null instead.")
            )
        }
        return value
    }

    public func decode(_ type: UInt8.Type) throws -> UInt8 {
        try expectNonNull(UInt8.self)
        guard let value = try self.unbox(self.storage.topContainer, as: UInt8.self) else {
            throw DecodingError.valueNotFound(
                UInt8.self,
                DecodingError.Context(codingPath: self.codingPath, debugDescription: "Expected a value but found null instead.")
            )
        }
        return value
    }

    public func decode(_ type: UInt16.Type) throws -> UInt16 {
        try expectNonNull(UInt16.self)
        guard let value = try self.unbox(self.storage.topContainer, as: UInt16.self) else {
            throw DecodingError.valueNotFound(
                UInt16.self,
                DecodingError.Context(codingPath: self.codingPath, debugDescription: "Expected a value but found null instead.")
            )
        }
        return value
    }

    public func decode(_ type: UInt32.Type) throws -> UInt32 {
        try expectNonNull(UInt32.self)
        guard let value = try self.unbox(self.storage.topContainer, as: UInt32.self) else {
            throw DecodingError.valueNotFound(
                UInt32.self,
                DecodingError.Context(codingPath: self.codingPath, debugDescription: "Expected a value but found null instead.")
            )
        }
        return value
    }

    public func decode(_ type: UInt64.Type) throws -> UInt64 {
        try expectNonNull(UInt64.self)
        guard let value = try self.unbox(self.storage.topContainer, as: UInt64.self) else {
            throw DecodingError.valueNotFound(
                UInt64.self,
                DecodingError.Context(codingPath: self.codingPath, debugDescription: "Expected a value but found null instead.")
            )
        }
        return value
    }

    public func decode(_ type: Float.Type) throws -> Float {
        try expectNonNull(Float.self)
        guard let value = try self.unbox(self.storage.topContainer, as: Float.self) else {
            throw DecodingError.valueNotFound(
                Float.self,
                DecodingError.Context(codingPath: self.codingPath, debugDescription: "Expected a value but found null instead.")
            )
        }
        return value
    }

    public func decode(_ type: Double.Type) throws -> Double {
        try expectNonNull(Double.self)
        guard let value = try self.unbox(self.storage.topContainer, as: Double.self) else {
            throw DecodingError.valueNotFound(
                Double.self,
                DecodingError.Context(codingPath: self.codingPath, debugDescription: "Expected a value but found null instead.")
            )
        }
        return value
    }

    public func decode(_ type: String.Type) throws -> String {
        try expectNonNull(String.self)
        guard let value = try self.unbox(self.storage.topContainer, as: String.self) else {
            throw DecodingError.valueNotFound(
                String.self,
                DecodingError.Context(codingPath: self.codingPath, debugDescription: "Expected a value but found null instead.")
            )
        }
        return value
    }

    public func decode<T: Decodable>(_ type: T.Type) throws -> T {
        try expectNonNull(type)
        guard let value = try self.unbox(self.storage.topContainer, as: type) else {
            throw DecodingError.valueNotFound(
                type,
                DecodingError.Context(codingPath: self.codingPath, debugDescription: "Expected a value but found null instead.")
            )
        }
        return value
    }
}

extension _PlistDecoder {
    fileprivate func unbox(_ value: Any, as type: Bool.Type) throws(DecodingError) -> Bool? {
        if let string = value as? String, string == _plistNull { return nil }

        if let number = value as? NSNumber {
            if number === kCFBooleanTrue as NSNumber {
                return true
            } else if number === kCFBooleanFalse as NSNumber {
                return false
            }

        }

        throw DecodingError._typeMismatch(at: self.codingPath, expectation: type, reality: value)
    }

    fileprivate func unbox(_ value: Any, as type: Int.Type) throws(DecodingError) -> Int? {
        if let string = value as? String, string == _plistNull { return nil }

        guard let number = value as? NSNumber, number !== kCFBooleanTrue, number !== kCFBooleanFalse
        else {
            throw DecodingError._typeMismatch(at: self.codingPath, expectation: type, reality: value)
        }

        let int = number.intValue
        guard NSNumber(value: int) == number else {
            throw DecodingError.dataCorrupted(
                DecodingError.Context(
                    codingPath: self.codingPath,
                    debugDescription: "Parsed property list number <\(number)> does not fit in \(type)."
                )
            )
        }

        return int
    }

    fileprivate func unbox(_ value: Any, as type: Int8.Type) throws(DecodingError) -> Int8? {
        if let string = value as? String, string == _plistNull { return nil }

        guard let number = value as? NSNumber, number !== kCFBooleanTrue, number !== kCFBooleanFalse
        else {
            throw DecodingError._typeMismatch(at: self.codingPath, expectation: type, reality: value)
        }

        let int8 = number.int8Value
        guard NSNumber(value: int8) == number else {
            throw DecodingError.dataCorrupted(
                DecodingError.Context(
                    codingPath: self.codingPath,
                    debugDescription: "Parsed property list number <\(number)> does not fit in \(type)."
                )
            )
        }

        return int8
    }

    fileprivate func unbox(_ value: Any, as type: Int16.Type) throws(DecodingError) -> Int16? {
        if let string = value as? String, string == _plistNull { return nil }

        guard let number = value as? NSNumber, number !== kCFBooleanTrue, number !== kCFBooleanFalse
        else {
            throw DecodingError._typeMismatch(at: self.codingPath, expectation: type, reality: value)
        }

        let int16 = number.int16Value
        guard NSNumber(value: int16) == number else {
            throw DecodingError.dataCorrupted(
                DecodingError.Context(
                    codingPath: self.codingPath,
                    debugDescription: "Parsed property list number <\(number)> does not fit in \(type)."
                )
            )
        }

        return int16
    }

    fileprivate func unbox(_ value: Any, as type: Int32.Type) throws(DecodingError) -> Int32? {
        if let string = value as? String, string == _plistNull { return nil }

        guard let number = value as? NSNumber, number !== kCFBooleanTrue, number !== kCFBooleanFalse
        else {
            throw DecodingError._typeMismatch(at: self.codingPath, expectation: type, reality: value)
        }

        let int32 = number.int32Value
        guard NSNumber(value: int32) == number else {
            throw DecodingError.dataCorrupted(
                DecodingError.Context(
                    codingPath: self.codingPath,
                    debugDescription: "Parsed property list number <\(number)> does not fit in \(type)."
                )
            )
        }

        return int32
    }

    fileprivate func unbox(_ value: Any, as type: Int64.Type) throws(DecodingError) -> Int64? {
        if let string = value as? String, string == _plistNull { return nil }

        guard let number = value as? NSNumber, number !== kCFBooleanTrue, number !== kCFBooleanFalse
        else {
            throw DecodingError._typeMismatch(at: self.codingPath, expectation: type, reality: value)
        }

        let int64 = number.int64Value
        guard NSNumber(value: int64) == number else {
            throw DecodingError.dataCorrupted(
                DecodingError.Context(
                    codingPath: self.codingPath,
                    debugDescription: "Parsed property list number <\(number)> does not fit in \(type)."
                )
            )
        }

        return int64
    }

    fileprivate func unbox(_ value: Any, as type: UInt.Type) throws(DecodingError) -> UInt? {
        if let string = value as? String, string == _plistNull { return nil }

        guard let number = value as? NSNumber, number !== kCFBooleanTrue, number !== kCFBooleanFalse
        else {
            throw DecodingError._typeMismatch(at: self.codingPath, expectation: type, reality: value)
        }

        let uint = number.uintValue
        guard NSNumber(value: uint) == number else {
            throw DecodingError.dataCorrupted(
                DecodingError.Context(
                    codingPath: self.codingPath,
                    debugDescription: "Parsed property list number <\(number)> does not fit in \(type)."
                )
            )
        }

        return uint
    }

    fileprivate func unbox(_ value: Any, as type: UInt8.Type) throws(DecodingError) -> UInt8? {
        if let string = value as? String, string == _plistNull { return nil }

        guard let number = value as? NSNumber, number !== kCFBooleanTrue, number !== kCFBooleanFalse
        else {
            throw DecodingError._typeMismatch(at: self.codingPath, expectation: type, reality: value)
        }

        let uint8 = number.uint8Value
        guard NSNumber(value: uint8) == number else {
            throw DecodingError.dataCorrupted(
                DecodingError.Context(
                    codingPath: self.codingPath,
                    debugDescription: "Parsed property list number <\(number)> does not fit in \(type)."
                )
            )
        }

        return uint8
    }

    fileprivate func unbox(_ value: Any, as type: UInt16.Type) throws(DecodingError) -> UInt16? {
        if let string = value as? String, string == _plistNull { return nil }

        guard let number = value as? NSNumber, number !== kCFBooleanTrue, number !== kCFBooleanFalse
        else {
            throw DecodingError._typeMismatch(at: self.codingPath, expectation: type, reality: value)
        }

        let uint16 = number.uint16Value
        guard NSNumber(value: uint16) == number else {
            throw DecodingError.dataCorrupted(
                DecodingError.Context(
                    codingPath: self.codingPath,
                    debugDescription: "Parsed property list number <\(number)> does not fit in \(type)."
                )
            )
        }

        return uint16
    }

    fileprivate func unbox(_ value: Any, as type: UInt32.Type) throws(DecodingError) -> UInt32? {
        if let string = value as? String, string == _plistNull { return nil }

        guard let number = value as? NSNumber, number !== kCFBooleanTrue, number !== kCFBooleanFalse
        else {
            throw DecodingError._typeMismatch(at: self.codingPath, expectation: type, reality: value)
        }

        let uint32 = number.uint32Value
        guard NSNumber(value: uint32) == number else {
            throw DecodingError.dataCorrupted(
                DecodingError.Context(
                    codingPath: self.codingPath,
                    debugDescription: "Parsed property list number <\(number)> does not fit in \(type)."
                )
            )
        }

        return uint32
    }

    fileprivate func unbox(_ value: Any, as type: UInt64.Type) throws(DecodingError) -> UInt64? {
        if let string = value as? String, string == _plistNull { return nil }

        guard let number = value as? NSNumber, number !== kCFBooleanTrue, number !== kCFBooleanFalse
        else {
            throw DecodingError._typeMismatch(at: self.codingPath, expectation: type, reality: value)
        }

        let uint64 = number.uint64Value
        guard NSNumber(value: uint64) == number else {
            throw DecodingError.dataCorrupted(
                DecodingError.Context(
                    codingPath: self.codingPath,
                    debugDescription: "Parsed property list number <\(number)> does not fit in \(type)."
                )
            )
        }

        return uint64
    }

    fileprivate func unbox(_ value: Any, as type: Float.Type) throws(DecodingError) -> Float? {
        if let string = value as? String, string == _plistNull { return nil }

        guard let number = value as? NSNumber, number !== kCFBooleanTrue, number !== kCFBooleanFalse
        else {
            throw DecodingError._typeMismatch(at: self.codingPath, expectation: type, reality: value)
        }

        let float = number.floatValue
        guard NSNumber(value: float) == number else {
            throw DecodingError.dataCorrupted(
                DecodingError.Context(
                    codingPath: self.codingPath,
                    debugDescription: "Parsed property list number <\(number)> does not fit in \(type)."
                )
            )
        }

        return float
    }

    fileprivate func unbox(_ value: Any, as type: Double.Type) throws(DecodingError) -> Double? {
        if let string = value as? String, string == _plistNull { return nil }

        guard let number = value as? NSNumber, number !== kCFBooleanTrue, number !== kCFBooleanFalse
        else {
            throw DecodingError._typeMismatch(at: self.codingPath, expectation: type, reality: value)
        }

        let double = number.doubleValue
        guard NSNumber(value: double) == number else {
            throw DecodingError.dataCorrupted(
                DecodingError.Context(
                    codingPath: self.codingPath,
                    debugDescription: "Parsed property list number <\(number)> does not fit in \(type)."
                )
            )
        }

        return double
    }

    fileprivate func unbox(_ value: Any, as type: String.Type) throws(DecodingError) -> String? {
        guard let string = value as? String else {
            throw DecodingError._typeMismatch(at: self.codingPath, expectation: type, reality: value)
        }

        return string == _plistNull ? nil : string
    }

    fileprivate func unbox(_ value: Any, as type: Date.Type) throws(DecodingError) -> Date? {
        if let string = value as? String, string == _plistNull { return nil }

        guard let date = value as? Date else {
            throw DecodingError._typeMismatch(at: self.codingPath, expectation: type, reality: value)
        }

        return date
    }

    fileprivate func unbox(_ value: Any, as type: Data.Type) throws(DecodingError) -> Data? {
        if let string = value as? String, string == _plistNull { return nil }

        guard let data = value as? Data else {
            throw DecodingError._typeMismatch(at: self.codingPath, expectation: type, reality: value)
        }

        return data
    }

    fileprivate func unbox<T: Decodable>(_ value: Any, as type: T.Type) throws -> T? {
        if type == Date.self || type == NSDate.self {
            return try self.unbox(value, as: Date.self) as? T
        } else if type == Data.self || type == NSData.self {
            return try self.unbox(value, as: Data.self) as? T
        } else {
            self.storage.push(container: value)
            defer { self.storage.popContainer() }
            return try type.init(from: self)
        }
    }
}

extension _PlistDecoder {

    public var userInfo: [CodingUserInfoKey: Any] {
        return self.options.userInfo
    }

    public func container<Key>(keyedBy type: Key.Type) throws -> KeyedDecodingContainer<Key> {
        guard !(self.storage.topContainer is NSNull) else {
            throw DecodingError.valueNotFound(
                KeyedDecodingContainer<Key>.self,
                DecodingError.Context(
                    codingPath: self.codingPath,
                    debugDescription: "Cannot get keyed decoding container -- found null value instead."
                )
            )
        }

        guard let topContainer = self.storage.topContainer as? [String: Any] else {
            throw DecodingError._typeMismatch(
                at: self.codingPath,
                expectation: [String: Any].self,
                reality: self.storage.topContainer
            )
        }

        let container = _PlistKeyedDecodingContainer<Key>(referencing: self, wrapping: topContainer)
        return KeyedDecodingContainer(container)
    }

    public func unkeyedContainer() throws -> any UnkeyedDecodingContainer {
        guard !(self.storage.topContainer is NSNull) else {
            throw DecodingError.valueNotFound(
                (any UnkeyedDecodingContainer).self,
                DecodingError.Context(
                    codingPath: self.codingPath,
                    debugDescription: "Cannot get unkeyed decoding container -- found null value instead."
                )
            )
        }

        guard let topContainer = self.storage.topContainer as? [Any] else {
            throw DecodingError._typeMismatch(
                at: self.codingPath,
                expectation: [Any].self,
                reality: self.storage.topContainer
            )
        }

        return _PlistUnkeyedDecodingContainer(referencing: self, wrapping: topContainer)
    }

    public func singleValueContainer() throws -> any SingleValueDecodingContainer {
        return self
    }
}

extension _PlistDecodingStorage {

    fileprivate var count: Int {
        return self.containers.count
    }

    fileprivate var topContainer: Any {
        precondition(!self.containers.isEmpty, "Empty container stack.")
        guard let container = self.containers.last else { preconditionFailure("Empty container stack.") }
        return container
    }

    fileprivate mutating func push(container: __owned Any) {
        self.containers.append(container)
    }

    fileprivate mutating func popContainer() {
        precondition(!self.containers.isEmpty, "Empty container stack.")
        self.containers.removeLast()
    }
}

extension _PlistKeyedDecodingContainer {
    typealias Key = K

    public var allKeys: [Key] {
        return self.container.keys.compactMap { Key(stringValue: $0) }
    }

    public func contains(_ key: Key) -> Bool {
        return self.container[key.stringValue] != nil
    }

    public func decodeNil(forKey key: Key) throws -> Bool {
        guard let entry = self.container[key.stringValue] else {
            throw DecodingError.keyNotFound(
                key,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath,
                    debugDescription: "No value associated with key \(key) (\"\(key.stringValue)\")."
                )
            )
        }

        guard let value = entry as? String else {
            return false
        }

        return value == _plistNull
    }

    public func decode(_ type: Bool.Type, forKey key: Key) throws -> Bool {
        guard let entry = self.container[key.stringValue] else {
            throw DecodingError.keyNotFound(
                key,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath,
                    debugDescription: "No value associated with key \(key) (\"\(key.stringValue)\")."
                )
            )
        }

        self.decoder.codingPath.append(key)
        defer { self.decoder.codingPath.removeLast() }

        guard let value = try self.decoder.unbox(entry, as: Bool.self) else {
            throw DecodingError.valueNotFound(
                type,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath,
                    debugDescription: "Expected \(type) value but found null instead."
                )
            )
        }

        return value
    }

    public func decode(_ type: Int.Type, forKey key: Key) throws -> Int {
        guard let entry = self.container[key.stringValue] else {
            throw DecodingError.keyNotFound(
                key,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath,
                    debugDescription: "No value associated with key \(key) (\"\(key.stringValue)\")."
                )
            )
        }

        self.decoder.codingPath.append(key)
        defer { self.decoder.codingPath.removeLast() }

        guard let value = try self.decoder.unbox(entry, as: Int.self) else {
            throw DecodingError.valueNotFound(
                type,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath,
                    debugDescription: "Expected \(type) value but found null instead."
                )
            )
        }

        return value
    }

    public func decode(_ type: Int8.Type, forKey key: Key) throws -> Int8 {
        guard let entry = self.container[key.stringValue] else {
            throw DecodingError.keyNotFound(
                key,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath,
                    debugDescription: "No value associated with key \(key) (\"\(key.stringValue)\")."
                )
            )
        }

        self.decoder.codingPath.append(key)
        defer { self.decoder.codingPath.removeLast() }

        guard let value = try self.decoder.unbox(entry, as: Int8.self) else {
            throw DecodingError.valueNotFound(
                type,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath,
                    debugDescription: "Expected \(type) value but found null instead."
                )
            )
        }

        return value
    }

    public func decode(_ type: Int16.Type, forKey key: Key) throws -> Int16 {
        guard let entry = self.container[key.stringValue] else {
            throw DecodingError.keyNotFound(
                key,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath,
                    debugDescription: "No value associated with key \(key) (\"\(key.stringValue)\")."
                )
            )
        }

        self.decoder.codingPath.append(key)
        defer { self.decoder.codingPath.removeLast() }

        guard let value = try self.decoder.unbox(entry, as: Int16.self) else {
            throw DecodingError.valueNotFound(
                type,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath,
                    debugDescription: "Expected \(type) value but found null instead."
                )
            )
        }

        return value
    }

    public func decode(_ type: Int32.Type, forKey key: Key) throws -> Int32 {
        guard let entry = self.container[key.stringValue] else {
            throw DecodingError.keyNotFound(
                key,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath,
                    debugDescription: "No value associated with key \(key) (\"\(key.stringValue)\")."
                )
            )
        }

        self.decoder.codingPath.append(key)
        defer { self.decoder.codingPath.removeLast() }

        guard let value = try self.decoder.unbox(entry, as: Int32.self) else {
            throw DecodingError.valueNotFound(
                type,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath,
                    debugDescription: "Expected \(type) value but found null instead."
                )
            )
        }

        return value
    }

    public func decode(_ type: Int64.Type, forKey key: Key) throws -> Int64 {
        guard let entry = self.container[key.stringValue] else {
            throw DecodingError.keyNotFound(
                key,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath,
                    debugDescription: "No value associated with key \(key) (\"\(key.stringValue)\")."
                )
            )
        }

        self.decoder.codingPath.append(key)
        defer { self.decoder.codingPath.removeLast() }

        guard let value = try self.decoder.unbox(entry, as: Int64.self) else {
            throw DecodingError.valueNotFound(
                type,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath,
                    debugDescription: "Expected \(type) value but found null instead."
                )
            )
        }

        return value
    }

    public func decode(_ type: UInt.Type, forKey key: Key) throws -> UInt {
        guard let entry = self.container[key.stringValue] else {
            throw DecodingError.keyNotFound(
                key,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath,
                    debugDescription: "No value associated with key \(key) (\"\(key.stringValue)\")."
                )
            )
        }

        self.decoder.codingPath.append(key)
        defer { self.decoder.codingPath.removeLast() }

        guard let value = try self.decoder.unbox(entry, as: UInt.self) else {
            throw DecodingError.valueNotFound(
                type,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath,
                    debugDescription: "Expected \(type) value but found null instead."
                )
            )
        }

        return value
    }

    public func decode(_ type: UInt8.Type, forKey key: Key) throws -> UInt8 {
        guard let entry = self.container[key.stringValue] else {
            throw DecodingError.keyNotFound(
                key,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath,
                    debugDescription: "No value associated with key \(key) (\"\(key.stringValue)\")."
                )
            )
        }

        self.decoder.codingPath.append(key)
        defer { self.decoder.codingPath.removeLast() }

        guard let value = try self.decoder.unbox(entry, as: UInt8.self) else {
            throw DecodingError.valueNotFound(
                type,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath,
                    debugDescription: "Expected \(type) value but found null instead."
                )
            )
        }

        return value
    }

    public func decode(_ type: UInt16.Type, forKey key: Key) throws -> UInt16 {
        guard let entry = self.container[key.stringValue] else {
            throw DecodingError.keyNotFound(
                key,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath,
                    debugDescription: "No value associated with key \(key) (\"\(key.stringValue)\")."
                )
            )
        }

        self.decoder.codingPath.append(key)
        defer { self.decoder.codingPath.removeLast() }

        guard let value = try self.decoder.unbox(entry, as: UInt16.self) else {
            throw DecodingError.valueNotFound(
                type,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath,
                    debugDescription: "Expected \(type) value but found null instead."
                )
            )
        }

        return value
    }

    public func decode(_ type: UInt32.Type, forKey key: Key) throws -> UInt32 {
        guard let entry = self.container[key.stringValue] else {
            throw DecodingError.keyNotFound(
                key,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath,
                    debugDescription: "No value associated with key \(key) (\"\(key.stringValue)\")."
                )
            )
        }

        self.decoder.codingPath.append(key)
        defer { self.decoder.codingPath.removeLast() }

        guard let value = try self.decoder.unbox(entry, as: UInt32.self) else {
            throw DecodingError.valueNotFound(
                type,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath,
                    debugDescription: "Expected \(type) value but found null instead."
                )
            )
        }

        return value
    }

    public func decode(_ type: UInt64.Type, forKey key: Key) throws -> UInt64 {
        guard let entry = self.container[key.stringValue] else {
            throw DecodingError.keyNotFound(
                key,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath,
                    debugDescription: "No value associated with key \(key) (\"\(key.stringValue)\")."
                )
            )
        }

        self.decoder.codingPath.append(key)
        defer { self.decoder.codingPath.removeLast() }

        guard let value = try self.decoder.unbox(entry, as: UInt64.self) else {
            throw DecodingError.valueNotFound(
                type,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath,
                    debugDescription: "Expected \(type) value but found null instead."
                )
            )
        }

        return value
    }

    public func decode(_ type: Float.Type, forKey key: Key) throws -> Float {
        guard let entry = self.container[key.stringValue] else {
            throw DecodingError.keyNotFound(
                key,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath,
                    debugDescription: "No value associated with key \(key) (\"\(key.stringValue)\")."
                )
            )
        }

        self.decoder.codingPath.append(key)
        defer { self.decoder.codingPath.removeLast() }
        guard let value = try self.decoder.unbox(entry, as: Float.self) else {
            throw DecodingError.valueNotFound(
                type,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath,
                    debugDescription: "Expected \(type) value but found null instead."
                )
            )
        }

        return value
    }

    public func decode(_ type: Double.Type, forKey key: Key) throws -> Double {
        guard let entry = self.container[key.stringValue] else {
            throw DecodingError.keyNotFound(
                key,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath,
                    debugDescription: "No value associated with key \(key) (\"\(key.stringValue)\")."
                )
            )
        }

        self.decoder.codingPath.append(key)
        defer { self.decoder.codingPath.removeLast() }

        guard let value = try self.decoder.unbox(entry, as: Double.self) else {
            throw DecodingError.valueNotFound(
                type,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath,
                    debugDescription: "Expected \(type) value but found null instead."
                )
            )
        }

        return value
    }

    public func decode(_ type: String.Type, forKey key: Key) throws -> String {
        guard let entry = self.container[key.stringValue] else {
            throw DecodingError.keyNotFound(
                key,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath,
                    debugDescription: "No value associated with key \(key) (\"\(key.stringValue)\")."
                )
            )
        }

        self.decoder.codingPath.append(key)
        defer { self.decoder.codingPath.removeLast() }

        guard let value = try self.decoder.unbox(entry, as: String.self) else {
            throw DecodingError.valueNotFound(
                type,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath,
                    debugDescription: "Expected \(type) value but found null instead."
                )
            )
        }

        return value
    }

    public func decode<T: Decodable>(_ type: T.Type, forKey key: Key) throws -> T {
        guard let entry = self.container[key.stringValue] else {
            throw DecodingError.keyNotFound(
                key,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath,
                    debugDescription: "No value associated with key \(key) (\"\(key.stringValue)\")."
                )
            )
        }

        self.decoder.codingPath.append(key)
        defer { self.decoder.codingPath.removeLast() }

        guard let value = try self.decoder.unbox(entry, as: type) else {
            throw DecodingError.valueNotFound(
                type,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath,
                    debugDescription: "Expected \(type) value but found null instead."
                )
            )
        }

        return value
    }

    public func nestedContainer<NestedKey>(
        keyedBy type: NestedKey.Type,
        forKey key: Key
    ) throws
        -> KeyedDecodingContainer<NestedKey>
    {
        self.decoder.codingPath.append(key)
        defer { self.decoder.codingPath.removeLast() }

        guard let value = self.container[key.stringValue] else {
            throw DecodingError.valueNotFound(
                KeyedDecodingContainer<NestedKey>.self,
                DecodingError.Context(
                    codingPath: self.codingPath,
                    debugDescription:
                        "Cannot get nested keyed container -- no value found for key \"\(key.stringValue)\""
                )
            )
        }

        guard let dictionary = value as? [String: Any] else {
            throw DecodingError._typeMismatch(
                at: self.codingPath,
                expectation: [String: Any].self,
                reality: value
            )
        }

        let container = _PlistKeyedDecodingContainer<NestedKey>(
            referencing: self.decoder,
            wrapping: dictionary
        )
        return KeyedDecodingContainer(container)
    }

    public func nestedUnkeyedContainer(forKey key: Key) throws -> any UnkeyedDecodingContainer {
        self.decoder.codingPath.append(key)
        defer { self.decoder.codingPath.removeLast() }

        guard let value = self.container[key.stringValue] else {
            throw DecodingError.valueNotFound(
                (any UnkeyedDecodingContainer).self,
                DecodingError.Context(
                    codingPath: self.codingPath,
                    debugDescription:
                        "Cannot get nested unkeyed container -- no value found for key \"\(key.stringValue)\""
                )
            )
        }

        guard let array = value as? [Any] else {
            throw DecodingError._typeMismatch(
                at: self.codingPath,
                expectation: [Any].self,
                reality: value
            )
        }

        return _PlistUnkeyedDecodingContainer(referencing: self.decoder, wrapping: array)
    }

    private func _superDecoder(forKey key: __owned some CodingKey) -> any Decoder {
        self.decoder.codingPath.append(key)
        defer { self.decoder.codingPath.removeLast() }

        let value: Any = self.container[key.stringValue] ?? NSNull()
        return _PlistDecoder(
            referencing: value,
            at: self.decoder.codingPath,
            options: self.decoder.options
        )
    }

    public func superDecoder() throws -> any Decoder {
        return _superDecoder(forKey: _PlistKey.super)
    }

    public func superDecoder(forKey key: Key) throws -> any Decoder {
        return _superDecoder(forKey: key)
    }
}

extension _PlistUnkeyedDecodingContainer {

    public var count: Int? {
        return self.container.count
    }

    public var isAtEnd: Bool {
        return self.currentIndex >= self.container.count
    }

    public mutating func decodeNil() throws -> Bool {
        guard !self.isAtEnd else {
            throw DecodingError.valueNotFound(
                Any?.self,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath + [_PlistKey(index: self.currentIndex)],
                    debugDescription: "Unkeyed container is at end."
                )
            )
        }

        guard self.container[self.currentIndex] is NSNull else {
            return false
        }
        self.currentIndex += 1
        return true
    }

    public mutating func decode(_ type: Bool.Type) throws -> Bool {
        guard !self.isAtEnd else {
            throw DecodingError.valueNotFound(
                type,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath + [_PlistKey(index: self.currentIndex)],
                    debugDescription: "Unkeyed container is at end."
                )
            )
        }

        self.decoder.codingPath.append(_PlistKey(index: self.currentIndex))
        defer { self.decoder.codingPath.removeLast() }

        guard let decoded = try self.decoder.unbox(self.container[self.currentIndex], as: Bool.self)
        else {
            throw DecodingError.valueNotFound(
                type,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath + [_PlistKey(index: self.currentIndex)],
                    debugDescription: "Expected \(type) but found null instead."
                )
            )
        }

        self.currentIndex += 1
        return decoded
    }

    public mutating func decode(_ type: Int.Type) throws -> Int {
        guard !self.isAtEnd else {
            throw DecodingError.valueNotFound(
                type,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath + [_PlistKey(index: self.currentIndex)],
                    debugDescription: "Unkeyed container is at end."
                )
            )
        }

        self.decoder.codingPath.append(_PlistKey(index: self.currentIndex))
        defer { self.decoder.codingPath.removeLast() }

        guard let decoded = try self.decoder.unbox(self.container[self.currentIndex], as: Int.self)
        else {
            throw DecodingError.valueNotFound(
                type,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath + [_PlistKey(index: self.currentIndex)],
                    debugDescription: "Expected \(type) but found null instead."
                )
            )
        }

        self.currentIndex += 1
        return decoded
    }

    public mutating func decode(_ type: Int8.Type) throws -> Int8 {
        guard !self.isAtEnd else {
            throw DecodingError.valueNotFound(
                type,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath + [_PlistKey(index: self.currentIndex)],
                    debugDescription: "Unkeyed container is at end."
                )
            )
        }

        self.decoder.codingPath.append(_PlistKey(index: self.currentIndex))
        defer { self.decoder.codingPath.removeLast() }

        guard let decoded = try self.decoder.unbox(self.container[self.currentIndex], as: Int8.self)
        else {
            throw DecodingError.valueNotFound(
                type,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath + [_PlistKey(index: self.currentIndex)],
                    debugDescription: "Expected \(type) but found null instead."
                )
            )
        }

        self.currentIndex += 1
        return decoded
    }

    public mutating func decode(_ type: Int16.Type) throws -> Int16 {
        guard !self.isAtEnd else {
            throw DecodingError.valueNotFound(
                type,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath + [_PlistKey(index: self.currentIndex)],
                    debugDescription: "Unkeyed container is at end."
                )
            )
        }

        self.decoder.codingPath.append(_PlistKey(index: self.currentIndex))
        defer { self.decoder.codingPath.removeLast() }

        guard let decoded = try self.decoder.unbox(self.container[self.currentIndex], as: Int16.self)
        else {
            throw DecodingError.valueNotFound(
                type,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath + [_PlistKey(index: self.currentIndex)],
                    debugDescription: "Expected \(type) but found null instead."
                )
            )
        }

        self.currentIndex += 1
        return decoded
    }

    public mutating func decode(_ type: Int32.Type) throws -> Int32 {
        guard !self.isAtEnd else {
            throw DecodingError.valueNotFound(
                type,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath + [_PlistKey(index: self.currentIndex)],
                    debugDescription: "Unkeyed container is at end."
                )
            )
        }

        self.decoder.codingPath.append(_PlistKey(index: self.currentIndex))
        defer { self.decoder.codingPath.removeLast() }

        guard let decoded = try self.decoder.unbox(self.container[self.currentIndex], as: Int32.self)
        else {
            throw DecodingError.valueNotFound(
                type,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath + [_PlistKey(index: self.currentIndex)],
                    debugDescription: "Expected \(type) but found null instead."
                )
            )
        }

        self.currentIndex += 1
        return decoded
    }

    public mutating func decode(_ type: Int64.Type) throws -> Int64 {
        guard !self.isAtEnd else {
            throw DecodingError.valueNotFound(
                type,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath + [_PlistKey(index: self.currentIndex)],
                    debugDescription: "Unkeyed container is at end."
                )
            )
        }

        self.decoder.codingPath.append(_PlistKey(index: self.currentIndex))
        defer { self.decoder.codingPath.removeLast() }

        guard let decoded = try self.decoder.unbox(self.container[self.currentIndex], as: Int64.self)
        else {
            throw DecodingError.valueNotFound(
                type,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath + [_PlistKey(index: self.currentIndex)],
                    debugDescription: "Expected \(type) but found null instead."
                )
            )
        }

        self.currentIndex += 1
        return decoded
    }

    public mutating func decode(_ type: UInt.Type) throws -> UInt {
        guard !self.isAtEnd else {
            throw DecodingError.valueNotFound(
                type,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath + [_PlistKey(index: self.currentIndex)],
                    debugDescription: "Unkeyed container is at end."
                )
            )
        }

        self.decoder.codingPath.append(_PlistKey(index: self.currentIndex))
        defer { self.decoder.codingPath.removeLast() }

        guard let decoded = try self.decoder.unbox(self.container[self.currentIndex], as: UInt.self)
        else {
            throw DecodingError.valueNotFound(
                type,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath + [_PlistKey(index: self.currentIndex)],
                    debugDescription: "Expected \(type) but found null instead."
                )
            )
        }

        self.currentIndex += 1
        return decoded
    }

    public mutating func decode(_ type: UInt8.Type) throws -> UInt8 {
        guard !self.isAtEnd else {
            throw DecodingError.valueNotFound(
                type,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath + [_PlistKey(index: self.currentIndex)],
                    debugDescription: "Unkeyed container is at end."
                )
            )
        }

        self.decoder.codingPath.append(_PlistKey(index: self.currentIndex))
        defer { self.decoder.codingPath.removeLast() }

        guard let decoded = try self.decoder.unbox(self.container[self.currentIndex], as: UInt8.self)
        else {
            throw DecodingError.valueNotFound(
                type,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath + [_PlistKey(index: self.currentIndex)],
                    debugDescription: "Expected \(type) but found null instead."
                )
            )
        }

        self.currentIndex += 1
        return decoded
    }

    public mutating func decode(_ type: UInt16.Type) throws -> UInt16 {
        guard !self.isAtEnd else {
            throw DecodingError.valueNotFound(
                type,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath + [_PlistKey(index: self.currentIndex)],
                    debugDescription: "Unkeyed container is at end."
                )
            )
        }

        self.decoder.codingPath.append(_PlistKey(index: self.currentIndex))
        defer { self.decoder.codingPath.removeLast() }

        guard let decoded = try self.decoder.unbox(self.container[self.currentIndex], as: UInt16.self)
        else {
            throw DecodingError.valueNotFound(
                type,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath + [_PlistKey(index: self.currentIndex)],
                    debugDescription: "Expected \(type) but found null instead."
                )
            )
        }

        self.currentIndex += 1
        return decoded
    }

    public mutating func decode(_ type: UInt32.Type) throws -> UInt32 {
        guard !self.isAtEnd else {
            throw DecodingError.valueNotFound(
                type,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath + [_PlistKey(index: self.currentIndex)],
                    debugDescription: "Unkeyed container is at end."
                )
            )
        }

        self.decoder.codingPath.append(_PlistKey(index: self.currentIndex))
        defer { self.decoder.codingPath.removeLast() }

        guard let decoded = try self.decoder.unbox(self.container[self.currentIndex], as: UInt32.self)
        else {
            throw DecodingError.valueNotFound(
                type,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath + [_PlistKey(index: self.currentIndex)],
                    debugDescription: "Expected \(type) but found null instead."
                )
            )
        }

        self.currentIndex += 1
        return decoded
    }

    public mutating func decode(_ type: UInt64.Type) throws -> UInt64 {
        guard !self.isAtEnd else {
            throw DecodingError.valueNotFound(
                type,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath + [_PlistKey(index: self.currentIndex)],
                    debugDescription: "Unkeyed container is at end."
                )
            )
        }

        self.decoder.codingPath.append(_PlistKey(index: self.currentIndex))
        defer { self.decoder.codingPath.removeLast() }

        guard let decoded = try self.decoder.unbox(self.container[self.currentIndex], as: UInt64.self)
        else {
            throw DecodingError.valueNotFound(
                type,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath + [_PlistKey(index: self.currentIndex)],
                    debugDescription: "Expected \(type) but found null instead."
                )
            )
        }

        self.currentIndex += 1
        return decoded
    }

    public mutating func decode(_ type: Float.Type) throws -> Float {
        guard !self.isAtEnd else {
            throw DecodingError.valueNotFound(
                type,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath + [_PlistKey(index: self.currentIndex)],
                    debugDescription: "Unkeyed container is at end."
                )
            )
        }

        self.decoder.codingPath.append(_PlistKey(index: self.currentIndex))
        defer { self.decoder.codingPath.removeLast() }

        guard let decoded = try self.decoder.unbox(self.container[self.currentIndex], as: Float.self)
        else {
            throw DecodingError.valueNotFound(
                type,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath + [_PlistKey(index: self.currentIndex)],
                    debugDescription: "Expected \(type) but found null instead."
                )
            )
        }

        self.currentIndex += 1
        return decoded
    }

    public mutating func decode(_ type: Double.Type) throws -> Double {
        guard !self.isAtEnd else {
            throw DecodingError.valueNotFound(
                type,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath + [_PlistKey(index: self.currentIndex)],
                    debugDescription: "Unkeyed container is at end."
                )
            )
        }

        self.decoder.codingPath.append(_PlistKey(index: self.currentIndex))
        defer { self.decoder.codingPath.removeLast() }

        guard let decoded = try self.decoder.unbox(self.container[self.currentIndex], as: Double.self)
        else {
            throw DecodingError.valueNotFound(
                type,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath + [_PlistKey(index: self.currentIndex)],
                    debugDescription: "Expected \(type) but found null instead."
                )
            )
        }

        self.currentIndex += 1
        return decoded
    }

    public mutating func decode(_ type: String.Type) throws -> String {
        guard !self.isAtEnd else {
            throw DecodingError.valueNotFound(
                type,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath + [_PlistKey(index: self.currentIndex)],
                    debugDescription: "Unkeyed container is at end."
                )
            )
        }

        self.decoder.codingPath.append(_PlistKey(index: self.currentIndex))
        defer { self.decoder.codingPath.removeLast() }

        guard let decoded = try self.decoder.unbox(self.container[self.currentIndex], as: String.self)
        else {
            throw DecodingError.valueNotFound(
                type,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath + [_PlistKey(index: self.currentIndex)],
                    debugDescription: "Expected \(type) but found null instead."
                )
            )
        }

        self.currentIndex += 1
        return decoded
    }

    public mutating func decode<T: Decodable>(_ type: T.Type) throws -> T {
        guard !self.isAtEnd else {
            throw DecodingError.valueNotFound(
                type,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath + [_PlistKey(index: self.currentIndex)],
                    debugDescription: "Unkeyed container is at end."
                )
            )
        }

        self.decoder.codingPath.append(_PlistKey(index: self.currentIndex))
        defer { self.decoder.codingPath.removeLast() }

        guard let decoded = try self.decoder.unbox(self.container[self.currentIndex], as: type) else {
            throw DecodingError.valueNotFound(
                type,
                DecodingError.Context(
                    codingPath: self.decoder.codingPath + [_PlistKey(index: self.currentIndex)],
                    debugDescription: "Expected \(type) but found null instead."
                )
            )
        }

        self.currentIndex += 1
        return decoded
    }

    public mutating func nestedContainer<NestedKey>(
        keyedBy type: NestedKey.Type
    ) throws
        -> KeyedDecodingContainer<NestedKey>
    {
        self.decoder.codingPath.append(_PlistKey(index: self.currentIndex))
        defer { self.decoder.codingPath.removeLast() }

        guard !self.isAtEnd else {
            throw DecodingError.valueNotFound(
                KeyedDecodingContainer<NestedKey>.self,
                DecodingError.Context(
                    codingPath: self.codingPath,
                    debugDescription: "Cannot get nested keyed container -- unkeyed container is at end."
                )
            )
        }

        let value = self.container[self.currentIndex]
        guard !(value is NSNull) else {
            throw DecodingError.valueNotFound(
                KeyedDecodingContainer<NestedKey>.self,
                DecodingError.Context(
                    codingPath: self.codingPath,
                    debugDescription: "Cannot get keyed decoding container -- found null value instead."
                )
            )
        }

        guard let dictionary = value as? [String: Any] else {
            throw DecodingError._typeMismatch(
                at: self.codingPath,
                expectation: [String: Any].self,
                reality: value
            )
        }

        self.currentIndex += 1
        let container = _PlistKeyedDecodingContainer<NestedKey>(
            referencing: self.decoder,
            wrapping: dictionary
        )
        return KeyedDecodingContainer(container)
    }

    public mutating func nestedUnkeyedContainer() throws -> any UnkeyedDecodingContainer {
        self.decoder.codingPath.append(_PlistKey(index: self.currentIndex))
        defer { self.decoder.codingPath.removeLast() }

        guard !self.isAtEnd else {
            throw DecodingError.valueNotFound(
                (any UnkeyedDecodingContainer).self,
                DecodingError.Context(
                    codingPath: self.codingPath,
                    debugDescription: "Cannot get nested unkeyed container -- unkeyed container is at end."
                )
            )
        }

        let value = self.container[self.currentIndex]
        guard !(value is NSNull) else {
            throw DecodingError.valueNotFound(
                (any UnkeyedDecodingContainer).self,
                DecodingError.Context(
                    codingPath: self.codingPath,
                    debugDescription: "Cannot get keyed decoding container -- found null value instead."
                )
            )
        }

        guard let array = value as? [Any] else {
            throw DecodingError._typeMismatch(
                at: self.codingPath,
                expectation: [Any].self,
                reality: value
            )
        }

        self.currentIndex += 1
        return _PlistUnkeyedDecodingContainer(referencing: self.decoder, wrapping: array)
    }

    public mutating func superDecoder() throws -> any Decoder {
        self.decoder.codingPath.append(_PlistKey(index: self.currentIndex))
        defer { self.decoder.codingPath.removeLast() }

        guard !self.isAtEnd else {
            throw DecodingError.valueNotFound(
                (any Decoder).self,
                DecodingError.Context(
                    codingPath: self.codingPath,
                    debugDescription: "Cannot get superDecoder() -- unkeyed container is at end."
                )
            )
        }

        let value = self.container[self.currentIndex]
        self.currentIndex += 1
        return _PlistDecoder(
            referencing: value,
            at: self.decoder.codingPath,
            options: self.decoder.options
        )
    }
}

import Foundation

struct _PlistKey: CodingKey {
    public var stringValue: String
    public var intValue: Int?

    public init?(stringValue: String) {
        self.stringValue = stringValue
        self.intValue = nil
    }

    public init?(intValue: Int) {
        self.stringValue = "\(intValue)"
        self.intValue = intValue
    }

    init(index: Int) {
        self.stringValue = "Index \(index)"
        self.intValue = index
    }
    init(string: String) {
        self.stringValue = string
        self.intValue = nil
    }
}

extension _PlistKey {

    static let `super` = _PlistKey(string: "super")
}

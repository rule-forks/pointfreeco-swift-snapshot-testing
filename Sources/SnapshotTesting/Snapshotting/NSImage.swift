#if os(macOS)
    public import Cocoa
    // swift-linter:disable:next xctest import
    // REASON: Point-Free's API takes XCTest's types (XCTAttachment, XCTestCase, XCTWaiter); the fork keeps that API.
    import XCTest

    extension Diffing where Value == NSImage {
        public static var image: Diffing { Diffing.image() }

        public static func image(precision: Float = 1, perceptualPrecision: Float = 1) -> Diffing {
            return .diff(
                toData: { NSImagePNGRepresentation($0)! },
                fromData: { NSImage(data: $0)! },
                diffV2: { old, new in
                    guard
                        let message = compare(
                            old,
                            new,
                            precision: precision,
                            perceptualPrecision: perceptualPrecision
                        )
                    else { return nil }
                    let difference = SnapshotTesting.diff(old, new)
                    let oldAttachment = DiffAttachment.data(NSImagePNGRepresentation(old)!, name: "reference.png")
                    let newAttachment = DiffAttachment.data(NSImagePNGRepresentation(new)!, name: "failure.png")
                    let differenceAttachment = DiffAttachment.data(NSImagePNGRepresentation(difference)!, name: "difference.png")
                    return (
                        message,
                        [oldAttachment, newAttachment, differenceAttachment]
                    )
                }
            )
        }
    }

    extension Snapshotting where Value == NSImage, Format == NSImage {
        public static var image: Snapshotting {
            return .image()
        }

        public static func image(precision: Float = 1, perceptualPrecision: Float = 1) -> Snapshotting {
            return .init(
                pathExtension: "png",
                diffing: .image(precision: precision, perceptualPrecision: perceptualPrecision)
            )
        }
    }

    private func NSImagePNGRepresentation(_ image: NSImage) -> Data? {
        guard let cgImage = unsafe image.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
            return nil
        }
        let rep = NSBitmapImageRep(cgImage: cgImage)
        rep.size = image.size
        return rep.representation(using: .png, properties: [:])
    }

    private func compare(
        _ old: NSImage,
        _ new: NSImage,
        precision: Float,
        perceptualPrecision: Float
    )
        -> String?
    {
        guard let oldCgImage = unsafe old.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
            return "Reference image could not be loaded."
        }
        guard let newCgImage = unsafe new.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
            return "Newly-taken snapshot could not be loaded."
        }
        guard newCgImage.width != 0, newCgImage.height != 0 else {
            return "Newly-taken snapshot is empty."
        }
        guard oldCgImage.width == newCgImage.width, oldCgImage.height == newCgImage.height else {
            return "Newly-taken snapshot@\(new.size) does not match reference@\(old.size)."
        }
        guard let oldContext = context(for: oldCgImage), let oldData = unsafe oldContext.data else {
            return "Reference image's data could not be loaded."
        }
        guard let newContext = context(for: newCgImage), let newData = unsafe newContext.data else {
            return "Newly-taken snapshot's data could not be loaded."
        }
        let byteCount = oldContext.height * oldContext.bytesPerRow
        if unsafe memcmp(oldData, newData, byteCount) == 0 { return nil }
        guard
            let pngData = NSImagePNGRepresentation(new),
            let newerCgImage = unsafe NSImage(data: pngData)?.cgImage(
                forProposedRect: nil,
                context: nil,
                hints: nil
            ),
            let newerContext = context(for: newerCgImage),
            let newerData = unsafe newerContext.data
        else {
            return "Newly-taken snapshot's data could not be loaded."
        }
        if unsafe memcmp(oldData, newerData, byteCount) == 0 { return nil }
        if precision >= 1, perceptualPrecision >= 1 {
            return "Newly-taken snapshot does not match reference."
        }
        if perceptualPrecision < 1, #available(macOS 10.13, *) {
            return perceptuallyCompare(
                CIImage(cgImage: oldCgImage),
                CIImage(cgImage: newCgImage),
                pixelPrecision: precision,
                perceptualPrecision: perceptualPrecision
            )
        } else {
            let oldRep = unsafe NSBitmapImageRep(cgImage: oldCgImage).bitmapData!
            let newRep = unsafe NSBitmapImageRep(cgImage: newerCgImage).bitmapData!
            let byteCountThreshold = Int((1 - precision) * Float(byteCount))
            var differentByteCount = 0
            var index = 0
            while index < byteCount {
                defer { index += 1 }
                if unsafe oldRep[index] != newRep[index] {
                    differentByteCount += 1
                }
            }
            if differentByteCount > byteCountThreshold {
                let actualPrecision = 1 - Float(differentByteCount) / Float(byteCount)
                return "Actual image precision \(actualPrecision) is less than required \(precision)"
            }
        }
        return nil
    }

    private func context(for cgImage: CGImage) -> CGContext? {
        guard
            let space = cgImage.colorSpace,
            let context = unsafe CGContext(
                data: nil,
                width: cgImage.width,
                height: cgImage.height,
                bitsPerComponent: cgImage.bitsPerComponent,
                bytesPerRow: cgImage.bytesPerRow,
                space: space,
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            )
        else { return nil }

        context.draw(cgImage, in: CGRect(x: 0, y: 0, width: cgImage.width, height: cgImage.height))
        return context
    }

    private func diff(_ old: NSImage, _ new: NSImage) -> NSImage {
        let oldCiImage = unsafe CIImage(cgImage: old.cgImage(forProposedRect: nil, context: nil, hints: nil)!)
        let newCiImage = unsafe CIImage(cgImage: new.cgImage(forProposedRect: nil, context: nil, hints: nil)!)
        let differenceFilter = CIFilter(name: "CIDifferenceBlendMode")!
        differenceFilter.setValue(oldCiImage, forKey: kCIInputImageKey)
        differenceFilter.setValue(newCiImage, forKey: kCIInputBackgroundImageKey)
        let maxSize = CGSize(
            width: max(old.size.width, new.size.width),
            height: max(old.size.height, new.size.height)
        )
        let rep = NSCIImageRep(ciImage: differenceFilter.outputImage!)
        let difference = NSImage(size: maxSize)
        difference.addRepresentation(rep)
        return difference
    }
#endif

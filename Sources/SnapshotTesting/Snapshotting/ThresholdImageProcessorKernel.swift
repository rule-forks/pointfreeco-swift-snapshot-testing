#if os(iOS) || os(tvOS)
    public import UIKit

    extension Diffing where Value == UIImage {
        public static var image: Diffing { Diffing.image() }

        public static func image(
            precision: Float = 1,
            perceptualPrecision: Float = 1,
            scale: CGFloat? = nil
        ) -> Diffing {
            let imageScale: CGFloat =
                if let scale, scale != 0.0 {
                    scale
                } else {
                    UIScreen.main.scale
                }
            let toData: (UIImage) -> Data = { $0.pngData() ?? emptyImage().pngData() ?? Data() }
            return .diff(
                toData: toData,
                fromData: { data in
                    guard let image = UIImage(data: data, scale: imageScale) else {
                        preconditionFailure("The reference data is not an image.")
                    }
                    return image
                },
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
                    let isEmptyImage = new.size == .zero
                    let referenceAttachment = DiffAttachment.data(toData(old), name: "reference.png")
                    let failureAttachment = DiffAttachment.data(
                        toData(isEmptyImage ? emptyImage() : new),
                        name: "failure.png"
                    )
                    let differenceAttachment = DiffAttachment.data(toData(difference), name: "difference.png")
                    return (
                        message,
                        [referenceAttachment, failureAttachment, differenceAttachment]
                    )
                }
            )
        }

        private static func emptyImage() -> UIImage {
            let label = UILabel(frame: CGRect(x: 0, y: 0, width: 400, height: 80))
            label.backgroundColor = .red
            label.text =
                "Error: No image could be generated for this view as its size was zero. Please set an explicit size in the test."
            label.textAlignment = .center
            label.numberOfLines = 3
            return UIImage.from(label)
        }
    }

    extension Snapshotting where Value == UIImage, Format == UIImage {
        public static var image: Snapshotting {
            return .image()
        }

        public static func image(
            precision: Float = 1,
            perceptualPrecision: Float = 1,
            scale: CGFloat? = nil
        ) -> Snapshotting {
            return .init(
                pathExtension: "png",
                diffing: .image(
                    precision: precision,
                    perceptualPrecision: perceptualPrecision,
                    scale: scale
                )
            )
        }
    }

    private let imageContextColorSpace = CGColorSpace(name: CGColorSpace.sRGB)
    private let imageContextBitsPerComponent = 8
    private let imageContextBytesPerPixel = 4

    private func compare(
        _ old: UIImage,
        _ new: UIImage,
        precision: Float,
        perceptualPrecision: Float
    )
        -> String?
    {
        guard let oldCgImage = old.cgImage else {
            return "Reference image could not be loaded."
        }
        guard let newCgImage = new.cgImage else {
            return "Newly-taken snapshot could not be loaded."
        }
        guard newCgImage.width != 0, newCgImage.height != 0 else {
            return "Newly-taken snapshot is empty."
        }
        guard oldCgImage.width == newCgImage.width, oldCgImage.height == newCgImage.height else {
            return "Newly-taken snapshot@\(new.size) does not match reference@\(old.size)."
        }
        let pixelCount = oldCgImage.width * oldCgImage.height
        let byteCount = imageContextBytesPerPixel * pixelCount
        var oldBytes = [UInt8](repeating: 0, count: byteCount)
        guard let oldData = context(for: oldCgImage, data: &oldBytes)?.data else {
            return "Reference image's data could not be loaded."
        }
        if let newContext = context(for: newCgImage), let newData = newContext.data {
            if memcmp(oldData, newData, byteCount) == 0 { return nil }
        }
        var newerBytes = [UInt8](repeating: 0, count: byteCount)
        guard
            let pngData = new.pngData(),
            let newerCgImage = UIImage(data: pngData)?.cgImage,
            let newerContext = context(for: newerCgImage, data: &newerBytes),
            let newerData = newerContext.data
        else {
            return "Newly-taken snapshot's data could not be loaded."
        }
        if memcmp(oldData, newerData, byteCount) == 0 { return nil }
        if precision >= 1, perceptualPrecision >= 1 {
            return "Newly-taken snapshot does not match reference."
        }
        if perceptualPrecision < 1, #available(iOS 11.0, tvOS 11.0, *) {
            return perceptuallyCompare(
                CIImage(cgImage: oldCgImage),
                CIImage(cgImage: newCgImage),
                pixelPrecision: precision,
                perceptualPrecision: perceptualPrecision
            )
        } else {
            let byteCountThreshold = Int((1 - precision) * Float(byteCount))
            var differentByteCount = 0
            var index = 0
            while index < byteCount {
                defer { index += 1 }
                if oldBytes[index] != newerBytes[index] {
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

    private func context(for cgImage: CGImage, data: UnsafeMutableRawPointer? = nil) -> CGContext? {
        let bytesPerRow = cgImage.width * imageContextBytesPerPixel
        guard
            let colorSpace = imageContextColorSpace,
            let context = CGContext(
                data: data,
                width: cgImage.width,
                height: cgImage.height,
                bitsPerComponent: imageContextBitsPerComponent,
                bytesPerRow: bytesPerRow,
                space: colorSpace,
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            )
        else { return nil }

        context.draw(cgImage, in: CGRect(x: 0, y: 0, width: cgImage.width, height: cgImage.height))
        return context
    }

    private func diff(_ old: UIImage, _ new: UIImage) -> UIImage {
        normalizedComponentDiff(old, new)
            ?? blendModeDiff(old, new)
    }

    private func blendModeDiff(_ old: UIImage, _ new: UIImage) -> UIImage {
        let width = max(old.size.width, new.size.width)
        let height = max(old.size.height, new.size.height)
        let scale = max(old.scale, new.scale)
        UIGraphicsBeginImageContextWithOptions(CGSize(width: width, height: height), true, scale)
        new.draw(at: .zero)
        old.draw(at: .zero, blendMode: .difference, alpha: 1)
        guard let differenceImage = UIGraphicsGetImageFromCurrentImageContext() else {
            preconditionFailure("No image in the current graphics context.")
        }
        UIGraphicsEndImageContext()
        return differenceImage
    }

    private func normalizedComponentDiff(_ old: UIImage, _ new: UIImage) -> UIImage? {
        guard let oldCgImage = old.cgImage,
            let pngData = new.pngData(),
            let newCgImage = UIImage(data: pngData)?.cgImage,
            oldCgImage.width == newCgImage.width,
            oldCgImage.height == newCgImage.height,
            let oldData = oldCgImage.dataProvider?.data,
            let newData = newCgImage.dataProvider?.data
        else {
            return nil
        }

        guard let outputColorSpace = CGColorSpace(name: CGColorSpace.linearGray),
            let outputFormat = vImage_CGImageFormat(
                bitsPerComponent: imageContextBitsPerComponent,
                bitsPerPixel: imageContextBitsPerComponent,
                colorSpace: outputColorSpace,
                bitmapInfo: .init()
            )
        else {
            return nil
        }

        let width = oldCgImage.width
        let height = oldCgImage.height
        let pixelCount = width * height
        let scale = old.scale

        guard let oldBytes = unsafe CFDataGetBytePtr(oldData), let newBytes = unsafe CFDataGetBytePtr(newData) else {
            return nil
        }
        var diffBytes = [UInt8](repeating: 0, count: pixelCount)

        var index = 0
        while index < pixelCount {
            defer { index += 1 }
            let pixelOffset = index * imageContextBytesPerPixel

            let rOld = Int16(oldBytes[pixelOffset])
            let gOld = Int16(oldBytes[pixelOffset + 1])
            let bOld = Int16(oldBytes[pixelOffset + 2])
            let aOld = Int16(oldBytes[pixelOffset + 3])

            let rNew = Int16(newBytes[pixelOffset])
            let gNew = Int16(newBytes[pixelOffset + 1])
            let bNew = Int16(newBytes[pixelOffset + 2])
            let aNew = Int16(newBytes[pixelOffset + 3])

            let rDiff = abs(rOld - rNew)
            let gDiff = abs(gOld - gNew)
            let bDiff = abs(bOld - bNew)
            let aDiff = abs(aOld - aNew)

            let maxDiff = max(rDiff, gDiff, bDiff, aDiff)
            diffBytes[index] = UInt8(maxDiff)
        }

        let outputCgImage: CGImage? = diffBytes.withUnsafeMutableBytes { diffPtr in
            var diffBuffer = vImage_Buffer(
                data: diffPtr.baseAddress,
                height: vImagePixelCount(height),
                width: vImagePixelCount(width),
                rowBytes: width
            )

            do {
                var normalizedBuffer = try vImage_Buffer(
                    width: width,
                    height: height,
                    bitsPerPixel: UInt32(imageContextBitsPerComponent)
                )
                defer { normalizedBuffer.free() }

                let error = vImageContrastStretch_Planar8(
                    &diffBuffer,
                    &normalizedBuffer,
                    vImage_Flags(kvImageNoFlags)
                )

                let buffer = error == kvImageNoError ? normalizedBuffer : diffBuffer

                return try buffer.createCGImage(format: outputFormat)
            } catch {
                return nil
            }
        }

        guard let outputCgImage else { return nil }

        return UIImage(cgImage: outputCgImage, scale: scale, orientation: .up)
    }
#endif

#if os(iOS) || os(tvOS) || os(macOS)
    import Accelerate.vImage
    public import CoreImage.CIKernel
    import MetalPerformanceShaders

    @available(iOS 10.0, tvOS 10.0, macOS 10.13, *)
    func perceptuallyCompare(
        _ old: CIImage,
        _ new: CIImage,
        pixelPrecision: Float,
        perceptualPrecision: Float
    ) -> String? {
        let deltaOutputImage = old.applyingLabDeltaE(new)
        let context = CIContext(options: [.workingColorSpace: NSNull(), .outputColorSpace: NSNull()])
        let deltaThreshold = (1 - perceptualPrecision) * 100
        let actualPixelPrecision: Float
        var maximumDeltaE: Float = 0

        if ThresholdImageProcessorKernel.isSupported {
            guard
                let thresholdOutputImage = deltaOutputImage.applyingThreshold(deltaThreshold),
                let averagePixel = thresholdOutputImage.applyingAreaAverage().renderSingleValue(in: context)
            else {
                return "Newly-taken snapshot's data could not be processed."
            }
            actualPixelPrecision = 1 - averagePixel
            if actualPixelPrecision < pixelPrecision {
                maximumDeltaE = deltaOutputImage.applyingAreaMaximum().renderSingleValue(in: context) ?? 0
            }
        } else {
            guard let buffer = unsafe deltaOutputImage.render(in: context) else {
                return "Newly-taken snapshot could not be processed."
            }
            defer { unsafe buffer.free() }
            var failingPixelCount: Int = 0
            let componentStride = MemoryLayout<Float>.stride
            var line = 0
            while unsafe line < buffer.height {
                defer { line += 1 }
                let lineOffset = unsafe buffer.rowBytes * line
                var column = 0
                while unsafe column < buffer.width {
                    defer { column += 1 }
                    let byteOffset = lineOffset + column * componentStride
                    let deltaE = unsafe buffer.data.load(fromByteOffset: byteOffset, as: Float.self)
                    if deltaE > deltaThreshold {
                        failingPixelCount += 1
                        if deltaE > maximumDeltaE {
                            maximumDeltaE = deltaE
                        }
                    }
                }
            }
            let failingPixelPercent =
                Float(failingPixelCount)
                / Float(deltaOutputImage.extent.width * deltaOutputImage.extent.height)
            actualPixelPrecision = 1 - failingPixelPercent
        }

        guard actualPixelPrecision < pixelPrecision else { return nil }
        let minimumPerceptualPrecision = 1 - min(maximumDeltaE / 100, 1)
        return """
            The percentage of pixels that match \(actualPixelPrecision) is less than required \(pixelPrecision)
            The lowest perceptual color precision \(minimumPerceptualPrecision) is less than required \(perceptualPrecision)
            """
    }

    extension CIImage {
        func applyingLabDeltaE(_ other: CIImage) -> CIImage {
            applyingFilter("CILabDeltaE", parameters: ["inputImage2": other])
        }

        func applyingThreshold(_ threshold: Float) -> CIImage? {
            do {
                return try ThresholdImageProcessorKernel.apply(
                    withExtent: extent,
                    inputs: [self],
                    arguments: [ThresholdImageProcessorKernel.inputThresholdKey: threshold]
                )
            } catch {
                return nil
            }
        }

        func applyingAreaAverage() -> CIImage {
            applyingFilter("CIAreaAverage", parameters: [kCIInputExtentKey: CIVector(cgRect: extent)])
        }

        func applyingAreaMaximum() -> CIImage {
            applyingFilter("CIAreaMaximum", parameters: [kCIInputExtentKey: CIVector(cgRect: extent)])
        }

        func renderSingleValue(in context: CIContext) -> Float? {
            guard let buffer = unsafe render(in: context) else { return nil }
            defer { unsafe buffer.free() }
            return unsafe buffer.data.load(fromByteOffset: 0, as: Float.self)
        }

        func render(in context: CIContext, format: CIFormat = CIFormat.Rh) -> vImage_Buffer? {
            do {
                var buffer16 = try unsafe vImage_Buffer(
                    width: Int(extent.width),
                    height: Int(extent.height),
                    bitsPerPixel: 16
                )
                defer { unsafe buffer16.free() }
                unsafe context.render(
                    self,
                    toBitmap: buffer16.data,
                    rowBytes: buffer16.rowBytes,
                    bounds: extent,
                    format: format,
                    colorSpace: nil
                )
                var buffer32 = try unsafe vImage_Buffer(
                    width: Int(buffer16.width),
                    height: Int(buffer16.height),
                    bitsPerPixel: 32
                )
                guard unsafe vImageConvert_Planar16FtoPlanarF(&buffer16, &buffer32, 0) == kvImageNoError
                else { return nil }
                return unsafe buffer32
            } catch {
                return nil
            }
        }
    }

    @available(iOS 10.0, tvOS 10.0, macOS 10.13, *)
    final class ThresholdImageProcessorKernel: CIImageProcessorKernel {

        override static func process(
            with inputs: [any CIImageProcessorInput]?,
            arguments: [String: Any]?,
            output: any CIImageProcessorOutput
        ) throws {
            guard
                let device,
                let commandBuffer = output.metalCommandBuffer,
                let input = inputs?.first,
                let sourceTexture = input.metalTexture,
                let destinationTexture = output.metalTexture,
                let thresholdValue = arguments?[inputThresholdKey] as? Float
            else {
                return
            }

            let threshold = unsafe MPSImageThresholdBinary(
                device: device,
                thresholdValue: thresholdValue,
                maximumValue: 1.0,
                linearGrayColorTransform: nil
            )

            threshold.encode(
                commandBuffer: commandBuffer,
                sourceTexture: sourceTexture,
                destinationTexture: destinationTexture
            )
        }
    }

    @available(iOS 10.0, tvOS 10.0, macOS 10.13, *)
    extension ThresholdImageProcessorKernel {
        static let inputThresholdKey = "thresholdValue"
        static let device = MTLCreateSystemDefaultDevice()

        static var isSupported: Bool {
            guard let device else {
                return false
            }
            #if targetEnvironment(simulator)
                guard #available(iOS 14.0, tvOS 14.0, *) else {
                    return false
                }
            #endif
            return MPSSupportsMTLDevice(device)
        }
    }
#endif

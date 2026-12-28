@_exported import CoreML
public class VNRequest { public init() {}; public var usesCPUOnly = false }
public class VNObservation {}
public class VNImageBasedRequest: VNRequest { public override init() {} }
public class VNClassificationObservation: VNObservation { public var identifier: String { "" }; public var confidence: Float { 0 } }
public class VNRecognizedText { public var string: String { "" } }
public class VNRecognizedTextObservation: VNObservation { public func topCandidates(_ n: Int) -> [VNRecognizedText] { [] } }
public enum VNElementType { case unknown, float, double }
public class VNFeaturePrintObservation: VNObservation { public var elementType: VNElementType { .float }; public var elementCount: Int { 0 }; public var data: Data { Data() } }
public class VNClassifyImageRequest: VNImageBasedRequest { public override init() {}; public var results: [VNClassificationObservation]? { nil } }
public enum VNRequestTextRecognitionLevel { case accurate, fast }
public class VNRecognizeTextRequest: VNImageBasedRequest { public override init() {}; public var recognitionLevel: VNRequestTextRecognitionLevel = .accurate; public var recognitionLanguages: [String] = []; public var usesLanguageCorrection = true; public var results: [VNRecognizedTextObservation]? { nil } }
public class VNGenerateImageFeaturePrintRequest: VNImageBasedRequest { public override init() {}; public var results: [VNFeaturePrintObservation]? { nil } }
public class VNCoreMLModel { public init(for: MLModel) throws {} }
public class VNCoreMLFeatureValueObservation: VNObservation { public var featureValue: MLFeatureValue { fatalError() } }
public enum VNImageCropAndScaleOption { case centerCrop, scaleFit, scaleFill }
public class VNCoreMLRequest: VNImageBasedRequest { public init(model: VNCoreMLModel) {}; public var imageCropAndScaleOption: VNImageCropAndScaleOption = .centerCrop; public var results: [Any]? { nil } }
public struct VNImageOption: Hashable {}
public class VNImageRequestHandler { public init(cgImage: CGImage, options: [VNImageOption: Any] = [:]) {}; public func perform(_ r: [VNRequest]) throws {} }

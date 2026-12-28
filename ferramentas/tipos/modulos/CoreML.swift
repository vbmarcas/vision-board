@_exported import UIKit
public class MLMultiArray { public var count: Int { 0 }; public subscript(i: Int) -> NSNumber { 0 } }
public class MLFeatureValue { public var multiArrayValue: MLMultiArray? { nil } }
public enum MLComputeUnits { case cpuOnly, all, cpuAndGPU, cpuAndNeuralEngine }
public class MLModelConfiguration { public init() {}; public var computeUnits: MLComputeUnits = .all }
public class MLModel { public init(contentsOf: URL, configuration: MLModelConfiguration) throws {}; public class func compileModel(at: URL) throws -> URL { at } }

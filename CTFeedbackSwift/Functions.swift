//
// Created by 和泉田 領一 on 2017/09/07.
// Copyright (c) 2017 CAPH TECH. All rights reserved.
//

import UIKit
import MobileCoreServices
import AVFoundation

func CTLocalizedString(_ key: String) -> String {
    #if SWIFT_PACKAGE && swift(>=5.3)
    let bundles: [Bundle] = [Bundle.main, Bundle.feedbackBundle, Bundle.module]
    #else
    let bundles: [Bundle] = [Bundle.main, Bundle.feedbackBundle]
    #endif

    for bundle in bundles {
        let string = NSLocalizedString(key,
                                       tableName: "CTFeedbackLocalizable",
                                       bundle: bundle,
                                       comment: "")
        if key != string { return string }
    }
    return key
}

/// Returns true if the host app's Info.plist contains a non-empty value for the given usage description key.
/// Accessing a protected resource without its usage description terminates the app, so check this beforehand.
func hasUsageDescription(_ key: String) -> Bool {
    guard let value = Bundle.main.object(forInfoDictionaryKey: key) as? String else { return false }
    return !value.isEmpty
}

func getMediaFromImagePickerInfo(_ info: [String : Any]) -> Media? {
    let imageType = kUTTypeImage as String
    let movieType = kUTTypeMovie as String

    switch info[convertFromUIImagePickerControllerInfoKey(UIImagePickerController.InfoKey.mediaType)] as? String {
    case imageType?:
        guard let image = info[convertFromUIImagePickerControllerInfoKey(UIImagePickerController.InfoKey.originalImage)] as? UIImage
            else { return .none }
        return .image(image)
    case movieType?:
        guard let url = info[convertFromUIImagePickerControllerInfoKey(UIImagePickerController.InfoKey.mediaURL)] as? URL else { return .none }
        return getMediaFromURL(url)
    default:
        return .none
    }
}

func getMediaFromURL(_ url: URL) -> Media? {
    let asset     = AVURLAsset(url: url)
    let generator = AVAssetImageGenerator(asset: asset)
    generator.appliesPreferredTrackTransform = true
    let time = CMTimeMake(value: 1, timescale: 1)
    guard let cgImage = try? generator.copyCGImage(at: time, actualTime: .none)
        else { return .none }
    return .video(UIImage(cgImage: cgImage), url)
}

func push<Item>(_ item: Item?) -> (((Item) -> ()) -> ())? {
    guard let item = item else { return .none }
    return { closure in closure(item) }
}

// Helper function inserted by Swift 4.2 migrator.
fileprivate func convertFromUIImagePickerControllerInfoKey(_ input: UIImagePickerController.InfoKey) -> String {
	return input.rawValue
}

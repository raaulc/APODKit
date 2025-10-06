import Foundation

protocol APODCacheProtocol {
    func save(apod: APOD, imageData: Data?, isToday: Bool) throws
    func load(isToday: Bool) throws -> (apod: APOD, imageData: Data?)
    func clear() throws
}

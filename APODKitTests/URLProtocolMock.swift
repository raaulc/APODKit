import Foundation

class URLProtocolMock: URLProtocol {
    static var mockResponses: [URL: MockResponse] = [:]
    static var mockError: Error?
    
    struct MockResponse {
        let data: Data?
        let response: URLResponse?
        let error: Error?
    }
    
    override class func canInit(with request: URLRequest) -> Bool {
        return true
    }
    
    override class func canonicalRequest(for request: URLRequest) -> URLRequest {
        return request
    }
    
    override func startLoading() {
        guard let url = request.url else {
            client?.urlProtocol(self, didFailWithError: URLError(.badURL))
            return
        }
        
        if let mockResponse = Self.mockResponses[url] {
            if let error = mockResponse.error {
                client?.urlProtocol(self, didFailWithError: error)
            } else {
                if let response = mockResponse.response {
                    client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
                }
                if let data = mockResponse.data {
                    client?.urlProtocol(self, didLoad: data)
                }
                client?.urlProtocolDidFinishLoading(self)
            }
            return
        }
        
        if let error = Self.mockError {
            client?.urlProtocol(self, didFailWithError: error)
            return
        }
        
        let response = HTTPURLResponse(url: url, statusCode: 200, httpVersion: nil, headerFields: nil)
        client?.urlProtocol(self, didReceive: response!, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Data())
        client?.urlProtocolDidFinishLoading(self)
    }
    
    override func stopLoading() {}
    
    static func mockResponse(for url: URL, data: Data?, response: URLResponse?, error: Error?) {
        mockResponses[url] = MockResponse(data: data, response: response, error: error)
    }
    
    static func mockError(_ error: Error) {
        mockError = error
    }
    
    static func reset() {
        mockResponses.removeAll()
        mockError = nil
    }
}

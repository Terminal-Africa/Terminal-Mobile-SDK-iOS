import Foundation

/**
 The Network Service makes making API calls easier by creating the requests and handling the responses. You can create an instance of it or extend it in your Remote classes.
 */
class NetworkService {
    
    /// Base url to use to make requests to routes
    private let baseUrl: String
    
    /// The bearer token for API access. Usually access token or a secret/public key. 'Bearer' is added for you so you need only provide the key/token.
    private let bearerToken: String
    
    /// Identifier for the app using the TShipSDK
    private let appIdentifier: String
    
    /// Initialises the NetworkService with the baseUrl
    /// - Parameters:
    ///  - baseUrl: Base url to use to make requests to routes
    ///  - bearerToken: The bearer token for API access. Usually access token or a secret/public key. 'Bearer' is added for you so you need only provide the key/token.
    init(baseUrl: String, bearerToken: String, appIdentifier: String) {
        self.baseUrl = baseUrl
        self.bearerToken = bearerToken
        self.appIdentifier = appIdentifier
    }
    
    func reRequest<QueryParams: Encodable, RequestBody: Encodable, ResponseBody: Decodable>(
        route: Route,
        method: Method,
        queryParameters: QueryParams? = nil as String?,
        requestBody: RequestBody? = nil as String?,
        runCompletionOnUIThread: Bool,
        completion: @escaping(Result<ResponseBody, Error>) -> Void
    ){
        request(route: route, method: method, queryParameters: queryParameters?.toDict(), requestBody: requestBody?.toDict(), runCompletionOnUIThread: runCompletionOnUIThread, completion: completion)
    }
    
    /// Creates and starts an API request.
    /// - Parameters:
    ///   - route: The path the the resource in the backend.
    ///   - method: Type of request to be made.
    ///   - queryParameters: Query parameters you need to pass to the backend.
    ///   - requestBody: Request body you need to pass to the backend.
    ///   - runCompletionOnUIThread: Boolean indicating whether the completion handler should be run on the UI or background thread.
    ///   - completion: The completion handler to call, passing along the response status and response data.
    /// - Returns: The running session task, or `nil` if the request URL could not be created.
    func request<T: Decodable>(
        route: Route,
        method: Method,
        queryParameters: [String: Any]? = nil,
        requestBody: [String: Any]? = nil,
        runCompletionOnUIThread: Bool,
        completion: @escaping(Result<T, Error>) -> Void
    ) -> URLSessionTask? {
        guard let request = createRequest(route: route, method: method, bearerToken: bearerToken, queryParameters: queryParameters, requestBody: requestBody) else {
            completion(.failure(TShipSDKError.unknownError))
            return nil
        }
//        print("request is \(requestBody as AnyObject)")
        
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            self.runInBackgroundOrUIThread(runOnUIThread: runCompletionOnUIThread) {
                if let data = data {
                    let response = String(data: data, encoding: .utf8) ?? "Could not stringify our data"
//                    print(response)
                } else {
                    print("No data returned")
                }
                self.handleResponse(response: response, data: data, completion: completion)
            }
        }
        
        task.resume()
        
        return task
    }
    
    /// Creates a URL request without starting it.
    /// - Parameters:
    ///   - route: The path the the resource in the backend.
    ///   - method: Type of request to be made.
    ///   - bearerToken: The bearer token for API access. Usually access token or a secret/public key. 'Bearer' is added for you so you need only provide the key/token.
    ///   - queryParameters: Query parameters you need to pass to the backend.
    ///   - requestBody: Request body you need to pass to the backend.
    /// - Returns: The configured URL request, or `nil` when the route cannot form a valid URL.
    private func createRequest(route: Route,
                               method: Method,
                               bearerToken: String? = nil,
                               queryParameters: [String: Any]? = nil,
                               requestBody: [String: Any]? = nil) -> URLRequest? {
        let urlString = baseUrl + route.description
        guard let url = urlString.asUrl else { return nil }
        var urlRequest = URLRequest(url: url)
        urlRequest.addValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.httpMethod = method.rawValue
        
        if let bearerToken = bearerToken {
            urlRequest.addValue("Bearer \(bearerToken)", forHTTPHeaderField: "Authorization")
        }
        
        urlRequest.addValue(appIdentifier, forHTTPHeaderField: "mobile-auth")
        
        if let parameters = queryParameters {
            var urlComponent = URLComponents(string: urlString)
            urlComponent?.queryItems = parameters.map {
                let value = $1
                if let isLikedCF = value as CFTypeRef?,
                    CFGetTypeID(isLikedCF) == CFBooleanGetTypeID()
                {
                    if let value = value as? Bool {
                        if value {
                            return URLQueryItem(name: $0, value: "true")
                        }else{
                            return URLQueryItem(name: $0, value: "false")
                        }
                    }
                    return URLQueryItem(name: $0, value: "\($1)")
                }else{
                    return URLQueryItem(name: $0, value: "\($1)")
                }
            }
            urlRequest.url = urlComponent?.url
        }
        
        if let body = requestBody {
            let bodyData = try? JSONSerialization.data(withJSONObject: body, options: [])
            urlRequest.httpBody = bodyData
        }
        
        return urlRequest
    }
    
    /// This function converts any class that comforms to the Codable protocol to a dictionary, which can then be used to make API requests
    func codableClassToDict<RequestModel: Encodable>(model: RequestModel?) -> [String : AnyObject]? {
        var object: [String : AnyObject] = [String : AnyObject]()
        do {
            if let dataFromObject = try? JSONEncoder().encode(model) {
                object = try JSONSerialization.jsonObject(with: dataFromObject, options: []) as! [String : AnyObject]
            }
        } catch (let error) {
            print("\nError Encoding Parameter Model Object \n \(error.localizedDescription)\n")
        }
        return object
    }

    
    /// Decodes successful responses and maps API failures to ``TShipSDKError``.
    ///
    /// Client-error (4xx) responses are decoded as ``TShipResponseWithoutData`` so the
    /// server-provided message is preserved.
    /// - Parameters:
    ///   - response: The response  gotten from running URLSession.dataTask or .data.
    ///   - data: Data gotten from running URLSession.dataTask or .data.
    ///   - completion: The completion handler to call, passing along the response status and response data.
    private func handleResponse<T: Decodable>(response: URLResponse?, data: Data?,
                                              completion: (Result<T, Error>) -> Void) {
        guard let response = response else {
            completion(.failure(TShipSDKError.unknownError))
            return
        }
        
        switch((response as? HTTPURLResponse)?.statusCode){
        case HttpStatusCode.OK.rawValue, HttpStatusCode.CREATED.rawValue:
            
            if let data = data {
                let decoder = JSONDecoder()
                
                do {
                    try decoder.decode(T.self, from: data)
                } catch {
                    let dat = error as? DecodingError
                    print(dat.debugDescription)
                    print(error.localizedDescription)
                }
                
                guard let response = try? decoder.decode(T.self, from: data) else {
                    completion(.failure(TShipSDKError.errorDecoding))
                    return
                }
                completion(.success(response))
            }else{
                completion(.failure(TShipSDKError.unknownError))
            }
            
        case .some(HttpStatusCode.BAD_REQUEST.rawValue..<500):
            
            if let data = data {
                let decoder = JSONDecoder()
                guard let response = try? decoder.decode(TShipResponseWithoutData.self, from: data), !response.message.isEmpty else {
                    completion(.failure(TShipSDKError.unknownError))
                    return
                }
                if let code = response.code, code.hasPrefix("SIGNATURE_") || code.hasPrefix("POD_") {
                    completion(.failure(TShipServiceError(code: code, message: response.message)))
                } else {
                    completion(.failure(TShipSDKError.serverError(response.message)))
                }
            }else{
                completion(.failure(TShipSDKError.unknownError))
            }
            
//        case HttpStatusCode.INVALID_TOKEN.rawValue:
//            
////            if let data = data {
////                let decoder = JSONDecoder()
////                guard let response = try? decoder.decode(TShipResponseWithoutData.self, from: data) else {
////                    completion(.failure(TShipSDKError.errorDecoding))
////                    return
////                }
////                completion(.failure(TShipSDKError.serverError(response.message)))
////            }else{
//                completion(.failure(TShipSDKError.invalidTokenError))
////            }
            
        default:
            completion(.failure(TShipSDKError.unknownError))
            
        }
        
    }
    
    func runInBackgroundOrUIThread(runOnUIThread: Bool, toRun: @escaping() -> Void){
        if runOnUIThread {
            DispatchQueue.main.async {
                toRun()
            }
        }else{
            toRun()
        }
    }
    
}

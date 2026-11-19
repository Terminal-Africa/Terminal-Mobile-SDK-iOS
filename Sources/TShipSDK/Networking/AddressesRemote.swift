/// Remote class that provides functions to make requests to the address route.

import Foundation
class AddresssesRemote: NetworkService {
    
    /// This creates an Address on the TShip API.
    /// - Parameters:
    ///   - request: Request body with details used to create Address.
    ///   - runCompletionOnUIThread: Boolean indicating whether the completion handler should be run on the UI or background thread.
    ///   - completion: The completion handler to call, passing along the response status and response data.
    func createAddress(request: AddressRequest, runCompletionOnUIThread: Bool, completion: @escaping(Result<Address, Error>) -> Void){
        self.request(route: Route.address(), method: Method.post, requestBody: request.build(), runCompletionOnUIThread: runCompletionOnUIThread) {
            (result: Result<GenericTShipResponse<Address>, Error>) in
            switch(result) {
            case .success(let response):
                completion(.success(response.data))
            case .failure(let error):
                completion(.failure(error))
            }
            
        }
    }
    
    /// This fetches an Address previously created on the TShip API.
    /// - Parameters:
    ///   - addressId: Unique id used to identify the address.
    ///   - runCompletionOnUIThread: Boolean indicating whether the completion handler should be run on the UI or background thread.
    ///   - completion: The completion handler to call, passing along the response status and response data.
    func getAddress(addressId: String, runCompletionOnUIThread: Bool, completion: @escaping(Result<Address, Error>) -> Void){
        self.request(route: Route.address(addressId), method: Method.get, runCompletionOnUIThread: runCompletionOnUIThread) {
            (result: Result<GenericTShipResponse<Address>, Error>) in
            switch(result) {
            case .success(let response):
                completion(.success(response.data))
            case .failure(let error):
                completion(.failure(error))
            }
            
        }
    }
    
    /// This function fetches an Address previously created on the TShip API.
    /// - Parameters:
    ///   - request: Should contain the query parameters for paginating through the Addresses. This should be created with the PaginatedRequestBuilder class.
    ///   - runCompletionOnUIThread: Boolean indicating whether the completion handler should be run on the UI or background thread.
    ///   - completion: The completion handler to call, passing along the response status and response data.
    func getAddresses(request: [String: Any], runCompletionOnUIThread: Bool, completion: @escaping(Result<GetAddressResponseData, Error>) -> Void) -> URLSessionTask?{
        return self.request(route: Route.address(), method: Method.get, queryParameters: request,runCompletionOnUIThread: runCompletionOnUIThread) {
            (result: Result<GenericTShipResponse<GetAddressResponseData>, Error>) in
            switch(result) {
            case .success(let response):
                completion(.success(response.data))
            case .failure(let error):
                completion(.failure(error))
            }
            
        }
    }
    
    /// This updates an Address previously created on the TShip API.
    /// - Parameters:
    ///   - addressId: Unique id used to identify the address.
    ///   - request: Request body with the Address details you want to update.
    ///   - runCompletionOnUIThread: Boolean indicating whether the completion handler should be run on the UI or background thread.
    ///   - completion: The completion handler to call, passing along the response status and response data.
    func updateAddress(addressId: String, request: AddressRequest, runCompletionOnUIThread: Bool, completion: @escaping(Result<Address, Error>) -> Void){
        self.request(route: Route.address(addressId), method: Method.put, requestBody: request.build(), runCompletionOnUIThread: runCompletionOnUIThread) {
            (result: Result<GenericTShipResponse<Address>, Error>) in
            switch(result) {
            case .success(let response):
                completion(.success(response.data))
            case .failure(let error):
                completion(.failure(error))
            }
            
        }
    }
   
    /// This sets an Address previously created on the TShip API as the default address.
    /// - Parameters:
    ///   - addressId: Unique id used to identify the address.   
    ///   - request: Request body with the Address details you want to update.
    ///   - runCompletionOnUIThread: Boolean indicating whether the completion handler should be run on the UI or background thread.
    ///   - completion: The completion handler to call, passing along the response status and response data.
    func setDefaultAddress(addressId: String, runCompletionOnUIThread: Bool, completion: @escaping(Result<Address, Error>) -> Void){
        self.request(route: Route.defaultAddress, method: Method.post, requestBody: [ "address_id": addressId ], runCompletionOnUIThread: runCompletionOnUIThread) {
            (result: Result<GenericTShipResponse<Address>, Error>) in
            switch(result) {
            case .success(let response):
                completion(.success(response.data))
            case .failure(let error):
                completion(.failure(error))
            }
            
        }
    }
    
    /// This gets the Address previously created on the TShip API as the default address.
    /// - Parameters:
    ///   - runCompletionOnUIThread: Boolean indicating whether the completion handler should be run on the UI or background thread.
    ///   - completion: The completion handler to call, passing along the response status and response data.
    func getDefaultAddress(runCompletionOnUIThread: Bool, completion: @escaping(Result<Address, Error>) -> Void){
        self.request(route: Route.defaultAddress, method: Method.get, runCompletionOnUIThread: runCompletionOnUIThread) {
            (result: Result<GenericTShipResponse<Address>, Error>) in
            switch(result) {
            case .success(let response):
                completion(.success(response.data))
            case .failure(let error):
                completion(.failure(error))
            }
            
        }
    }
    
    /// This verifies the sender at an existing Nigerian Address with their NIN.
    /// - Parameters:
    ///   - addressId: Unique id used to identify the address.
    ///   - nin: The sender's National Identification Number.
    ///   - runCompletionOnUIThread: Boolean indicating whether the completion handler should be run on the UI or background thread.
    ///   - completion: The completion handler to call, passing along the response status and response data.
    func verifyNIN(addressId: String, nin: String, runCompletionOnUIThread: Bool, completion: @escaping(Result<VerifyNINResult, Error>) -> Void){
        let request = VerifyNINRequest(nin: AddressRequest.normalizeNIN(nin))
        self.request(route: Route.verifyNIN(addressId: addressId), method: Method.post, requestBody: request.toDict(), runCompletionOnUIThread: runCompletionOnUIThread) {
            (result: Result<VerifyNINResponse, Error>) in
            switch(result) {
            case .success(let response):
                completion(.success(response.result))
            case .failure(let error):
                completion(.failure(error))
            }
            
        }
    }
    
    /// Checks a saved address with the carrier without changing it.
    func validateAddress(addressId: String, runCompletionOnUIThread: Bool, completion: @escaping(Result<AddressValidationResponse, Error>) -> Void){
        // The API expects a JSON body on this POST, even an empty one.
        self.request(route: Route.validateAddress(addressId: addressId), method: Method.post, requestBody: [:], runCompletionOnUIThread: runCompletionOnUIThread) {
            (result: Result<GenericTShipResponse<AddressValidationResponse>, Error>) in
            switch(result) {
            case .success(let response):
                completion(.success(response.data))
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    
    /// Records the customer's answer to an address check and returns the saved address.
    func setAddressValidationChoice(addressId: String, choice: AddressValidationChoice, runCompletionOnUIThread: Bool, completion: @escaping(Result<Address, Error>) -> Void){
        self.request(route: Route.addressValidationChoice(addressId: addressId), method: Method.post, requestBody: AddressValidationChoiceRequest(choice: choice).toDict(), runCompletionOnUIThread: runCompletionOnUIThread) {
            (result: Result<GenericTShipResponse<Address>, Error>) in
            switch(result) {
            case .success(let response):
                completion(.success(response.data))
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    
    /// This deletes an Address previously created on the TShip API.
    /// - Parameters:
    ///   - addressId: Unique id used to identify the address.
    ///   - runCompletionOnUIThread: Boolean indicating whether the completion handler should be run on the UI or background thread.
    ///   - completion: The completion handler to call, passing along the response status and response data.
    func deleteAddress(addressId: String, runCompletionOnUIThread: Bool, completion: @escaping(Result<EmptyTShipResponse, Error>) -> Void){
        self.request(route: Route.address(addressId), method: Method.delete, runCompletionOnUIThread: runCompletionOnUIThread) {
            (result: Result<EmptyTShipResponse, Error>) in
            switch(result) {
            case .success(let response):
                completion(.success(response))
            case .failure(let error):
                completion(.failure(error))
            }
            
        }
    }
    
}

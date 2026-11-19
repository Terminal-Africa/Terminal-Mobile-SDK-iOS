/// Extensions for Address remote methods on TshipSDK

import Foundation
public extension TShipSDK {
    
    /// This function creates an Address on the TShip API.
    /// - Parameters:
    ///   - request: Request body with details used to create Address. This should be created with the AddressRequestBuilder class.
    ///   - runCompletionOnUIThread: Boolean indicating whether the completion handler should be run on the UI or background thread.
    ///   - completion: The completion handler to call, passing along the response status and the newly created Address if no error occurred.
    func createAddress(request: AddressRequest, runCompletionOnUIThread: Bool = true, completion: @escaping(Result<Address, Error>) -> Void){
        addressesRemote.createAddress(request: request, runCompletionOnUIThread: runCompletionOnUIThread, completion: completion)
    }
    
    /// This function fetches details of an  Address on the TShip API.
    /// - Parameters:
    ///   - addressId: Unique id used to identify the address.
    ///   - runCompletionOnUIThread: Boolean indicating whether the completion handler should be run on the UI or background thread. The default value is true.
    ///   - completion: The completion handler to call, passing along the response status and the Address if no error occurred.
    func getAddress(addressId: String, runCompletionOnUIThread: Bool = true, completion: @escaping(Result<Address, Error>) -> Void){
        addressesRemote.getAddress(addressId: addressId, runCompletionOnUIThread: runCompletionOnUIThread, completion: completion)
    }
    
    /// This function fetches Addresses previously created on the TShip API.
    /// - Parameters:
    ///   - request: Should contain the query parameters for paginating through the Addresses. This should be created with the PaginatedRequestBuilder class.
    ///   - runCompletionOnUIThread: Boolean indicating whether the completion handler should be run on the UI or background thread. The default value is true.
    ///   - completion: The completion handler to call, passing the response status alongside the GetAddressResponseData which contains the paginated Address, if no error occurred.
    func getAddresses(request: GetAddressesRequest, runCompletionOnUIThread: Bool = true, completion: @escaping(Result<GetAddressResponseData, Error>) -> Void) -> URLSessionTask?{
        return addressesRemote.getAddresses(request: request.toDict(), runCompletionOnUIThread: runCompletionOnUIThread, completion: completion)
    }
    
    /// This updates an Address previously created on the TShip API.
    /// - Parameters:
    ///   - addressId: Unique id used to identify the address.
    ///   - request: Request body with the Address details you want to update. This should be created with the AddressRequestBuilder class.
    ///   - runCompletionOnUIThread: Boolean indicating whether the completion handler should be run on the UI or background thread.
    ///   - completion: The completion handler to call, passing along the response status and the updated Address if no error occurred.
    func updateAddress(addressId: String, request: AddressRequest, runCompletionOnUIThread: Bool = true, completion: @escaping(Result<Address, Error>) -> Void){
        addressesRemote.updateAddress(addressId: addressId, request: request, runCompletionOnUIThread: runCompletionOnUIThread, completion: completion)
    }
    
    /// This sets an Address previously created on the TShip API as the default address.
    /// - Parameters:
    ///   - addressId: Unique id used to identify the address.
    ///   - runCompletionOnUIThread: Boolean indicating whether the completion handler should be run on the UI or background thread.
    ///   - completion: The completion handler to call with the new default Address or an error.
    func setDefaultAddress(addressId: String, runCompletionOnUIThread: Bool = true, completion: @escaping(Result<Address, Error>) -> Void){
        addressesRemote.setDefaultAddress(addressId: addressId, runCompletionOnUIThread: runCompletionOnUIThread, completion: completion)
    }
    
    /// This gets the Address previously set on the TShip API as the default address.
    /// - Parameters:
    ///   - runCompletionOnUIThread: Boolean indicating whether the completion handler should be run on the UI or background thread.
    ///   - completion: The completion handler to call with the default Address or an error.
    func getDefaultAddress(runCompletionOnUIThread: Bool = true, completion: @escaping(Result<Address, Error>) -> Void){
        addressesRemote.getDefaultAddress(runCompletionOnUIThread: runCompletionOnUIThread, completion: completion)
    }
    
    /// This verifies the sender at an existing Nigerian Address with their NIN (National Identification Number).
    /// The NIN is matched against the first and last name saved on the address. Once verified, the first and last name can no longer be changed.
    ///
    /// - Important: Every attempt is charged to your wallet (₦390), even when the NIN does not match the name on the address. Reusing a NIN already verified on your account is free.
    /// - Parameters:
    ///   - addressId: Unique id used to identify the address.
    ///   - nin: The sender's 11 digit NIN. Spaces and dashes are removed.
    ///   - runCompletionOnUIThread: Boolean indicating whether the completion handler should be run on the UI or background thread.
    ///   - completion: The completion handler to call with the VerifyNINResult or an error.
    func verifyNIN(addressId: String, nin: String, runCompletionOnUIThread: Bool = true, completion: @escaping(Result<VerifyNINResult, Error>) -> Void){
        addressesRemote.verifyNIN(addressId: addressId, nin: nin, runCompletionOnUIThread: runCompletionOnUIThread, completion: completion)
    }
    
    /// Checks a saved address with the carrier before a shipment is booked with it. The address is not changed.
    /// A carrier that does not answer in about 5 seconds gives ``AddressValidationResult/inconclusive``, not an error.
    /// - Parameters:
    ///   - addressId: Unique id used to identify the address.
    ///   - runCompletionOnUIThread: Boolean indicating whether the completion handler should be run on the UI or background thread.
    ///   - completion: The completion handler to call with the check's answer or an error.
    func validateAddress(addressId: String, runCompletionOnUIThread: Bool = true, completion: @escaping(Result<AddressValidationResponse, Error>) -> Void){
        addressesRemote.validateAddress(addressId: addressId, runCompletionOnUIThread: runCompletionOnUIThread, completion: completion)
    }
    
    /// Records the customer's answer to an address check. ``AddressValidationChoice/applied`` writes the suggested
    /// address onto the address; ``AddressValidationChoice/kept`` keeps it as entered. Address fields are never sent.
    /// - Parameters:
    ///   - addressId: Unique id used to identify the address.
    ///   - choice: The customer's answer.
    ///   - runCompletionOnUIThread: Boolean indicating whether the completion handler should be run on the UI or background thread.
    ///   - completion: The completion handler to call with the saved address or an error.
    func setAddressValidationChoice(addressId: String, choice: AddressValidationChoice, runCompletionOnUIThread: Bool = true, completion: @escaping(Result<Address, Error>) -> Void){
        addressesRemote.setAddressValidationChoice(addressId: addressId, choice: choice, runCompletionOnUIThread: runCompletionOnUIThread, completion: completion)
    }
    
    /// This deletes an Address previously created on the TShip API.
    /// - Parameters:
    ///   - addressId: Unique id used to identify the address.
    ///   - runCompletionOnUIThread: Boolean indicating whether the completion handler should be run on the UI or background thread.
    ///   - completion: The completion handler to call with the API response or an error.
    func deleteAddress(addressId: String, runCompletionOnUIThread: Bool = true, completion: @escaping(Result<EmptyTShipResponse, Error>) -> Void){
        addressesRemote.deleteAddress(addressId: addressId, runCompletionOnUIThread: runCompletionOnUIThread, completion: completion)
    }
    
}

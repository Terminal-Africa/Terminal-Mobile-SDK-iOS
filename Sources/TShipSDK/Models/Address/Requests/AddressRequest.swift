/// This class helps create the request body needed to create an address.
public class AddressRequest: Encodable {
    
    public var city: String
    
    public var state: String
    
    public var country: String
    
    public var firstName: String?
    
    public var lastName: String?
    
    public var email: String?
    
    public var phone: String?
    
    public var altPhoneNumber: String?
    
    public var line1: String?
    
    public var line2: String?
    
    public var zipCode: String?
    
    public var isResidential: Bool = true
    
    public var alias: String?

    public var type: AddressType?
    
    /// National Identification Number of the sender at the address. Only Nigerian sender addresses can be verified.
    public var nin: String?
    
    /// The company's RC number for a Nigerian sender address. `nil` leaves the saved RC number as it is,
    /// an empty string removes it (and the company name with it), and any other value replaces it.
    /// A new RC number must have been verified by the Terminal apps before the API accepts it.
    public var companyRcNumber: String?

    /// Default initializer taking in the required parameters for the create address request
    /// - Parameters:
    ///   - city: Name of the city the address is located in.
    ///   - state: Name of the state the address is located in.
    ///   - country: Name of the country the address is located in.
    public init (city: String, state: String, country: String){
        self.city = city
        self.country = country
        self.state = state
    }
    
    /// This function adds the details for the user at the address to the request.
    /// - Parameters:
    ///   - firstName: First Name of the person at the location. It can be ignored if need be.
    ///   - lastName: Last Name of the person at the location. It can be ignored if need be.
    ///   - email: Email of the person at the location. It can be ignored if need be.
    ///   - phone: Phone number of the person at the location. It can be ignored if need be.
    @discardableResult
    public func withDetailsForUserAtAddress(firstName: String? = nil, lastName: String? = nil, email: String? = nil, phone: String? = nil) -> AddressRequest {
        self.email = email
        
        self.firstName = firstName
        
        self.lastName = lastName
        
        self.phone = phone
        
        return self
    }
    
    /// This function adds the address lines to the request.
    /// - Parameters:
    ///   - line1: Line1 of the Address.
    ///   - line2: Line2 of the Address. This value is optional so you can just ignore it.
    @discardableResult
    public func withAddressLines(line1: String, line2: String? = nil) -> AddressRequest {
        self.line1 = line1
        self.line2 = line2
        return self
    }
    
    /// This function adds the Address's zip code to the request.
    /// - Parameters:
    ///   - zipCode: Zip code of the region the address is located in.
    @discardableResult
    public func withZipCode(_ zipCode: String) -> AddressRequest {
        self.zipCode = zipCode
        return self
    }
    
    /// This function sets whether the address is a residential address or not. This defaults to true if not set.
    /// - Parameters:
    ///   - isResidential: Indicates whether the address is a residential address.
    @discardableResult
    public func isResidential(_ isResidential: Bool) -> AddressRequest {
        self.isResidential = isResidential
        return self
    }
    
    /// This function adds  metadata to add to the address object.
    /// - Parameters:
    ///   - metadata: This function adds metadata to the address.
//    @discardableResult
//    public func withMetaData(_ metadata: [String: Any]) -> AddressRequestBuilder {
//        request[PARAM_METADATA] = metadata
//        return self
//    }
    
    /// This function updates the city, state and country of the address object. If a parameter is ignored it is not updated.
    /// - Parameters:
    ///   - city: Name of the city the address is located in.
    ///   - country: Name of the country the address is located in.
    ///   - state: Name of the state the address is located in.
    @discardableResult
    public func with(city: String = "", state: String = "", country: String = "") -> AddressRequest {
        self.city = city
        self.state = state
        self.country = country
        return self
    }
    
    @discardableResult
    public func withAlias(_ alias: String) -> AddressRequest {
        self.alias = alias
        return self
    }

    /// This function sets the type of the address being created.
    /// - Parameters:
    ///   - addressType: The classification of the address (e.g. user address, manufacturer's profile).
    @discardableResult
    public func withAddressType(_ type: AddressType) -> AddressRequest {
        self.type = type
        return self
    }
    
    /// This function adds the sender's NIN (National Identification Number) to the request so the sender's identity is verified when the address is saved.
    /// Spaces and dashes are removed. Only use this for Nigerian sender addresses.
    ///
    /// - Important: Every verification attempt is charged to your wallet (₦390), even when the NIN does not match the first and last name on the address.
    /// - Parameters:
    ///   - nin: The 11 digit National Identification Number of the sender. Use ``isValidNIN(_:)`` to validate it first.
    @discardableResult
    public func withNIN(_ nin: String) -> AddressRequest {
        let normalizedNIN = AddressRequest.normalizeNIN(nin)
        self.nin = normalizedNIN.isEmpty ? nil : normalizedNIN
        return self
    }
    
    /// This function sets the company's RC number on a Nigerian sender address.
    /// - Parameters:
    ///   - rcNumber: The RC number, trimmed before it is sent. Pass `""` to remove the saved RC number and company name; pass `nil` to leave them unchanged.
    @discardableResult
    public func withCompanyRcNumber(_ rcNumber: String?) -> AddressRequest {
        self.companyRcNumber = rcNumber?.trimmingCharacters(in: .whitespacesAndNewlines)
        return self
    }
    
    /// This function removes the fields that cannot be changed on an address whose sender has been verified (first name, last name and NIN).
    /// The API rejects an update to a verified address if the request contains any of them, even with unchanged values.
    @discardableResult
    public func removingVerifiedLockedFields() -> AddressRequest {
        self.firstName = nil
        self.lastName = nil
        self.nin = nil
        return self
    }
    
    /// Removes spaces and dashes from a NIN.
    public static func normalizeNIN(_ nin: String) -> String {
        return nin.filter { $0 != " " && $0 != "-" }
    }
    
    /// Checks that a NIN is made up of exactly 11 digits, after removing spaces and dashes.
    public static func isValidNIN(_ nin: String) -> Bool {
        let normalizedNIN = normalizeNIN(nin)
        return normalizedNIN.count == 11 && normalizedNIN.allSatisfy { $0.isASCII && $0.isNumber }
    }
    
    /// This function returns the built create address request.
    /// - Returns: [String:  Any] a dictionary containing the parameters provided to the builder.
    public func build() -> [String: Any] {
        return self.toDict()
    }
    
    enum CodingKeys: String, CodingKey {
        case city, state, country, email, phone, line1, line2, alias, type, nin
        case firstName = "first_name"
        case lastName = "last_name"
        case zipCode = "zip"
        case altPhoneNumber = "alt_phone"
        case isResidential = "is_residential"
        case companyRcNumber = "company_rc_number"
    }
    
    private let PARAM_IS_RESIDENTIAL = "is_residential"
    private let PARAM_FIRST_NAME = "first_name"
    private let PARAM_LAST_NAME = "last_name"
    private let PARAM_LINE1 = "line1"
    private let PARAM_LINE2 = "line2"
    private let PARAM_NAME = "name"
    private let PARAM_PHONE = "phone"
    private let PARAM_ZIP = "zip"
    private let PARAM_METADATA = "metadata"
    
}

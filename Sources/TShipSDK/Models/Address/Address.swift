///Address data model containing all information needed about an Address to arrange a shipping.
public struct Address: Codable, Equatable {
    
    /// Unique id used to identify the address
    public let addressId : String
    
    /// Name of the city the address is located in
    public let city : String
    
    /// Name of the country the address is located in
    public let country : String
    
    /// First Name of the person at the location
    public let firstName : String
    
    /// Last Name of the person at the location
    public let lastName : String
    
    /// Email of the person at the location
    public let email : String
    
    /// Line1 of the Address
    public let line1 : String
    
    /// Line2 of the Address
    public let line2 : String
    
    /// Phone number of the person at the location
    public let phoneNumber : String
    
    /// Alternate Phone number of the person at the location
    public let altPhoneNumber : String
    
    /// Name of the state the address is located in
    public let state : String
    
    /// Zip code of the region the address is located in
    public let zipCode : String
    
    /// Indicates whether the address is a residential address
    public let isResidential: Bool
    
    /// Geographical Coordinates of the addresss
    public let coordinates: Coordinates
    
    public let tShopId: String?
    
    public let alias: String?
    
    public let createdAt: String
    
    public let updatedAt: String
    
    /// Indicates whether the address is the user's default address
    public let isDefaultAddress: Bool
    
    public let type: AddressType
    
    /// Indicates whether the sender's identity at this address has been verified. Absent in the API response means false.
    /// Prefer reading ``verificationStatus`` or ``isVerifiedSender`` instead of this flag directly.
    public let isVerified: Bool
    
    /// The datetime the sender's identity at this address was verified.
    public let verifiedAt: String?
    
    /// Details of the identity verification attached to this address, if any.
    public let identity: AddressIdentity?
    
    /// Name of the company the sender at this address ships as. Set by the API from a verified RC number; never sent by clients.
    public let companyName: String?
    
    /// The company's RC (Corporate Affairs Commission registration) number. Only Nigerian sender addresses carry one.
    public let companyRcNumber: String?
    
    /// The parts of the address's metadata the SDK reads, such as its stored address check.
    public let metadata: AddressMetadata?
    
    private enum CodingKeys : String, CodingKey {
        case addressId = "address_id"
        case firstName = "first_name"
        case lastName = "last_name"
        case phoneNumber = "phone"
        case altPhoneNumber = "alt_phone"
        case zipCode = "zip"
        case isResidential = "is_residential"
        case tShopId = "shop_ship"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case isDefaultAddress = "sender_default"
        case isVerified = "verified"
        case verifiedAt = "verified_at"
        case companyName = "company_name"
        case companyRcNumber = "company_rc_number"
        case metadata
        case city, identity, country , email, line1, line2, state, coordinates, alias, type
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.addressId = try container.decodeIfPresent(String.self, forKey: .addressId) ?? ""
        self.firstName = try container.decodeIfPresent(String.self, forKey: .firstName) ?? ""
        self.lastName = try container.decodeIfPresent(String.self, forKey: .lastName) ?? ""
        self.phoneNumber = try container.decodeIfPresent(String.self, forKey: .phoneNumber) ?? ""
        self.altPhoneNumber = try container.decodeIfPresent(String.self, forKey: .altPhoneNumber) ?? ""
        self.zipCode = try container.decodeIfPresent(String.self, forKey: .zipCode) ?? ""
        self.isResidential = try container.decodeIfPresent(Bool.self, forKey: .isResidential) ?? true
        self.coordinates = (try? container.decodeIfPresent(Coordinates.self, forKey: .coordinates)) ?? .init(lat: 0, lng: 0)
        self.tShopId = try container.decodeIfPresent(String.self, forKey: .tShopId) ?? ""
        self.alias = try container.decodeIfPresent(String.self, forKey: .alias) ?? ""
        self.createdAt = try container.decodeIfPresent(String.self, forKey: .createdAt) ?? ""
        self.updatedAt = try container.decodeIfPresent(String.self, forKey: .updatedAt) ?? ""
        self.country = try container.decodeIfPresent(String.self, forKey: .country) ?? ""
        self.state = try container.decodeIfPresent(String.self, forKey: .state) ?? ""
        self.city = try container.decodeIfPresent(String.self, forKey: .city) ?? ""
        self.email = try container.decodeIfPresent(String.self, forKey: .email) ?? ""
        self.line1 = try container.decodeIfPresent(String.self, forKey: .line1) ?? ""
        self.line2 = try container.decodeIfPresent(String.self, forKey: .line2) ?? ""
        self.isDefaultAddress = (try? container.decode(Bool.self, forKey: .isDefaultAddress)) ?? false
        self.type = (try? container.decode(AddressType.self, forKey: .type)) ?? .UserAddress
        self.isVerified = (try? container.decode(Bool.self, forKey: .isVerified)) ?? false
        self.verifiedAt = try? container.decodeIfPresent(String.self, forKey: .verifiedAt)
        self.identity = try? container.decodeIfPresent(AddressIdentity.self, forKey: .identity)
        self.companyName = try? container.decodeIfPresent(String.self, forKey: .companyName)
        self.companyRcNumber = try? container.decodeIfPresent(String.self, forKey: .companyRcNumber)
        self.metadata = try? container.decodeIfPresent(AddressMetadata.self, forKey: .metadata)
    }
    
    init(addressId: String, firstName: String, lastName: String, email: String, line1: String, line2: String, phoneNumber: String, altPhoneNumber: String, state: String, zipCode: String, isResidential: Bool, tShopId: String, coordinates: Coordinates, alias: String, createdAt: String, updatedAt: String, country: String, city: String, isDefaultAddress: Bool, type: AddressType, isVerified: Bool = false, verifiedAt: String? = nil, identity: AddressIdentity? = nil, companyName: String? = nil, companyRcNumber: String? = nil, metadata: AddressMetadata? = nil){
        self.addressId = addressId
        self.firstName = firstName
        self.lastName = lastName
        self.email = email
        self.line1 = line1
        self.line2 = line2
        self.phoneNumber = phoneNumber
        self.altPhoneNumber = altPhoneNumber
        self.state = state
        self.zipCode = zipCode
        self.isResidential = isResidential
        self.tShopId = tShopId
        self.coordinates = coordinates
        self.alias = alias
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.country = country
        self.city = city
        self.isDefaultAddress = isDefaultAddress
        self.type = type
        self.isVerified = isVerified
        self.verifiedAt = verifiedAt
        self.identity = identity
        self.companyName = companyName
        self.companyRcNumber = companyRcNumber
        self.metadata = metadata
    }
    
    public static func == (lhs: Address, rhs: Address) -> Bool {
        return lhs.addressId == rhs.addressId && lhs.city == rhs.city && lhs.country == rhs.country && lhs.firstName == rhs.firstName && lhs.lastName == rhs.lastName && lhs.email == rhs.email && lhs.line1 == rhs.line1 && lhs.line2 == rhs.line2 && lhs.phoneNumber == rhs.phoneNumber && lhs.altPhoneNumber == rhs.altPhoneNumber && lhs.state == rhs.state && lhs.zipCode == rhs.zipCode && lhs.isResidential == rhs.isResidential && lhs.tShopId == rhs.tShopId && lhs.alias == rhs.alias && lhs.updatedAt == rhs.updatedAt && lhs.createdAt == rhs.createdAt && lhs.isDefaultAddress == rhs.isDefaultAddress && lhs.isVerified == rhs.isVerified && lhs.verifiedAt == rhs.verifiedAt && lhs.identity == rhs.identity && lhs.companyName == rhs.companyName && lhs.companyRcNumber == rhs.companyRcNumber && lhs.metadata == rhs.metadata
    }
    
}

public extension Address {
    
    /// ISO code of the only country whose senders can be verified, which is done with a NIN (National Identification Number).
    static let senderVerificationCountryCode = "NG"
    
    /// The sender verification status of this address. The identity's status takes precedence over the ``isVerified`` flag.
    var verificationStatus: SenderVerificationStatus {
        if let status = identity?.status {
            return status
        }
        return isVerified ? .verified : .unverified
    }
    
    /// Indicates whether this is a Nigerian address whose sender's identity has been verified.
    /// Carriers that require a verified sender only accept addresses where this is true.
    var isVerifiedSender: Bool {
        return country.uppercased() == Address.senderVerificationCountryCode && verificationStatus == .verified
    }
}

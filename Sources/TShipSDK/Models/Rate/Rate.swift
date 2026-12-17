/// Rate data model containing details about a rate.
public struct Rate: Decodable {
    public let signatureAddon: SignatureAddon?
    
    /// The cost of shipping with this Rate.
    public let amount: Double?
    
    /// A Url to the carrier's logo.
    public let carrierLogo: String?
    
    /// The carrier's name.
    public let carrierName: String?
    
    /// A short description from the carrier about the Rate
    public let carrierRateDescription: String?
    
    /// The unique string used to identify the carrier.
    public let carrierSlug: String?
    
    /// The currency the rate's amount is in.
    public let currency: Currency?
    
    /// The unique id used to identify the previously stored address to deliver the parcel to.
    public let deliveryAddressId: String?
    
    /// The datetime the delivery is expected to have been made.
    public let deliveryDate: String?
    
    /// The estimated amount of time it would take to deliver the parcel in minutes.
    public let deliveryEta: Double?
    
    /// The estimated amount of time it would take to deliver the parcel in human readable text.
    public let deliveryTime: String?
    
    /// The unique Id used to identify the rate.
    public var rateId: String?
    
    /// The datetime the delivery is expected to have been picked up.
    public let pickupDate: String?
    
    /// The estimated amount of time it would take to pick up the parcel in minutes.
    public let pickupEta: Double?
    
    /// The estimated amount of time it would take to pick up the parcel in human readable text.
    public let pickupTime: String?
    
    /// The unique id used to identify the previously stored address to pick up the parcel from.
    public let pickupAddressId: String?
    
    /// The unique Id used to identify the parcel that contains the Items to be shipped.
    public let parcelId: String?
    
    public let dropoffAvailable: Bool?
    
    public let dropOffOnly: Bool?
    
    public let dropOffRequired: Bool?
    
    public let breakdown: RateBreakdown?
    
    public let metadata: RateMetadata?
    
    public let type: RateType
    
    public let regulatoryDocuments: [RegulatoryDocument]
    
    public let supportsDuty: Bool
    
    public let requiresDuty: Bool
    
    /// Indicates whether the carrier only accepts shipments from a verified sender. See ``Address/isVerifiedSender``.
    public let requiresSenderVerification: Bool
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        signatureAddon = try? container.decodeIfPresent(SignatureAddon.self, forKey: .signatureAddon)
        amount = try? container.decodeIfPresent(Double.self, forKey: .amount)
        carrierLogo = try? container.decodeIfPresent(String.self, forKey: .carrierLogo)
        carrierName = try? container.decodeIfPresent(String.self, forKey: .carrierName)
        carrierRateDescription = try? container.decodeIfPresent(String.self, forKey: .carrierRateDescription)
        carrierSlug = try? container.decodeIfPresent(String.self, forKey: .carrierSlug)
        currency = try? container.decodeIfPresent(Currency.self, forKey: .currency)
        deliveryAddressId = try? container.decodeIfPresent(String.self, forKey: .deliveryAddressId)
        deliveryDate = try? container.decodeIfPresent(String.self, forKey: .deliveryDate)
        deliveryEta = try? container.decodeIfPresent(Double.self, forKey: .deliveryEta)
        deliveryTime = try? container.decodeIfPresent(String.self, forKey: .deliveryTime)
        rateId = try? container.decodeIfPresent(String.self, forKey: .rateId)
        pickupDate = try? container.decodeIfPresent(String.self, forKey: .pickupDate)
        pickupEta = try? container.decodeIfPresent(Double.self, forKey: .pickupEta)
        pickupTime = try? container.decodeIfPresent(String.self, forKey: .pickupTime)
        pickupAddressId = try? container.decodeIfPresent(String.self, forKey: .pickupAddressId)
        parcelId = try? container.decodeIfPresent(String.self, forKey: .parcelId)
        dropoffAvailable = try? container.decodeIfPresent(Bool.self, forKey: .dropoffAvailable)
        dropOffOnly = try? container.decodeIfPresent(Bool.self, forKey: .dropOffOnly)
        dropOffRequired = try? container.decodeIfPresent(Bool.self, forKey: .dropOffRequired)
        breakdown = try? container.decodeIfPresent(RateBreakdown.self, forKey: .breakdown)
        metadata = try? container.decodeIfPresent(RateMetadata.self, forKey: .metadata)
        type = (try? container.decode(RateType.self, forKey: .type)) ?? .standard
        regulatoryDocuments = (try? container.decode([RegulatoryDocument].self, forKey: .regulatoryDocuments)) ?? []
        supportsDuty = (try? container.decode(Bool.self, forKey: .supportsDuty)) ?? false
        requiresDuty = (try? container.decode(Bool.self, forKey: .requiresDuty)) ?? false
        requiresSenderVerification = (try? container.decode(Bool.self, forKey: .requiresSenderVerification)) ?? false
    }
    
    private enum CodingKeys: String, CodingKey {
        case carrierLogo = "carrier_logo"
        case carrierName = "carrier_name"
        case carrierRateDescription = "carrier_rate_description"
        case carrierSlug = "carrier_slug"
        case deliveryAddressId = "delivery_address"
        case deliveryDate = "delivery_date"
        case deliveryEta = "delivery_eta"
        case deliveryTime = "delivery_time"
        case rateId = "rate_id"
        case pickupDate = "pickup_date"
        case pickupEta = "pickup_eta"
        case pickupTime = "pickup_time"
        case pickupAddressId = "pickup_address"
        case parcelId = "parcel"
        case dropoffAvailable = "dropoff_available"
        case dropOffOnly = "dropoff_only"
        case dropOffRequired = "dropoff_required"
        case regulatoryDocuments = "regulatory_documents"
        case supportsDuty = "supports_duty"
        case requiresDuty = "requires_duty"
        case requiresSenderVerification = "requires_sender_verification"
        case signatureAddon = "signature_addon"
        case amount, currency, breakdown, metadata, type
    }
    
}

public struct SignatureAddon: Decodable {
    public let available: Bool
    public let amount: Double?
    public let currency: Currency?
    public let reason: String?
    /// When the price was set; booking reprices a quote older than 24 hours.
    public let pricedAt: String?

    private enum CodingKeys: String, CodingKey {
        case available, amount, currency, reason
        case pricedAt = "priced_at"
    }
}

/// The signature price of one saved rate, from `GET /v1/rates/:rate_id/signature`.
public struct RateSignature: Decodable {
    public let rateId: String
    public let signatureAddon: SignatureAddon

    private enum CodingKeys: String, CodingKey {
        case rateId = "rate_id"
        case signatureAddon = "signature_addon"
    }
}

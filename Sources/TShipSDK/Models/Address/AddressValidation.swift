//
//  AddressValidation.swift
//  TShipSDK
//
//  APPS-1495: a carrier check of an address before a shipment is booked with it.
//

import Foundation

/// What the address check concluded.
public enum AddressValidationResult: String, Codable, Equatable {
    /// The carrier found the address as entered.
    case valid
    /// The carrier found a more complete or corrected version of the address. See ``AddressValidationResponse/suggestedAddress``.
    case suggested
    /// The carrier could not confirm the address.
    case invalid
    /// The carrier did not answer in time (about 5 seconds), so the address was not checked.
    case inconclusive
}

/// The customer's answer to an address check.
public enum AddressValidationChoice: String, Codable, Equatable {
    /// The suggested address was written onto the address.
    case applied
    /// The address was kept as entered.
    case kept
}

/// Whether an address's stored check confirmed it.
public enum AddressValidationStatus: Equatable {
    /// The check found the address, or the customer took its suggestion.
    case confirmed
    /// The check could not find or settle the address, or the customer kept their own version over a suggestion.
    case notConfirmed
}

/// The address fields an address check reads and suggests.
public struct ValidatedAddressFields: Codable, Equatable {
    public let line1: String
    public let line2: String
    public let city: String
    public let state: String
    public let stateCode: String
    public let zip: String
    /// ISO code of the country.
    public let country: String

    private enum CodingKeys: String, CodingKey {
        case line1, line2, city, state, zip, country
        case stateCode = "state_code"
    }

    public init(line1: String, line2: String, city: String, state: String, stateCode: String, zip: String, country: String) {
        self.line1 = line1
        self.line2 = line2
        self.city = city
        self.state = state
        self.stateCode = stateCode
        self.zip = zip
        self.country = country
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        line1 = (try? container.decodeIfPresent(String.self, forKey: .line1)) ?? ""
        line2 = (try? container.decodeIfPresent(String.self, forKey: .line2)) ?? ""
        city = (try? container.decodeIfPresent(String.self, forKey: .city)) ?? ""
        state = (try? container.decodeIfPresent(String.self, forKey: .state)) ?? ""
        stateCode = (try? container.decodeIfPresent(String.self, forKey: .stateCode)) ?? ""
        zip = (try? container.decodeIfPresent(String.self, forKey: .zip)) ?? ""
        country = (try? container.decodeIfPresent(String.self, forKey: .country)) ?? ""
    }
}

/// The answer from validating an address.
public struct AddressValidationResponse: Decodable, Equatable {
    public let result: AddressValidationResult
    /// True when the answer came from an earlier check of the same address.
    public let cached: Bool
    public let charged: Bool
    public let originalAddress: ValidatedAddressFields
    /// Only set when ``result`` is ``AddressValidationResult/suggested``.
    public let suggestedAddress: ValidatedAddressFields?
    /// Plain-language reasons for an ``AddressValidationResult/invalid`` result; empty otherwise.
    public let reasons: [String]
    /// The customer's earlier answer for this version of the address, if any.
    public let choice: AddressValidationChoice?

    private enum CodingKeys: String, CodingKey {
        case result, cached, charged, reasons, choice
        case originalAddress = "original_address"
        case suggestedAddress = "suggested_address"
    }

    public init(result: AddressValidationResult, cached: Bool, charged: Bool, originalAddress: ValidatedAddressFields, suggestedAddress: ValidatedAddressFields?, reasons: [String], choice: AddressValidationChoice?) {
        self.result = result
        self.cached = cached
        self.charged = charged
        self.originalAddress = originalAddress
        self.suggestedAddress = suggestedAddress
        self.reasons = reasons
        self.choice = choice
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let rawResult = (try? container.decodeIfPresent(String.self, forKey: .result)) ?? ""
        // An unknown result is treated like one the carrier didn't settle.
        result = AddressValidationResult(rawValue: rawResult) ?? .inconclusive
        cached = (try? container.decodeIfPresent(Bool.self, forKey: .cached)) ?? false
        charged = (try? container.decodeIfPresent(Bool.self, forKey: .charged)) ?? false
        originalAddress = (try? container.decode(ValidatedAddressFields.self, forKey: .originalAddress))
            ?? ValidatedAddressFields(line1: "", line2: "", city: "", state: "", stateCode: "", zip: "", country: "")
        suggestedAddress = try? container.decodeIfPresent(ValidatedAddressFields.self, forKey: .suggestedAddress)
        reasons = ((try? container.decodeIfPresent([String].self, forKey: .reasons)) ?? nil) ?? []
        choice = AddressValidationChoice(rawValue: (try? container.decodeIfPresent(String.self, forKey: .choice)) ?? "")
    }
}

/// An address check as the API stores it on the address, at `metadata.address_validation`.
/// The API removes it when the street, city, state, postal code or country changes, so while it is there it
/// describes the address as it is now.
public struct StoredAddressValidation: Codable, Equatable {
    public let result: AddressValidationResult?
    public let suggestedAddress: ValidatedAddressFields?
    public let reasons: [String]
    public let choice: AddressValidationChoice?

    private enum CodingKeys: String, CodingKey {
        case result, reasons, choice
        case suggestedAddress = "suggested_address"
    }

    public init(result: AddressValidationResult?, suggestedAddress: ValidatedAddressFields?, reasons: [String], choice: AddressValidationChoice?) {
        self.result = result
        self.suggestedAddress = suggestedAddress
        self.reasons = reasons
        self.choice = choice
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        result = AddressValidationResult(rawValue: (try? container.decodeIfPresent(String.self, forKey: .result)) ?? "")
        suggestedAddress = try? container.decodeIfPresent(ValidatedAddressFields.self, forKey: .suggestedAddress)
        reasons = ((try? container.decodeIfPresent([String].self, forKey: .reasons)) ?? nil) ?? []
        choice = AddressValidationChoice(rawValue: (try? container.decodeIfPresent(String.self, forKey: .choice)) ?? "")
    }
}

/// The parts of an address's `metadata` the SDK reads.
public struct AddressMetadata: Codable, Equatable {
    /// The stored address check, if the address has been checked since it last changed.
    public let addressValidation: StoredAddressValidation?
    /// The customer's answer to the check of this version of the address.
    public let validationChoice: AddressValidationChoice?
    /// The state's ISO code, when the API knows it.
    public let stateCode: String?

    private enum CodingKeys: String, CodingKey {
        case addressValidation = "address_validation"
        case validationChoice = "validation_choice"
        case stateCode = "state_code"
    }

    public init(addressValidation: StoredAddressValidation?, validationChoice: AddressValidationChoice?, stateCode: String?) {
        self.addressValidation = addressValidation
        self.validationChoice = validationChoice
        self.stateCode = stateCode
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        addressValidation = try? container.decodeIfPresent(StoredAddressValidation.self, forKey: .addressValidation)
        validationChoice = AddressValidationChoice(rawValue: (try? container.decodeIfPresent(String.self, forKey: .validationChoice)) ?? "")
        stateCode = try? container.decodeIfPresent(String.self, forKey: .stateCode)
    }
}

/// Body of the validation choice route.
struct AddressValidationChoiceRequest: Encodable {
    let choice: AddressValidationChoice
}

public extension Address {

    /// The stored check, in the shape of a validate response, or nil if the address has not been checked since it last changed.
    var storedValidation: AddressValidationResponse? {
        guard let stored = metadata?.addressValidation, let result = stored.result else { return nil }
        return AddressValidationResponse(
            result: result,
            cached: true,
            charged: false,
            originalAddress: ValidatedAddressFields(line1: line1, line2: line2, city: city, state: state, stateCode: metadata?.stateCode ?? "", zip: zipCode, country: country),
            suggestedAddress: stored.suggestedAddress,
            reasons: stored.reasons,
            choice: stored.choice ?? metadata?.validationChoice
        )
    }

    /// Whether the stored check confirmed this address. Nil when the address has never been checked
    /// (most countries, and any address saved before the check existed).
    var validationStatus: AddressValidationStatus? {
        guard let stored = metadata?.addressValidation, let result = stored.result else { return nil }
        if result == .valid { return .confirmed }
        let choice = stored.choice ?? metadata?.validationChoice
        if result == .suggested && choice == .applied { return .confirmed }
        return .notConfirmed
    }
}

//
//  Route.swift
//
//  Created by Mohammed Adetunji on 13/10/2022.
//

import Foundation

/// Enum represents routes in the TShipAPI.
enum Route {
    /// Base Url for the TShipAPI
    static let baseUrl = "https://sandbox.terminal.africa/v1"
    
    /// Base Url for the TShipAPI v2
    static let baseUrlV2 = "https://sandbox.terminal.africa/v2"
    
    /// Address Route for creating, fetching and updating Addresses. Pass in the address id to add it to the url.
    case address(String? = nil)
    
    /// Address Route for setting and getting default Address.
    case defaultAddress
    
    /// Address Route for verifying the sender at an existing Address with their NIN.
    case verifyNIN(addressId: String)
    
    /// Route for checking an address with the carrier before booking (APPS-1495).
    case validateAddress(addressId: String)
    
    /// Route for recording the customer's answer to an address check.
    case addressValidationChoice(addressId: String)
    
    /// Route for fetching list of countries valid on TShip.
    case countries
    
    /// Route for fetching list of states within a country valid on TShip.
    case states
    
    /// Route for fetching list of cities within a state valid on TShip.
    case cities
    
    /// Packaging Route for creating, fetching and updating Packaging. Pass in the packaging id to add it to the url.
    case packaging(String? = nil)
    
    /// Parcel Route for creating, fetching and updating Parcels. Pass in the Parcel id to add it to the url.
    case parcels(String? = nil)
    
    /// Route for getting the possibly documents you would want to ship and their hs codes.
    case getDocuments
    
    /// Route for getting rates for a shipment.
    case shipmentRates
    
    /// Route for getting quote for a shipment.
    case shipmentQuotes
    
    /// Route for getting paying for a shipment.
    case shipmentPayment
    
    /// Route for getting rates for a multi-parcel shipment.
    case multiParcelShipmentRates

    /// Route for pricing the signature option of one saved rate.
    case rateSignature(String)
    
    /// Route used to create shipment tasks, track status of shipments and retrieve information about shipments.
    case proofOfDelivery(String)
    case shipments(String? = nil)
    
    /// Route used to track a shipment.
    case trackShipment(String)
    
    /// Route used to arrange pickup and delivery of a shipment.
    case arrangeShipment
    
    /// Route used to cancel a shipment.
    case cancelShipment
    
    /// Route used to fetch a user's profile.
    case users(String)
    
    /// Route used to fetch the details about a user's wallet.
    case userWallet
    
    /// Route used to fetch the user's wallets.
    case userWallets
    
    /// Route used to fetch the user's wallet details.
    case userCarriers
    
    /// Route used to fetch transactions.
    case transactions(String? = nil)
    
    /// Route used to fetch carriers.
    case carriers(String? = nil)
    
    /// Route used to send a referral email.
    case sendReferralEmail
    
    /// Route used to disable carriers.
    case disableCarrier(String)
    
    /// Route used to enable carriers.
    case enableCarrier(String)
    
    case insurancePremium
    
    case getInsurance(String)
    
    case fileClaim
    
    case claim(String)
    
    case tShopCountries
    
    case terminalReferenceAddress(String)
    
    case tShopRate
    
    case tShopChargeShipment
    
    case verifyReferralCodeUsed
    
    case tShopQuote
    
    case reportShipmentPickupDelay
    
    case duplicateShipment
    
    case deleteShipment
    
    case getDropOffLocations
    
    case getHSCodeChapters
    
    case getHSCodeCategories
    
    case searchHSCode

    case searchHSCodesAI

    case simplifiedHSCodeChapters
    
    case simplifiedHSCodeCategories
    
    case searchSimplifiedHSCodes
    
    case simplifiedHSCodes(String? = nil)
    
    case calculateDuty
    
    /// String representation of the route
    var description: String {
        switch self {
            
        case .address(let addressId):
            if let addressId = addressId {
                return "/addresses/\(addressId)"
            }
            return "/addresses"
            
        case .defaultAddress:
            return "/addresses/default/sender"
            
        case .verifyNIN(let addressId):
            return "/addresses/\(addressId)/verify-nin"
            
        case .validateAddress(let addressId):
            return "/addresses/\(addressId)/validate"
            
        case .addressValidationChoice(let addressId):
            return "/addresses/\(addressId)/validation-choice"
            
        case .countries:
            return "/countries"
            
        case .states:
            return "/states"
            
        case .cities:
            return "/cities"
            
        case .packaging(let packagingId):
            if let packagingId = packagingId {
                return "/packaging/\(packagingId)"
            }
            return "/packaging"
            
        case .parcels(let parcelId):
            if let parcelId = parcelId {
                return "/parcels/\(parcelId)"
            }
            return "/parcels"
            
        case .getDocuments:
            return "/parcels/documents-list"
            
        case .shipmentRates:
            return "/rates/shipment"
            
        case .shipmentQuotes:
            return "/rates/shipment/quotes"
            
        case .shipmentPayment:
            return "/shipments/payment"
            
        case .multiParcelShipmentRates:
            return "/rates/multi/shipment"

        case .rateSignature(let rateId):
            return "/rates/\(rateId.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? rateId)/signature"
            
        case .proofOfDelivery(let shipmentId):
            return "/shipments/\(shipmentId)/proof-of-delivery"
        case .shipments(let shipmentId):
            if let shipmentId = shipmentId {
                return "/shipments/\(shipmentId)"
            }
            return "/shipments"
            
        case .trackShipment(let shipmentId):
            return "/shipments/track/\(shipmentId)"
            
        case .arrangeShipment:
            return "/shipments/pickup"
            
        case .cancelShipment:
            return "/shipments/cancel"
            
        case .users(let userId):
            return "/users/\(userId)"
            
        case .userWallet:
            return "/users/wallet-balance"
            
        case .userWallets:
            return "/users/wallets"
            
        case .userCarriers:
            return "/users/carriers"
            
        case .sendReferralEmail:
            return "/users/invite-user"
            
        case .transactions(let transactionId):
            if let transactionId = transactionId {
                return "/transactions/\(transactionId)"
            }
            return "/transactions"
           
        case .carriers(let carrierId):
            if let carrierId = carrierId {
                return "/carriers/\(carrierId)"
            }
            return "/carriers"
           
        case .disableCarrier(let carrierId):
            return "/carriers/disable/\(carrierId)"
           
        case .enableCarrier(let carrierId):
            return "/carriers/enable/\(carrierId)"
           
        case .insurancePremium:
            return "/insurance/premium"
           
        case .getInsurance(let shipmentId):
            return "/insurance/\(shipmentId)"
           
        case .fileClaim:
            return "/claims/file"
           
        case .claim(let id):
            return "/claims/\(id)"
            
        case .tShopCountries:
            return "/shopship/countries"
            
        case .terminalReferenceAddress(let tShopId):
            return "/shopship/terminal-address/\(tShopId)"
            
        case .tShopRate:
            return "/shopship/rate"
            
        case .tShopQuote:
            return "/shopship/quote"
            
        case .tShopChargeShipment:
            return "/shopship/charge"
            
        case .reportShipmentPickupDelay:
            return "/shipments/pickup-delay-report"
            
        case .duplicateShipment:
            return "/shipments/duplicate"
             
        case .deleteShipment:
            return "/shipments"
             
        case .getDropOffLocations:
            return "/carriers/locations/drop-off"
            
        case .getHSCodeChapters:
            return "/hs-codes/chapters"
            
        case .getHSCodeCategories:
            return "/hs-codes/category"
            
        case .searchHSCode:
            return "/hs-codes/search/query"

        case .searchHSCodesAI:
            return "/hs-codes/ai/search"

        case .verifyReferralCodeUsed:
            return "/shopship/rate/referral-code/verify"
            
        case .simplifiedHSCodeChapters:
            return "/hs-codes/simplified/chapters"
            
        case .simplifiedHSCodeCategories:
            return "/hs-codes/simplified/category"
            
        case .searchSimplifiedHSCodes:
            return "/hs-codes/simplified/search/query"
            
        case .simplifiedHSCodes(let hsCodeId):
            if let hsCodeId = hsCodeId {
                return "/hs-codes/simplified/\(hsCodeId)"
            }
            return "/hs-codes/simplified"
             
        case .calculateDuty:
            return "/duties/calculate"
            
        }
    }
    
}

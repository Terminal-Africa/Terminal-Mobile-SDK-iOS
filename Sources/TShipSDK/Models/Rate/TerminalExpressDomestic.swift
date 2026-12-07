//
//  TerminalExpressDomestic.swift
//
//  Terminal Express Domestic (Domestic Select) contract, sent in
//  `rate.metadata.terminal_express_domestic`. Hub collection and home delivery
//  come back as two separate rates, each with its own rate_id and amount;
//  `deliveryMethod` says which one a rate is.
//

import Foundation

public struct TerminalExpressDomestic: Decodable, Equatable {

    public static let serviceName = "terminal_express_domestic"

    public enum DeliveryMethod: String, Decodable, Equatable {
        case hubCollection = "hub_collection"
        case homeDelivery = "home_delivery"
    }

    public enum Stream: String, Decodable, Equatable {
        case consolidation
        case direct
    }

    public enum HiddenReason: Equatable {
        case weightAboveLimit
        case weightUnknown
        case other(String)

        init(rawValue: String) {
            switch rawValue {
            case "weight_above_limit": self = .weightAboveLimit
            case "weight_unknown": self = .weightUnknown
            default: self = .other(rawValue)
            }
        }
    }

    public struct CollectionHub: Decodable, Equatable {
        public let hubId: String?
        public let name: String?
        public let line1: String?
        public let line2: String?
        public let city: String?
        public let state: String?
        public let country: String?
        public let phone: String?

        enum CodingKeys: String, CodingKey {
            case hubId = "hub_id"
            case name, line1, line2, city, state, country, phone
        }

        public init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            hubId = try? container.decodeIfPresent(String.self, forKey: .hubId)
            name = try? container.decodeIfPresent(String.self, forKey: .name)
            line1 = try? container.decodeIfPresent(String.self, forKey: .line1)
            line2 = try? container.decodeIfPresent(String.self, forKey: .line2)
            city = try? container.decodeIfPresent(String.self, forKey: .city)
            state = try? container.decodeIfPresent(String.self, forKey: .state)
            country = try? container.decodeIfPresent(String.self, forKey: .country)
            phone = try? container.decodeIfPresent(String.self, forKey: .phone)
        }
    }

    public struct WeeklyCutoff: Decodable, Equatable {
        public let weekday: String?
        public let time: String?
        public let timezone: String?

        public init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            weekday = try? container.decodeIfPresent(String.self, forKey: .weekday)
            time = try? container.decodeIfPresent(String.self, forKey: .time)
            timezone = try? container.decodeIfPresent(String.self, forKey: .timezone)
        }

        enum CodingKeys: String, CodingKey {
            case weekday, time, timezone
        }
    }

    public let service: String?
    /// Nil when the API sends no method or one this SDK doesn't know.
    public let deliveryMethod: DeliveryMethod?
    public let hubCollectionAvailable: Bool
    public let homeDeliveryAmount: Double?
    public let collectionHub: CollectionHub?
    public let stream: Stream?
    public let chargeableWeight: Double?
    public let hidden: Bool
    public let hiddenReason: HiddenReason?
    public let weeklyCutoff: WeeklyCutoff?
    public let dispatchDay: String?
    public let dropoffHubId: String?
    public let nextSteps: [String]

    /// True only when the API marks this as the Terminal Express Domestic service.
    public var isTerminalExpressDomestic: Bool {
        service == Self.serviceName
    }

    enum CodingKeys: String, CodingKey {
        case service
        case deliveryMethod = "delivery_method"
        case hubCollectionAvailable = "hub_collection_available"
        case homeDeliveryAmount = "home_delivery_amount"
        case collectionHub = "collection_hub"
        case stream
        case chargeableWeight = "chargeable_weight"
        case hidden
        case hiddenReason = "hidden_reason"
        case weeklyCutoff = "weekly_cutoff"
        case dispatchDay = "dispatch_day"
        case dropoffHubId = "dropoff_hub_id"
        case nextSteps = "next_steps"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        service = try? container.decodeIfPresent(String.self, forKey: .service)
        deliveryMethod = try? container.decodeIfPresent(DeliveryMethod.self, forKey: .deliveryMethod)
        hubCollectionAvailable = (try? container.decodeIfPresent(Bool.self, forKey: .hubCollectionAvailable)) ?? false
        homeDeliveryAmount = try? container.decodeIfPresent(Double.self, forKey: .homeDeliveryAmount)
        collectionHub = try? container.decodeIfPresent(CollectionHub.self, forKey: .collectionHub)
        stream = try? container.decodeIfPresent(Stream.self, forKey: .stream)
        chargeableWeight = try? container.decodeIfPresent(Double.self, forKey: .chargeableWeight)
        hidden = (try? container.decodeIfPresent(Bool.self, forKey: .hidden)) ?? false
        hiddenReason = (try? container.decodeIfPresent(String.self, forKey: .hiddenReason))
            .flatMap { $0 }
            .map(HiddenReason.init(rawValue:))
        weeklyCutoff = try? container.decodeIfPresent(WeeklyCutoff.self, forKey: .weeklyCutoff)
        dispatchDay = try? container.decodeIfPresent(String.self, forKey: .dispatchDay)
        dropoffHubId = try? container.decodeIfPresent(String.self, forKey: .dropoffHubId)
        nextSteps = (try? container.decodeIfPresent([String].self, forKey: .nextSteps)) ?? []
    }
}

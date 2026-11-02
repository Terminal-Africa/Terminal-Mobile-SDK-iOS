//
//  GetCustomDuty.swift
//  TShipSDK
//
//  Created by Mohammed Adetunji on 04/12/2025.
//

public struct CalculateDutyFeeRequest: Encodable {
    public let shipmentId: String
    public let carrier: String
    
    public init(shipmentId: String, carrier: String) {
        self.shipmentId = shipmentId
        self.carrier = carrier
    }
    
    enum CodingKeys: String, CodingKey {
        case shipmentId = "shipment_id"
        case carrier
    }
}

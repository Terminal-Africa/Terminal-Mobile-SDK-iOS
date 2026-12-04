import XCTest
@testable import TShipSDK

final class SignatureDeliveryTests: XCTestCase {
    func testRateDecodesOptionalSignaturePriceWithoutChangingShipping() throws {
        let data = Data(#"{"amount":100,"signature_addon":{"available":true,"amount":12,"currency":"NGN"}}"#.utf8)
        let rate = try JSONDecoder().decode(Rate.self, from: data)
        XCTAssertEqual(rate.amount, 100)
        XCTAssertEqual(rate.signatureAddon?.amount, 12)
        XCTAssertEqual(rate.signatureAddon?.available, true)
        let legacy = try JSONDecoder().decode(Rate.self, from: Data(#"{"amount":100}"#.utf8))
        XCTAssertNil(legacy.signatureAddon)
    }
    func testSignatureIsExplicitlyOptedIntoAtBooking() throws {
        let request = ArrangeShipmentRequest(rateId: "RT-TEST", purchaseInsurance: false)
        var body = try XCTUnwrap(JSONSerialization.jsonObject(with: JSONEncoder().encode(request)) as? [String: Any])
        XCTAssertNil(body["delivery_confirmation"])
        _ = request.withSignatureRequired(true)
        body = try XCTUnwrap(JSONSerialization.jsonObject(with: JSONEncoder().encode(request)) as? [String: Any])
        XCTAssertEqual(body["delivery_confirmation"] as? String, "signature")
    }
    func testPODAndRequiredSignatureDecodeIndependently() throws {
        let metadata = try JSONDecoder().decode(ShipmentMetadata.self, from: Data(#"{"delivery_confirmation":"none"}"#.utf8))
        let extras = try JSONDecoder().decode(ShipmentExtras.self, from: Data(#"{"tracking_url":"https://test.invalid/track","proof_of_delivery":{"url":"https://test.invalid/pod","type":"pod_document"}}"#.utf8))
        XCTAssertEqual(metadata.deliveryConfirmation, "none")
        XCTAssertNotNil(extras.proofOfDelivery)
    }
    func testMachineReadableErrorSurvivesDecoding() throws {
        let response = try JSONDecoder().decode(TShipResponseWithoutData.self,
            from: Data(#"{"status":false,"message":"Fetch rates again","code":"SIGNATURE_PRICE_CHANGED"}"#.utf8))
        XCTAssertEqual(response.code, "SIGNATURE_PRICE_CHANGED")
    }
}

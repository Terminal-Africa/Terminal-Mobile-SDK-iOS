import XCTest
@testable import TShipSDK

/// Fixtures mirror the web dashboard's `src/__fixtures__/terminalExpressDomestic.ts` (APPS-1578).
final class TerminalExpressDomesticTests: XCTestCase {

    private func decodeRate(_ json: String) throws -> Rate {
        try JSONDecoder().decode(Rate.self, from: Data(json.utf8))
    }

    private let hubRate = #"""
    {"rate_id":"RT-TE-DOM-HUB","carrier_slug":"terminal-express","carrier_name":"Terminal Express",
     "carrier_rate_description":"Terminal Express Domestic","currency":"NGN","amount":6408.26,
     "pickup_available":false,"dropoff_available":true,"dropoff_required":true,"dropoff_only":true,
     "delivery_eta":0,"delivery_time":"Leaves Friday morning if dropped off by Thursday 12:00",
     "metadata":{"terminal_express_domestic":{
       "service":"terminal_express_domestic","delivery_method":"hub_collection",
       "hub_collection_available":true,"home_delivery_amount":6958.64,
       "collection_hub":{"hub_id":"HUB-ABJ","name":"Terminal Abuja Hub","line1":"2nd floor, Millenium Builder's Plaza",
         "line2":"Plot 251, Herbert Macaulay Way","city":"CBD","state":"Abuja","country":"NG","phone":"+2348000000000"},
       "stream":"consolidation","chargeable_weight":1,"hidden":false,"hidden_reason":null,
       "weekly_cutoff":{"weekday":"thursday","time":"12:00","timezone":"Africa/Lagos"},"dispatch_day":"friday"}}}
    """#

    private let homeRate = #"""
    {"rate_id":"RT-TE-DOM-HOME","carrier_slug":"terminal-express","amount":6958.64,"currency":"NGN",
     "metadata":{"terminal_express_domestic":{"service":"terminal_express_domestic","delivery_method":"home_delivery",
       "hub_collection_available":false,"collection_hub":null,"stream":"consolidation","hidden":false}}}
    """#

    private let directRate = #"""
    {"rate_id":"RT-TE-DOM-DIRECT","carrier_slug":"terminal-express","amount":21000,"currency":"NGN",
     "delivery_time":"Ships once the hub has processed the parcel",
     "metadata":{"terminal_express_domestic":{"service":"terminal_express_domestic","delivery_method":"home_delivery",
       "hub_collection_available":false,"stream":"direct","hidden":false}}}
    """#

    private let hiddenRate = #"""
    {"rate_id":"RT-TE-DOM-HIDDEN","carrier_slug":"terminal-express","amount":0,"currency":"NGN",
     "delivery_time":"Unavailable above 70 kg",
     "metadata":{"terminal_express_domestic":{"service":"terminal_express_domestic","delivery_method":"home_delivery",
       "stream":null,"hidden":true,"hidden_reason":"weight_above_limit"}}}
    """#

    func testHubCollectionRateDecodesContract() throws {
        let contract = try XCTUnwrap(decodeRate(hubRate).metadata?.terminalExpressDomestic)
        XCTAssertTrue(contract.isTerminalExpressDomestic)
        XCTAssertEqual(contract.deliveryMethod, .hubCollection)
        XCTAssertTrue(contract.hubCollectionAvailable)
        XCTAssertEqual(contract.homeDeliveryAmount, 6958.64)
        XCTAssertEqual(contract.collectionHub?.name, "Terminal Abuja Hub")
        XCTAssertEqual(contract.collectionHub?.hubId, "HUB-ABJ")
        XCTAssertEqual(contract.stream, .consolidation)
        XCTAssertEqual(contract.weeklyCutoff?.weekday, "thursday")
        XCTAssertEqual(contract.dispatchDay, "friday")
        XCTAssertFalse(contract.hidden)
        XCTAssertNil(contract.hiddenReason)
    }

    func testHomeDeliveryRateHasNoCollectionHub() throws {
        let contract = try XCTUnwrap(decodeRate(homeRate).metadata?.terminalExpressDomestic)
        XCTAssertEqual(contract.deliveryMethod, .homeDelivery)
        XCTAssertNil(contract.collectionHub)
    }

    func testDirectStreamDecodes() throws {
        let contract = try XCTUnwrap(decodeRate(directRate).metadata?.terminalExpressDomestic)
        XCTAssertEqual(contract.stream, .direct)
        XCTAssertNil(contract.weeklyCutoff)
        XCTAssertNil(contract.dispatchDay)
    }

    func testHiddenRateDecodesReason() throws {
        let contract = try XCTUnwrap(decodeRate(hiddenRate).metadata?.terminalExpressDomestic)
        XCTAssertTrue(contract.hidden)
        XCTAssertEqual(contract.hiddenReason, .weightAboveLimit)
        XCTAssertNil(contract.stream)
    }

    func testUnknownValuesDoNotBreakDecoding() throws {
        let rate = try decodeRate(#"""
        {"rate_id":"R","amount":1,"metadata":{"terminal_express_domestic":{"service":"terminal_express_domestic",
          "delivery_method":"drone","stream":"teleport","hidden":true,"hidden_reason":"too_shiny"}}}
        """#)
        let contract = try XCTUnwrap(rate.metadata?.terminalExpressDomestic)
        XCTAssertNil(contract.deliveryMethod)
        XCTAssertNil(contract.stream)
        XCTAssertEqual(contract.hiddenReason, .other("too_shiny"))
    }

    func testOtherCarrierHasNoContract() throws {
        let rate = try decodeRate(#"{"rate_id":"R-DHL","carrier_slug":"dhl","amount":9000,"metadata":{"recommended":true}}"#)
        XCTAssertNil(rate.metadata?.terminalExpressDomestic)
        XCTAssertEqual(rate.metadata?.recommended, true)
    }

    func testShipmentReadsContractFromSelectedRate() throws {
        let metadata = try JSONDecoder().decode(ShipmentMetadata.self, from: Data(#"""
        {"selected_rate":{"rate_id":"RT-TE-DOM-HUB","amount":6408.26,
          "metadata":{"terminal_express_domestic":{"service":"terminal_express_domestic","delivery_method":"hub_collection",
            "collection_hub":{"name":"Terminal Abuja Hub"}}}}}
        """#.utf8))
        XCTAssertEqual(metadata.domesticContract?.deliveryMethod, .hubCollection)
        XCTAssertEqual(metadata.domesticContract?.collectionHub?.name, "Terminal Abuja Hub")
    }

    func testShipmentPrefersItsOwnContract() throws {
        let metadata = try JSONDecoder().decode(ShipmentMetadata.self, from: Data(#"""
        {"terminal_express_domestic":{"service":"terminal_express_domestic","delivery_method":"home_delivery"},
         "selected_rate":{"metadata":{"terminal_express_domestic":{"service":"terminal_express_domestic","delivery_method":"hub_collection"}}}}
        """#.utf8))
        XCTAssertEqual(metadata.domesticContract?.deliveryMethod, .homeDelivery)
    }

    func testShipmentIgnoresContractWithOtherService() throws {
        let metadata = try JSONDecoder().decode(ShipmentMetadata.self, from: Data(#"""
        {"terminal_express_domestic":{"service":"something_else","delivery_method":"hub_collection"}}
        """#.utf8))
        XCTAssertNil(metadata.domesticContract)
    }
}

import XCTest
@testable import TShipSDK

final class AddressValidationTests: XCTestCase {

    private func decode<T: Decodable>(_ type: T.Type, _ json: String) throws -> T {
        try JSONDecoder().decode(T.self, from: Data(json.utf8))
    }

    func testCountryReadsValidationSupport() throws {
        let us = try decode(Country.self, #"{"isoCode":"US","name":"United States","address_validation_supported":true}"#)
        let ng = try decode(Country.self, #"{"isoCode":"NG","name":"Nigeria"}"#)
        XCTAssertTrue(us.addressValidationSupported)
        XCTAssertFalse(ng.addressValidationSupported)
    }

    func testSuggestedResponseDecodes() throws {
        let response = try decode(AddressValidationResponse.self, #"""
        {"result":"suggested","cached":false,"charged":false,
         "original_address":{"line1":"350 Fifth Avenue","line2":"","city":"New York","state":"New York","state_code":"NY","zip":"10001","country":"US"},
         "suggested_address":{"line1":"350 5TH AVE","line2":"","city":"NEW YORK","state":"New York","state_code":"NY","zip":"10118","country":"US"},
         "messages":[],"reasons":[],"choice":null}
        """#)
        XCTAssertEqual(response.result, .suggested)
        XCTAssertEqual(response.originalAddress.line1, "350 Fifth Avenue")
        XCTAssertEqual(response.suggestedAddress?.zip, "10118")
        XCTAssertNil(response.choice)
    }

    func testInvalidResponseKeepsReasons() throws {
        let response = try decode(AddressValidationResponse.self, #"{"result":"invalid","original_address":{"line1":"1 Nowhere"},"suggested_address":null,"reasons":["This address can't be delivered to as entered."]}"#)
        XCTAssertEqual(response.result, .invalid)
        XCTAssertNil(response.suggestedAddress)
        XCTAssertEqual(response.reasons, ["This address can't be delivered to as entered."])
    }

    func testUnknownResultIsInconclusive() throws {
        let response = try decode(AddressValidationResponse.self, #"{"result":"something_new"}"#)
        XCTAssertEqual(response.result, .inconclusive)
    }

    func testAddressWithoutStoredCheckHasNoStatus() throws {
        let address = try decode(Address.self, #"{"address_id":"AD-1","country":"US"}"#)
        XCTAssertNil(address.storedValidation)
        XCTAssertNil(address.validationStatus)
    }

    func testStoredValidResultIsConfirmed() throws {
        let address = try decode(Address.self, #"{"address_id":"AD-1","country":"US","metadata":{"address_validation":{"result":"valid"}}}"#)
        XCTAssertEqual(address.validationStatus, .confirmed)
        XCTAssertEqual(address.storedValidation?.result, .valid)
    }

    func testAppliedSuggestionIsConfirmed() throws {
        let address = try decode(Address.self, #"{"address_id":"AD-1","country":"US","metadata":{"address_validation":{"result":"suggested","choice":"applied"}}}"#)
        XCTAssertEqual(address.validationStatus, .confirmed)
    }

    func testKeptSuggestionIsNotConfirmed() throws {
        let address = try decode(Address.self, #"{"address_id":"AD-1","country":"US","metadata":{"validation_choice":"kept","address_validation":{"result":"suggested"}}}"#)
        XCTAssertEqual(address.validationStatus, .notConfirmed)
        XCTAssertEqual(address.metadata?.validationChoice, .kept)
        XCTAssertEqual(address.storedValidation?.choice, .kept)
    }

    func testInvalidAndInconclusiveAreNotConfirmed() throws {
        let invalid = try decode(Address.self, #"{"address_id":"AD-1","metadata":{"address_validation":{"result":"invalid"}}}"#)
        let inconclusive = try decode(Address.self, #"{"address_id":"AD-1","metadata":{"address_validation":{"result":"inconclusive"}}}"#)
        XCTAssertEqual(invalid.validationStatus, .notConfirmed)
        XCTAssertEqual(inconclusive.validationStatus, .notConfirmed)
    }

    func testAddressRoundTripsMetadata() throws {
        let address = try decode(Address.self, #"{"address_id":"AD-1","metadata":{"validation_choice":"kept","state_code":"NY","address_validation":{"result":"invalid","reasons":["x"]}}}"#)
        let encoded = try JSONEncoder().encode(address)
        let decoded = try JSONDecoder().decode(Address.self, from: encoded)
        XCTAssertEqual(decoded, address)
        XCTAssertEqual(decoded.metadata?.stateCode, "NY")
    }

    func testChoiceRequestEncodes() {
        XCTAssertEqual(AddressValidationChoiceRequest(choice: .applied).toDict()["choice"] as? String, "applied")
    }
}

import XCTest
@testable import TShipSDK

final class SenderCompanyTests: XCTestCase {

    private func decodeAddress(_ json: String) throws -> Address {
        return try JSONDecoder().decode(Address.self, from: Data(json.utf8))
    }

    func testAddressWithoutCompanyFieldsHasNoCompany() throws {
        let address = try decodeAddress(#"{"address_id":"AD-1","country":"NG"}"#)
        XCTAssertNil(address.companyName)
        XCTAssertNil(address.companyRcNumber)
    }

    func testAddressDecodesCompanyFields() throws {
        let address = try decodeAddress(#"{"address_id":"AD-1","country":"NG","company_name":"Terminal Africa Ltd","company_rc_number":"RC123456"}"#)
        XCTAssertEqual(address.companyName, "Terminal Africa Ltd")
        XCTAssertEqual(address.companyRcNumber, "RC123456")
    }

    func testAddressesWithDifferentCompaniesAreNotEqual() throws {
        let withCompany = try decodeAddress(#"{"address_id":"AD-1","company_rc_number":"RC1"}"#)
        let withoutCompany = try decodeAddress(#"{"address_id":"AD-1"}"#)
        XCTAssertNotEqual(withCompany, withoutCompany)
    }

    func testRequestLeavesRcNumberOutByDefault() {
        let body = AddressRequest(city: "Ikeja", state: "Lagos", country: "NG").build()
        XCTAssertNil(body["company_rc_number"])
    }

    func testRequestSendsEmptyRcNumberToRemoveIt() {
        let body = AddressRequest(city: "Ikeja", state: "Lagos", country: "NG").withCompanyRcNumber("").build()
        XCTAssertEqual(body["company_rc_number"] as? String, "")
    }

    func testRequestSendsTrimmedRcNumber() {
        let body = AddressRequest(city: "Ikeja", state: "Lagos", country: "NG").withCompanyRcNumber("  RC123456 ").build()
        XCTAssertEqual(body["company_rc_number"] as? String, "RC123456")
    }

    func testRequestWithNilRcNumberLeavesItOut() {
        let body = AddressRequest(city: "Ikeja", state: "Lagos", country: "NG").withCompanyRcNumber(nil).build()
        XCTAssertNil(body["company_rc_number"])
    }
}

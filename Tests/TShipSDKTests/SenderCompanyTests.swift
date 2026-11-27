import XCTest
@testable import TShipSDK

final class SenderCompanyTests: XCTestCase {

    private func decodeAddress(_ json: String) throws -> Address {
        return try JSONDecoder().decode(Address.self, from: Data(json.utf8))
    }

    func testAddressWithoutCompanyNameHasNoCompany() throws {
        let address = try decodeAddress(#"{"address_id":"AD-1","country":"NG"}"#)
        XCTAssertNil(address.companyName)
    }

    func testAddressDecodesCompanyName() throws {
        let address = try decodeAddress(#"{"address_id":"AD-1","country":"GB","company_name":"Terminal Africa Ltd"}"#)
        XCTAssertEqual(address.companyName, "Terminal Africa Ltd")
    }

    func testAddressIgnoresLegacyRcNumber() throws {
        let address = try decodeAddress(#"{"address_id":"AD-1","company_name":"Old Co","company_rc_number":"RC1"}"#)
        XCTAssertEqual(address.companyName, "Old Co")
    }

    func testAddressesWithDifferentCompaniesAreNotEqual() throws {
        let withCompany = try decodeAddress(#"{"address_id":"AD-1","company_name":"Old Co"}"#)
        let withoutCompany = try decodeAddress(#"{"address_id":"AD-1"}"#)
        XCTAssertNotEqual(withCompany, withoutCompany)
    }

    func testRequestLeavesCompanyNameOutByDefault() {
        let body = AddressRequest(city: "Ikeja", state: "Lagos", country: "NG").build()
        XCTAssertNil(body["company_name"])
        XCTAssertNil(body["company_rc_number"])
    }

    func testRequestSendsEmptyCompanyNameToRemoveIt() {
        let body = AddressRequest(city: "Ikeja", state: "Lagos", country: "NG").withCompanyName("").build()
        XCTAssertEqual(body["company_name"] as? String, "")
    }

    func testRequestSendsTrimmedCompanyName() {
        let body = AddressRequest(city: "London", state: "England", country: "GB").withCompanyName("  Adunni Fashion Ltd ").build()
        XCTAssertEqual(body["company_name"] as? String, "Adunni Fashion Ltd")
    }

    func testRequestWithNilCompanyNameLeavesItOut() {
        let body = AddressRequest(city: "Ikeja", state: "Lagos", country: "NG").withCompanyName(nil).build()
        XCTAssertNil(body["company_name"])
    }
}

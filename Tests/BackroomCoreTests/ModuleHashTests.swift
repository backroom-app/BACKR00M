import Foundation
import Testing
@testable import BackroomCore

struct ModuleHashTests {
    private func hex(_ data: Data?) -> String? {
        data.map { Array($0).hex }
    }

    @Test func namesAreReadWithoutCaseOrDashes() {
        #expect(ModuleHash(name: "sha-256") == .sha256)
        #expect(ModuleHash(name: "Sha1") == .sha1)
        #expect(ModuleHash(name: "SHA-3") == nil)
    }

    @Test func digestsMatchThePublishedValuesForAbc() {
        let abc = Data("abc".utf8)
        #expect(hex(ModuleHash.sha1.digest(abc)) == "a9993e364706816aba3e25717850c26c9cd0d89d")
        #expect(hex(ModuleHash.sha256.digest(abc)) == "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad")
        #expect(hex(ModuleHash.sha384.digest(abc)) == "cb00753f45a35e8bb5a03d699ac65007272c32ab0eded1631a8b605a43ff5bed8086072ba1e7cc2358baeca134c825a7")
        #expect(hex(ModuleHash.sha512.digest(abc)) == "ddaf35a193617abacc417349ae20413112e6fa4e89a97ea20a9eeee64b55d39a2192992a274fc1a836ba3c23a3feebbd454d4423643ce80e2a9ac94fa54ca49f")
        #expect(hex(ModuleHash.md5.digest(abc)) == "900150983cd24fb0d6963f7d28e17f72")
    }

    @Test func hmacMatchesTheFirstPublishedTestCase() {
        let key = Data(repeating: 0x0b, count: 20)
        let data = Data("Hi There".utf8)
        #expect(hex(ModuleHash.sha1.hmac(data, key: key)) == "b617318655057264e28bc0b6fb378c8ef146be00")
        #expect(hex(ModuleHash.sha256.hmac(data, key: key)) == "b0344c61d8db38535ca8afceaf0bf12b881dc200c9833da726e9376c2e32cff7")
        #expect(hex(ModuleHash.sha384.hmac(data, key: key)) == "afd03944d84895626b0825f4ab46907f15f9dadbe4101ec682aa034c7cebc59cfaea9ea9076ede7f4af152e8b2fa9cb6")
        #expect(hex(ModuleHash.sha512.hmac(data, key: key)) == "87aa7cdea5ef619d4ff0b4241a1d6cb02379f4e2ce4ec2787ad0b30545e17cdedaa833b7d6b8a702038b274eaea3f4e4be9d914eeb61f1702e696c203a126854")
    }

    @Test func md5HasNoHmac() {
        #expect(ModuleHash.md5.hmac(Data("x".utf8), key: Data([1])) == nil)
    }
}

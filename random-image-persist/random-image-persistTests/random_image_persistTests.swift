//
//  random_image_persistTests.swift
//  random-image-persistTests
//
//  Created by Philippe Blanchette on 2025-08-04.
//

import XCTest
@testable import random_image_persist

final class random_image_persistTests: XCTestCase {
    
    override func setUpWithError() throws {
        // Put setup code here. This method is called before the invocation of each test method in the class.
    }
    
    override func tearDownWithError() throws {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
    }
    
    @MainActor
    func testViewModelErrors() async throws {
        let imageListViewModel = MockedRemoteImageListViewModel(imageService: MockedImageServiceError())
        await imageListViewModel.fetchImages()
        
        // Making sure we are not crashing in case the service throws an error when fetching
        XCTAssert(imageListViewModel.images.isEmpty)
        XCTAssert(imageListViewModel.loadingState == .loaded)
        
    }
    
    func testCacheRepositoryWrite_simpleKey() async throws {
        let cacheRepository = LocalCacheRepository()
        let key = "1234"
        
        XCTAssertNoThrow(try cacheRepository.save(image: CachedImageDTO(author: "test_author", image: "123456".data(using: .utf8)!), key: key))
        XCTAssertNotNil(cacheRepository.retrieveData(for: key))
    }
    
    func testCacheRepositoryWrite_complexKey() async throws {
        let cacheRepository = LocalCacheRepository()
        let key = "http://45789.com/test/1234"
        let safeFileKey = key.addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? UUID().uuidString

        XCTAssertNoThrow(try cacheRepository.save(image: CachedImageDTO(author: "test_author", image: "123456".data(using: .utf8)!), key: key))
        
        XCTAssertNotNil(cacheRepository.retrieveData(for: safeFileKey))
    }
    
    func testCacheRepositoryWrite_keyExists() async throws {
        let cacheRepository = LocalCacheRepository()
        let key = "http://45789.com/test/1234"
        let safeFileKey = key.addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? UUID().uuidString
        
        let allKeys = cacheRepository.allKeys
        
        XCTAssert(allKeys.contains(where: { $0 == safeFileKey }))
    }
    
    func testCacheRepositoryWrite_allKey() async throws {
        let cacheRepository = LocalCacheRepository()
        let key = "1234"
        
        XCTAssertNoThrow(try cacheRepository.save(image: CachedImageDTO(author: "test_author", image: "123456".data(using: .utf8)!), key: key))
        XCTAssert(!cacheRepository.allKeys.isEmpty)
    }
    
}

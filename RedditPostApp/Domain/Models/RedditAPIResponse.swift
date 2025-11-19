//
//  RedditAPIResponse.swift
//  RedditPostApp
//
//  Created by Ricardo on 18/11/25.
//

struct RedditListingResponse: Encodable, @nonisolated Decodable {
    let data: ListingData
}

struct ListingData: Encodable, @nonisolated Decodable {
    let after: String?
    let children: [PostChild]
}

struct PostChild: Encodable, @nonisolated Decodable {
    let data: Post
}

//
//  YoutubeService.swift
//  Summit
//
//  Created by Akhil Boda on 9/11/2025.
//

import Foundation

 class YouTubeService {
    
    static let shared = YouTubeService()
    private init() {}
    
    // compute apiKey by reading from GoogleService-Info.plist
    var apiKey: String {
        guard let filePath = Bundle.main.path(forResource: "GoogleService-Info", ofType: "plist") else {
            print("There was an issue accessing GoogleService_Info.plist")
            return ""
        }
        
        // cast plist to a swift dictionary
        let plist = NSDictionary(contentsOfFile: filePath)
        
        guard let value = plist?.object(forKey: "API_KEY") as? String else {
            print("Unable to find API_KEY in plist")
            return ""
        }
        
        return value
    }
    
 func searchVideos(query: String,
                       maxResults: Int = 5) async throws -> [YouTubeVideo] {
         
         let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
         guard !trimmed.isEmpty else { return [] }
         
         guard let encodedQ = trimmed.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) else {
             return []
         }
         
         let urlString =
         "https://www.googleapis.com/youtube/v3/search" +
         "?part=snippet" +
         "&type=video" +
         "&maxResults=\(maxResults)" +
         "&safeSearch=strict" +
         "&videoEmbeddable=true" +
         "&relevanceLanguage=en" +
         "&q=\(encodedQ)" +
         "&key=\(apiKey)"
         
         guard let url = URL(string: urlString) else { return [] }
         
         let (data, _) = try await URLSession.shared.data(from: url)
         
         let decoded = try JSONDecoder().decode(YouTubeSearchResponse.self, from: data)
         
         return decoded.items.compactMap { item in
             guard let videoId = item.id.videoId else { return nil }
             
             let thumbString = item.snippet.thumbnails.high?.url
                 ?? item.snippet.thumbnails.medium?.url
             let thumbURL = thumbString.flatMap(URL.init)
             
             return YouTubeVideo(
                 videoId: videoId,
                 title: item.snippet.title,
                 description: item.snippet.description,
                 thumbnailURL: thumbURL
             )
         }
     }
 }

// MARK: - Internal response structs


private struct YouTubeSearchResponse: Decodable {
    let items: [Item]
    
    struct Item: Decodable {
        let id: Id
        let snippet: Snippet
        
        struct Id: Decodable { let videoId: String? }
        
        struct Snippet: Decodable {
            let title: String
            let description: String
            let thumbnails: Thumbnails
            
            struct Thumbnails: Decodable {
                let medium: Thumb?
                let high: Thumb?
                
                struct Thumb: Decodable { let url: String }
            }
        }
    }
}

//
//  Gemini.swift
//  productivity-app
//
//  Created by csuftitan on 11/16/26.
//

import Foundation

struct ParsedContribution: Codable {
    var title: String
    var category: String
    var dueDate: String?
}

struct GeminiResponse: Codable {
    var candidates: [Candidate]
    
    struct Candidate: Codable {
        var content: Content?
    }
    
    struct Content: Codable {
        var parts: [Part]
    }
    
    struct Part: Codable {
        var text: String?
    }
}
enum GeminiError: Error {
    case badURL
    case badStatus(Int, String)
    case emptyResponse
}
struct Gemini {
    static let model = "gemini-3.5-flash-lite"
    
    func parse (_ userText: String) async throws -> ParsedContribution {
        guard let url = URL(string: "https://generativelanguage.googleapis.com/v1beta/models/\(Self.model):generateContent") else {
            throw GeminiError.badURL
        }
        
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        
        formatter.dateFormat = "EEEE, yyyy-MM-dd"
        let today = formatter.string(from: .now)
        
        let prompt = """
        Today is \(today). Turn the user's text into one task. \
        Convert relevant dates  like "Friday" or "tomorrow" into YYYY-MM-DD.
        User text: \(userText)
        """
        
        let schema: [String: Any] = [
            "type": "object",
            "properties" : [
                "title" : ["type": "string"],
                "category" : ["type": "string", "enum": ["School", "Personal", "Work"]],
                "dueDate" : ["type": ["string", "null"], "description": "YYYY-MM-DD, or null if no date is mentioned"],
            ],
            "required": ["title", "category"]
        ]
        
        let body: [String: Any] = [
            "contents": [["parts": [["text": prompt]]]],
            "generationConfig": [
                "responseFormat": [
                    "text": [
                        "mimeType": "APPLICATION_JSON",
                        "schema": schema
                    ]
                ]
            ]
        ]
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(Secret.geminiKey, forHTTPHeaderField: "x-goog-api-key")
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        
        for attempt in 1...3 {
            let (data, response) = try await URLSession.shared.data(for: request)
            let code = (response as? HTTPURLResponse)?.statusCode ?? 0
            if code == 200 {
                let decoded = try JSONDecoder().decode(GeminiResponse.self, from: data)
                let text = decoded.candidates.first?.content?.parts.compactMap { $0.text }.joined() ?? ""
                guard !text.isEmpty else { throw GeminiError.emptyResponse }
                return try JSONDecoder().decode(ParsedContribution.self, from: Data(text.utf8))
            }
            let retryable = code == 503
            if retryable && attempt < 3 {
                try await Task.sleep(for: .seconds(2))
            } else {
                throw GeminiError.badStatus(code, String(data: data, encoding: .utf8) ?? "")
            }
        }
        throw GeminiError.emptyResponse
    }
}

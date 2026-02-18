//
//  FirebaseAI.swift
//  Summit
//
//  Created by Akhil Boda on 3/11/2025.
//

import Firebase
import FirebaseAI
import FirebaseAILogic
import FirebaseFirestore

// Using codable to reliably decode gemini resposne
struct InterestResponse: Codable {
    let interests: [String]
}

struct AiInsight: Codable {
    let title: String
    let message: String
}

// Extract relevant details from unit
struct EncodableUnit: Encodable {
    let unitCode: String
    let unitName: String
    let year: Int
    let Semester: Semester
    let mark: String
}

extension FirebaseController {
/// method performs query to Gemini and returns up to 10 string results matching user's search input
    func fetchSuggestedInterests(query: String) async throws -> [String] {
        
        // model prompt including user search query
        let prompt = """
        You are a career guidance assistant.
        Suggest up to 10 concise and relevant career interests related to "\(query)".
        Focus on clear, short professional or academic disciplines.
        Return your answer following the provided JSON schema only.
        """

        // JSON schema enforcing a structured output
        // The individual item in the array must be a string.
        let interestItemSchema = Schema.string()
        
        // The top-level array property ("interests") is an array of those strings.
        let interestsArraySchema = Schema.array(
            items: interestItemSchema,
            description: "A list of concise, relevant career interest titles based on the search term."
            // Note: maxItems is implicitly handled by the prompt ("Suggest up to 10...")
        )
        
        // The final Schema.object wraps the array and marks it as required.
        let careerInterestsSchema = Schema.object(
            properties: ["interests": interestsArraySchema]
        )

        // Define the Generation Configuration
        let config = GenerationConfig(
            responseMIMEType: "application/json", // Enforces JSON output
            responseSchema: careerInterestsSchema // Provides the JSON blueprint
        )
        
        // define model adhering to JSON schema
        let model = FirebaseController.shared.ai.generativeModel(
            modelName: "gemini-2.5-flash",
            generationConfig: config
        )

        // Call Gemini with schema enforcement
        let response = try await model.generateContent(prompt)

        // check response for nil
        guard let jsonString = response.text else {
            print("Nil JSON string returned: \(response)")
            return []
        }
        
        // Convert the JSON string to Data
        guard let jsonData = jsonString.data(using: .utf8) else {
            print("An error occcurred trying to decode JSON response: \(jsonString)")
            return []
        }
                
        // Decode the Data into Codable Swift struct
        let decoder = JSONDecoder()
        let resultObject = try decoder.decode(InterestResponse.self, from: jsonData)
        
        // Return the simple array of strings if decoding was successful
        return resultObject.interests
    }
    
    func generateMotivationalMessage() async throws -> String {
        let prompt = "Generate a single, short and fun, one liner motivation message for study companion app designed to help Monash University student improve their WAM and study experience. Only include the sentence as this is to be display in an app."
        
        // standard model
        let model = FirebaseController.shared.ai.generativeModel(modelName: "gemini-2.5-flash")
        
        let response = try await model.generateContent(prompt)
        
        return response.text ?? ""
        
    }
    
    func generateInsight() async throws -> AiInsight {
        // 1. Define the properties first
        let insightProperties: [String: Schema] = [
            "title": .string(description: "A concise, engaging headline or summary of the primary academic insight (e.g., 'Strong Upward Trend' or 'Area for Review')."),
            
            "message": .string(description: "A detailed, constructive message elaborating on the finding. This should reference specific units or trends and provide helpful context to the user.")
        ]

        // 2. Define the overall Schema object
        let academicInsightSchema = Schema.object(
            properties: insightProperties,
            description: "A structured academic insight generated from analyzing the user's array of unit data. The output must summarize the performance trend, identify key areas of strength or weakness, and offer contextual feedback or motivation."
        )
        
        
        
        // get user all units
        let allUnits = try await getAllUnits()
        
        let cleanUnits: [EncodableUnit] = allUnits.map { unit in
            EncodableUnit(unitCode: unit.unitCode, unitName: unit.unitName, year: unit.year, Semester: unit.semester, mark: unit.mark ?? "0")
        }
        
        // Convert  array of units into a JSON string for the prompt
        let unitDataJSON = try JSONEncoder().encode(cleanUnits)
        
        let unitDataString = String(data: unitDataJSON, encoding: .utf8) ?? ""

        let prompt = """
        Analyze the following academic unit data to generate a structured insight, provide a clean paragraphed response:
        \(unitDataString)
        """

        let config = GenerationConfig(
            responseMIMEType: "application/json",
            responseSchema: academicInsightSchema
        )

        let model = FirebaseController.shared.ai.generativeModel(modelName: "gemini-2.5-flash", generationConfig: config)
        
        let response = try await model.generateContent(prompt)
        
        guard let jsonString = response.text else {
            print("Error retrieving JSON string from response.")
            return AiInsight(title: "", message: "")
            
        }
        
        print(String(describing: jsonString))
        
        guard let jsonData = jsonString.data(using: .utf8) else  {
            print("Error converting JSON string to data.")
            return AiInsight(title: "", message: "")
        }
        
        let insight: AiInsight = try! JSONDecoder().decode(AiInsight.self, from: jsonData)
        return insight
    }
        
}

// For youtube
extension FirebaseController {
    func fetchRecommendedVideoQueries(transcript: [UnitLite]) async throws -> [String] {
        // 1. Get user career interests
        guard let careerInterests = user?.careerInterests else {
            print("Unable to unwrap user career interests")
            return []
        }
        
        // 2. Encode transcript to JSON string
        let transcriptJSONData = try JSONEncoder().encode(transcript)
        let transcriptJSONString = String(data: transcriptJSONData, encoding: .utf8) ?? "[]"
        
        // 3. Define the input schema (careerInterests + transcript)
        //    This isn’t the output — it’s what you describe to Gemini so it knows your context.
        let unitProperties: [String: Schema] = [
            "code": .string(description: "Unit code, e.g., FIT3178"),
            "name": .string(description: "Full name of the unit, e.g., iOS Application Development"),
            "mark": .string(description: "Numeric grade if available (0–100) or null if in progress")
        ]
        
        let unitArraySchema = Schema.array(
            items: .object(
                properties: unitProperties,
                description: "Array of units the student has studied, each with code, name, and grade."
            ),
            description: "Full transcript containing all academic units and grades."
        )
        
        let inputObjectSchema = Schema.object(
            properties: [
                "careerInterests": .array(
                    items: .string(description: "A short descriptive label of a student's career interest (e.g., Cybersecurity, iOS Development, Data Science)."),
                    description: "Array of the student's primary career interests."
                ),
                "transcript": unitArraySchema
            ],
            description: "Structured input describing the student's academic record and career interests."
        )
        
        // 4. Define the **output schema** (an array of 3–5 search queries)
        let queryArraySchema = Schema.array(
            items: .string(
                description: """
                A concise YouTube search query (max ~80 characters) directly related \
                to an IT/CS topic, unit concept, or career skill the student should explore. \
                Each string should be a clean search term, no explanations or punctuation.
                """
            ),
            description: """
            A JSON array of 3 to 5 short YouTube search queries tailored to the student's \
            transcript and career interests.
            """
        )
        
        // 5. Set up configuration
        let config = GenerationConfig(
            responseMIMEType: "application/json",
            responseSchema: queryArraySchema
        )
        
        let model = FirebaseController.shared.ai.generativeModel(
            modelName: "gemini-2.5-flash",
            generationConfig: config
        )
        
        // 6. Build prompt (concise, structured, AI-friendly)
        let careerJSON = try JSONEncoder().encode(careerInterests)
        let careerJSONString = String(data: careerJSON, encoding: .utf8) ?? "[]"
        
        let prompt = """
        You are SummitAI, an academic advisor for university IT students.
        
        Input (JSON object):
        {
            "careerInterests": \(careerJSONString),
            "transcript": \(transcriptJSONString)
        }
        
        Task:
        - Analyse both arrays to identify important, weak, or relevant topics.
        - Suggest 3 to 5 concise YouTube search queries (max 80 chars each).
        - Focus on skills, subjects, and tools useful to the student's learning goals.
        - Only return a pure JSON array of strings — no objects, no explanations.
        """
        print(careerJSONString)
        print(transcriptJSONString)
        // 7. Generate response
        let response = try await model.generateContent(prompt)
        
        guard let jsonString = response.text else {
            print("AI Video Queries: No text in response.")
            return []
        }
        
        // Debug
        print("AI Video Queries raw:\n\(jsonString)")
        
        guard let jsonData = jsonString.data(using: .utf8) else {
            print("AI Video Queries: Could not convert response text to Data.")
            return []
        }
        
        // 8. Parse and clean output
        let queries = try JSONDecoder().decode([String].self, from: jsonData)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        
        if queries.isEmpty {
            print("AI Video Queries: Empty result after cleaning.")
            return []
        }
        
        return Array(queries.prefix(5))
    }
}

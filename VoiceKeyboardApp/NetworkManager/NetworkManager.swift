//
//  NetworkManager.swift
//  VoiceKeyboardApp
//
//  Created by Алам Мамедов on 17.10.25.
//

import Foundation

enum NetworkError: Error {
    case noAPIKey
    case noFile
    case serverError(String)
    case unknown
}

class NetworkManager {
    static let shared = NetworkManager()

    private init() {}

    func uploadAudioFile(fileURL: URL, completion: @escaping (Result<String, Error>) -> Void) {
        guard let apiKey = SharedSettings.getAPIKey(), !apiKey.isEmpty else {
            completion(.failure(NetworkError.noAPIKey))
            return
        }
        
        guard let url = URL(string: "https://api.groq.ai/v1/whisper/transcriptions") else {
            completion(.failure(NetworkError.unknown))
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")

        let boundary = "Boundary-\(UUID().uuidString)"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        var data = Data()

        let filename = fileURL.lastPathComponent
        let mimetype = "audio/m4a"

        if let fileData = try? Data(contentsOf: fileURL) {
            data.append("--\(boundary)\r\n".data(using: .utf8)!)
            data.append("Content-Disposition: form-data; name=\"file\"; filename=\"\(filename)\"\r\n".data(using: .utf8)!)
            data.append("Content-Type: \(mimetype)\r\n\r\n".data(using: .utf8)!)
            data.append(fileData)
            data.append("\r\n".data(using: .utf8)!)
        } else {
            completion(.failure(NetworkError.noFile))
            return
        }

        data.append("--\(boundary)\r\n".data(using: .utf8)!)
        data.append("Content-Disposition: form-data; name=\"model\"\r\n\r\n".data(using: .utf8)!)
        data.append("whisper-1\r\n".data(using: .utf8)!)

        data.append("--\(boundary)--\r\n".data(using: .utf8)!)

        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 60
        config.timeoutIntervalForResource = 120
        let session = URLSession(configuration: config)

        let task = session.uploadTask(with: request, from: data) { responseData, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }

            guard let httpResp = response as? HTTPURLResponse else {
                completion(.failure(NetworkError.unknown))
                return
            }

            guard (200...299).contains(httpResp.statusCode) else {
                let text = responseData.flatMap { String(data: $0, encoding: .utf8) } ?? "Unknown"
                completion(.failure(NetworkError.serverError("Status \(httpResp.statusCode): \(text)")))
                return
            }

            guard let d = responseData else {
                completion(.failure(NetworkError.unknown))
                return
            }

            if let json = try? JSONSerialization.jsonObject(with: d, options: []) as? [String: Any],
               let text = json["text"] as? String {
                completion(.success(text))
                return
            }

            if let plain = String(data: d, encoding: .utf8) {
                completion(.success(plain))
                return
            }

            completion(.failure(NetworkError.unknown))
        }
        task.resume()
    }
}

//
//  URLSessionAPIClient.swift
//  XpertAlertsNewV
//
//  Created by IOS DEV on 08/09/26.
import Foundation

final class URLSessionAPIClient: APIClient {
    
    func request(endpoint: String,
                 method: String,
                 queryItems: [URLQueryItem]) async throws -> Data {
        
        guard var components = URLComponents(string: endpoint) else {
            throw URLError(.badURL)
        }
        
        components.queryItems = queryItems
        
        guard let url = components.url else {
            
            throw URLError(.badURL)
        }
        
        
        print("FINAL API URL:")
        print(url.absoluteString)
        
        
  //      print("Request URL:" , url)
        
        var request = URLRequest(url: url)
        
        request.httpMethod = method
        
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        
      
        let data: Data
        let response: URLResponse

        do {
            (data, response) = try await URLSession.shared.data(for: request)
        } catch {
            let nsError = error as NSError

            print("API REQUEST FAILED")
            print("Endpoint:", components.path)
            print("Error domain:", nsError.domain)
            print("Error code:", nsError.code)
            print("Error description:", nsError.localizedDescription)
            print("Underlying error:", nsError.userInfo[NSUnderlyingErrorKey] ?? "None")

            throw error
        }

        
   
        guard let httpResponse = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }

        // Check whether the backend has invalidated this session.
        if let json = try? JSONSerialization.jsonObject(with: data),
           let responseArray = json as? [[String: Any]] {

            let sessionExpired = responseArray.contains {
                ($0["errorCode"] as? Int) == 412
            }

            if sessionExpired {
                print("SESSION EXPIRED: Logged in on another device.")

                NotificationCenter.default.post(
                    name: .sessionExpired,
                    object: nil
                )

                throw SessionExpiredError()
            }
        }
        guard 200...299 ~= httpResponse.statusCode else {

            print("HTTP STATUS CODE:", httpResponse.statusCode)

            if let responseString = String(data: data, encoding: .utf8) {
                print("SERVER RESPONSE:", responseString)
            }

            if httpResponse.statusCode == 404 {
                throw APIClientError.serverNotFound
            }

            throw APIClientError.serverError(httpResponse.statusCode)
        }

        return data

    }
}





//djhfabsdhfvgdshfgvd



//
//  ApiRequest.swift
//  InteractiveAvatarDemo
//
//  Created by Hwan Moon Lee on 3/18/25.
//

import Foundation
import Alamofire

/// A failed API call, carrying whatever the server said about why.
struct ApiError: LocalizedError {
    let statusCode: Int?
    let apiCode: Int?
    let message: String?
    let underlying: Error

    init(statusCode: Int?, body: Data?, underlying: Error) {
        self.statusCode = statusCode
        self.underlying = underlying

        let json = body.flatMap { try? JSONSerialization.jsonObject(with: $0) as? [String: Any] }
        apiCode = json?["code"] as? Int
        // Validation failures put the detail in `data`, everything else in `message`.
        if let detail = json?["data"] as? [[String: Any]] {
            message = detail.compactMap { $0["message"] as? String }.joined(separator: ", ")
        } else {
            message = json?["message"] as? String
        }
    }

    /// `true` when the account simply needs topping up, which is worth telling
    /// the user apart from a genuine fault.
    var isOutOfCredits: Bool {
        apiCode == 4033
    }

    var errorDescription: String? {
        if let message, !message.isEmpty {
            return message
        }
        if let statusCode {
            return "Request failed with status \(statusCode)."
        }
        return underlying.localizedDescription
    }
}

/// How a request authenticates. LiveAvatar takes the account API key for
/// everything except `sessions/start`, which wants the short-lived session
/// token minted by `sessions/token`.
enum ApiAuth {
    case apiKey
    case bearer(String)
}

struct ApiRequest<ResponseType: Decodable> {
    var baseUrl: String = ApiConfig.baseUrl
    let endpoint: String
    let method: HTTPMethod
    var parameters: Parameters? = nil
    var auth: ApiAuth = .apiKey
    var headers: HTTPHeaders = HTTPHeaders()
    var decoder: JSONDecoder = JSONDecoder.apiResponseDecoder
}

extension JSONDecoder {
    static var apiResponseDecoder: JSONDecoder {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return decoder
    }
}

extension ApiRequest {
    var requestUrl: String {
        "\(baseUrl)\(endpoint)"
    }
    var encoding: ParameterEncoding {
        (method == .get || method == .delete) ? URLEncoding(arrayEncoding: .noBrackets, boolEncoding: .literal) : JSONEncoding.default
    }
}

extension ApiRequest {
    func request() async throws -> ResponseType {
        return try await withCheckedThrowingContinuation { continuation in
            var headers = self.headers
            switch auth {
            case .apiKey:
                headers.add(name: "X-API-KEY", value: ApiConfig.apiKey)
            case .bearer(let token):
                headers.add(name: "Authorization", value: "Bearer \(token)")
            }
            headers.add(name: "Accept", value: "application/json")

            AF.request(requestUrl,
                       method: method,
                       parameters: parameters,
                       encoding: encoding,
                       headers: headers)
            .validate(statusCode: 200..<300)
            .responseData { response in
                do {
                    switch response.result {
                    case .success(let data):
                        print ("\(String(data: data, encoding: .utf8) ?? "")")
                        let decodedResponse = try decoder.decode(ResponseType.self, from: data)
                        continuation.resume(returning: decodedResponse)
                    case .failure(let error):
                        // Alamofire's validation error only carries the status
                        // code; the reason is in the body ("No credits
                        // available for start session"), so surface that.
                        let apiError = ApiError(
                            statusCode: response.response?.statusCode,
                            body: response.data,
                            underlying: error
                        )
                        print("❌ \(method.rawValue) \(endpoint) — \(apiError.localizedDescription)")
                        continuation.resume(throwing: apiError)
                    }
                } catch {
                    print("❌ \(method.rawValue) \(endpoint) — decoding failed: \(error)")
                    continuation.resume(throwing: error)
                }
            }
        }
    }
    
    
}

protocol RequestParamsProtocol: Codable {
    func asDictionary() -> [String: Any]
}

extension RequestParamsProtocol {
    func asDictionary() -> [String: Any] {
        let encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .convertToSnakeCase
        guard let data = try? encoder.encode(self),
              let dictionary = try? JSONSerialization.jsonObject(with: data, options: .allowFragments) as? [String: Any] else {
            return [:]
        }
        return dictionary
    }
}

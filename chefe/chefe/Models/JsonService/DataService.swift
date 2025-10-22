//
//  ExerciseService.swift
//  Muscle evolution
//
//  Created by João Pedro Pioltini de Oliveira on 13/07/25.
//

import Foundation


/// Enum que representa os possíveis erros ao fazer a requisição do json
enum RequestError: Error {
    ///Url inválida
    case invalidURL
    ///Erro no request
    case errorRequest(error: String)
}

struct DataService {
    func fetchData() async throws -> Result <[Recipe], RequestError>{
        
        guard let url = Bundle.main.url(forResource: "jsonformatter", withExtension: "json")
        else{
            return .failure(.invalidURL)
        }
        print("json encontrado em:", url)
        
        do{
            let data = try Data(contentsOf: url)
            let exerciseObjects = try JSONDecoder().decode([Recipe].self, from: data)
            return .success(exerciseObjects)
        }
        catch{
            throw RequestError.errorRequest(error: error.localizedDescription)
        }
    }
}



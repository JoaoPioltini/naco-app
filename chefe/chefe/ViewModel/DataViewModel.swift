//
//  DataViewModel.swift
//  chefe
//
//  Created by João Pedro Pioltini de Oliveira on 21/10/25.
//

import Foundation
import Combine

class DataViewModel: ObservableObject{
    @Published var recipes: [Recipe] = []
    let dataService = DataService()
    
    func loadRecipes() async{
        do{
            let result = try await dataService.fetchData()
            switch result{
            case .success(let recipes):
                self.recipes = recipes
            case .failure(let error):
                print("erro ao carregar a mensagem")
            }
        }
        catch{
            print("Erro")
        }
        
    }
}

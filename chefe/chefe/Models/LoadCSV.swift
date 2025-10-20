//
//  LoadCSV.swift
//  chefe
//
//  Created by Luigj Gu on 20/10/25.
//

import Foundation

protocol CSVLoadable {
    init?(raw: [String])
}

extension CSVLoadable {
    //Função para ler CSV e salvar em uma Struct
    static func loadCSV(from csvName: String) -> [Self] {
        var csvToStruct = [Self]()
        
        guard let filePath = Bundle.main.path(forResource: csvName, ofType: "csv") else {
            return []
        }
        
        var data = ""
        do {
            data = try String(contentsOfFile: filePath)
        } catch {
            print(error)
            return []
        }
        
        var rows = data.components(separatedBy: "\n")
        let columnCount = rows.first?.components(separatedBy: ";").count
        rows.removeFirst()
        
        for row in rows {
            let csvColumns = row.components(separatedBy: ";")
            if csvColumns.count == columnCount {
                let genericStruct = Self.init(raw: csvColumns)
                csvToStruct.append(genericStruct!)
            }
        }
        return csvToStruct
    }
}

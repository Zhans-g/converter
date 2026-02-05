//
//  ViewModel.swift
//  Converter
//
//  Created by Zhanserik Aldibay on 05.02.2026.
//

import UIKit
import Combine

class ViewModel {
    // Входные данные от пользователя
    @Published var celsiusInput: String = ""
    
    // Выходные данные для интерфейса
    @Published var fahrenheitOutput: String = ""
    @Published var backgroundColor: UIColor = .systemBackground
    
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        setupBindings()
    }
    
    private func setupBindings() {
        $celsiusInput
            .map { value -> String in
                guard let celsius = Double(value) else { return "" }
                let fahrenheit = (celsius * 9/5) + 32
                return String(format: "%.2f", fahrenheit)
            }
            .assign(to: \.fahrenheitOutput, on: self)
            .store(in: &cancellables)
        
        $celsiusInput
            .map { value -> UIColor in
                guard let celsius = Double(value) else { return .systemBackground }
                if celsius <= 0 {
                    return UIColor(red: 0.85, green: 0.95, blue: 1.0, alpha: 1.0) 
                } else if celsius >= 35 {
                    return UIColor(red: 1.0, green: 0.85, blue: 0.8, alpha: 1.0)  
                } else {
                    return .systemBackground
                }
            }
            .assign(to: \.backgroundColor, on: self)
            .store(in: &cancellables)
    }
    
    func reset() {
        celsiusInput = ""
    }
}

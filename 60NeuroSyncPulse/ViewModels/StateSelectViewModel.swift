//
//  StateSelectViewModel.swift
//  60NeuroSyncPulse
//
//  Created by Роман Главацкий on 21.01.2026.
//

import Foundation
import Combine

class StateSelectViewModel: ObservableObject {
    @Published var selectedState: PhysioState?
    
    let availableStates = PhysioState.allCases
    
    func selectState(_ state: PhysioState) {
        selectedState = state
    }
}

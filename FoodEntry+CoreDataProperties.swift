//
//  FoodEntry+CoreDataProperties.swift
//  FoodDiaryApp
//
//  Created by Rhythm Peng on 2025/8/21.
//
//

import Foundation
import CoreData


extension FoodEntry {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<FoodEntry> {
        return NSFetchRequest<FoodEntry>(entityName: "FoodEntry")
    }

    @NSManaged public var calories: Double
    @NSManaged public var aiSuggestion: String?
    @NSManaged public var foodDescription: String?
    @NSManaged public var id: UUID?
    @NSManaged public var name: String?
    @NSManaged public var timestamp: Date?

}

extension FoodEntry : Identifiable {

}

//
//  Models.swift
//  EcoTeen
//
//  Created by Abhijyot Chadha on 8/1/25.
//

import Foundation

struct CarbonFootprintData: Codable {
    var id = UUID()
    var date = Date()
    
    // Travel
    var carMiles: Double = 0.0
    var busMiles: Double = 0.0
    
    // Digital Usage
    var screenTimeHours: Double = 0.0
    
    // Diet
    var totalFoodKg: Double = 0.0
    var meatKg: Double = 0.0
    
    // Plastic Usage
    var plasticBottlesBagsCups: Int = 0
    var plasticUtensils: Int = 0
    
    // Water Usage
    var showerMinutes: Double = 0.0
    
    // Emission Factors (kg CO2) - Updated for better accuracy
    static let carEmissionFactor = 0.411 // kg CO2 per mile (EPA 2023 average)
    static let busEmissionFactor = 0.064 // kg CO2 per mile (public transit average)
    static let screenTimeEmissionFactor = 0.05 // kg CO2 per hour (teenager-friendly calculation)
    static let foodEmissionFactor = 1.5 // kg CO2 per kg non-meat food (teenager-friendly calculation)
    static let meatEmissionFactor = 6.5 // kg CO2 per kg meat (teenager-friendly calculation)
    static let plasticItemEmissionFactor = 0.02 // kg CO2 per item (teenager-friendly calculation)
    static let plasticUtensilEmissionFactor = 0.005 // kg CO2 per utensil (teenager-friendly calculation)
    static let waterEmissionFactor = 0.002 // kg CO2 per minute (teenager-friendly calculation)
    static let averageMealWeight = 0.4 // kg per meal (teenager average)
    
    var travelEmissions: Double {
        return (carMiles * CarbonFootprintData.carEmissionFactor) + 
               (busMiles * CarbonFootprintData.busEmissionFactor)
    }
    
    var digitalEmissions: Double {
        return screenTimeHours * CarbonFootprintData.screenTimeEmissionFactor
    }
    
    var dietEmissions: Double {
        let nonMeatFood = totalFoodKg - meatKg
        return (nonMeatFood * CarbonFootprintData.foodEmissionFactor) + 
               (meatKg * CarbonFootprintData.meatEmissionFactor)
    }
    
    var plasticEmissions: Double {
        return Double(plasticBottlesBagsCups) * CarbonFootprintData.plasticItemEmissionFactor +
               Double(plasticUtensils) * CarbonFootprintData.plasticUtensilEmissionFactor
    }
    
    var waterEmissions: Double {
        return showerMinutes * CarbonFootprintData.waterEmissionFactor
    }
    
    var totalDailyEmissions: Double {
        return travelEmissions + digitalEmissions + dietEmissions + plasticEmissions + waterEmissions
    }
    
    var totalAnnualEmissions: Double {
        return totalDailyEmissions * 365
    }
    
    var travelPercentage: Double {
        guard totalDailyEmissions > 0 else { return 0 }
        return (travelEmissions / totalDailyEmissions) * 100
    }
    
    var digitalPercentage: Double {
        guard totalDailyEmissions > 0 else { return 0 }
        return (digitalEmissions / totalDailyEmissions) * 100
    }
    
    var dietPercentage: Double {
        guard totalDailyEmissions > 0 else { return 0 }
        return (dietEmissions / totalDailyEmissions) * 100
    }
    
    var plasticPercentage: Double {
        guard totalDailyEmissions > 0 else { return 0 }
        return (plasticEmissions / totalDailyEmissions) * 100
    }
    
    var waterPercentage: Double {
        guard totalDailyEmissions > 0 else { return 0 }
        return (waterEmissions / totalDailyEmissions) * 100
    }
    
    // Static method for calculating emissions from individual values
    static func calculateEmissions(
        carMiles: Double,
        busMiles: Double,
        screenTimeHours: Double,
        totalFoodKg: Double,
        meatKg: Double,
        plasticBottlesBagsCups: Int,
        plasticUtensils: Int,
        showerMinutes: Double
    ) -> (travel: Double, digital: Double, diet: Double, plastic: Double, water: Double) {
        
        let travel = (carMiles * carEmissionFactor) + (busMiles * busEmissionFactor)
        let digital = screenTimeHours * screenTimeEmissionFactor
        let nonMeatFood = totalFoodKg - meatKg
        let diet = (nonMeatFood * foodEmissionFactor) + (meatKg * meatEmissionFactor)
        let plastic = Double(plasticBottlesBagsCups) * plasticItemEmissionFactor + Double(plasticUtensils) * plasticUtensilEmissionFactor
        let water = showerMinutes * waterEmissionFactor
        
        return (travel: travel, digital: digital, diet: diet, plastic: plastic, water: water)
    }
}

struct CarbonFootprintResult: Codable {
    let id = UUID()
    let date: Date
    let dailyEmissions: Double
    let annualEmissions: Double
    let travelPercentage: Double
    let digitalPercentage: Double
    let dietPercentage: Double
    let plasticPercentage: Double
    let waterPercentage: Double
    let footprintData: CarbonFootprintData
    
    var impactLevel: String {
        switch dailyEmissions {
        case 0..<5:
            return "Excellent"
        case 5..<10:
            return "Good"
        case 10..<15:
            return "Average"
        case 15..<20:
            return "High"
        default:
            return "Very High"
        }
    }
    
    var tips: [String] {
        var suggestions: [String] = []
        
        // Travel-specific tips based on actual usage
        if footprintData.carMiles > 20 {
            suggestions.append("You drove \(Int(footprintData.carMiles)) miles today! Try carpooling or using public transport for long trips")
        } else if footprintData.carMiles > 10 {
            suggestions.append("Consider walking or biking for trips under 2 miles instead of driving")
        } else if footprintData.busMiles > 15 {
            suggestions.append("Great job using the bus! You could also try carpooling with friends to split emissions even more")
        }
        
        // Digital usage tips based on screen time
        if footprintData.screenTimeHours > 8 {
            suggestions.append("You had \(Int(footprintData.screenTimeHours)) hours of screen time! Try replacing 1-2 hours with outdoor activities")
        } else if footprintData.screenTimeHours > 5 {
            suggestions.append("Reduce screen brightness and close unused apps to save battery and reduce charging")
        }
        
        // Diet tips based on meat percentage
        let meatPercentage = footprintData.totalFoodKg > 0 ? (footprintData.meatKg / footprintData.totalFoodKg) * 100 : 0
        if meatPercentage > 70 {
            suggestions.append("You ate \(Int(meatPercentage))% meat today! Try replacing one meat meal with plant-based options")
        } else if meatPercentage > 40 {
            suggestions.append("Consider trying 'Meatless Mondays' - going vegetarian one day per week saves 100kg CO₂ yearly!")
        } else if meatPercentage > 0 {
            suggestions.append("Good balance of meat and plants! Try oat or almond milk to reduce dairy emissions too")
        }
        
        // Plastic usage tips based on actual numbers
        if footprintData.plasticBottlesBagsCups > 10 {
            suggestions.append("You used \(footprintData.plasticBottlesBagsCups) plastic items today! A reusable water bottle could replace many of these")
        } else if footprintData.plasticBottlesBagsCups > 5 {
            suggestions.append("Try bringing reusable bags and bottles to cut down on single-use plastics")
        }
        
        if footprintData.plasticUtensils > 15 {
            suggestions.append("You used \(footprintData.plasticUtensils) plastic utensils! Consider bringing your own reusable utensils")
        }
        
        // Water usage tips based on shower time
        if footprintData.showerMinutes > 15 {
            suggestions.append("Your \(Int(footprintData.showerMinutes))-minute shower used lots of hot water! Try setting a 10-minute timer")
        } else if footprintData.showerMinutes > 10 {
            suggestions.append("Cutting 2 minutes off your shower time saves water and energy for heating")
        }
        
        // Positive reinforcement for low usage
        if dailyEmissions < 5 {
            suggestions.append("Excellent! Your daily footprint is very low - you're making a real difference! 🌱")
        } else if suggestions.isEmpty {
            suggestions.append("Good work! Small daily changes add up to big environmental impact over time")
        }
        
        // Return maximum 3 most relevant tips
        return Array(suggestions.prefix(3))
    }
}
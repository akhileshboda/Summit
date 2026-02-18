//
//  AcademicTrendViewController.swift
//  Summit
//
//  Created by Akhil Boda on 9/11/2025.
//

import UIKit
import SwiftUI
import Charts

struct UnitGradesChart: View {
    // The view now accepts the data array externally
    let units: [AcademicUnit]

    var body: some View {
        VStack {
            Text("Academic Performance Trend") // Updated title for trend line
                .font(.title2)
                .padding(.top)

            Chart {
                // IMPORTANT: Iterating directly over 'units' preserves the array order.
                ForEach(units) { unit in
                    
                    // LineMark: Connects data points in the order they appear in the array
                    LineMark(
                        x: .value("Unit", unit.unitCode),
                        y: .value("Score", unit.mark)
                    )
                    .foregroundStyle(.blue)
                    .interpolationMethod(.catmullRom) // Smooth line segments
                    
                    // PointMark: Adds a visible dot at each data point
                    PointMark(
                        x: .value("Unit", unit.unitCode),
                        y: .value("Score", unit.mark)
                    )
                    .foregroundStyle(.blue)
                    .annotation(position: .top) { // Annotation for the exact score
                        Text("\(unit.mark, specifier: "%.1f")")
                            .font(.caption2)
                            .foregroundColor(.gray)
                    }
                }
                
                // Add a visual 70% target line for reference
                RuleMark(y: .value("Target", 70.0))
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [5]))
                    .foregroundStyle(.red)
                    .annotation(position: .overlay, alignment: .leading) {
                        Text("Target: 70%")
                            .font(.caption2)
                            .foregroundColor(.red)
                    }
            }
            .chartYScale(domain: 0...100) // Ensure Y-axis is 0-100%
            .frame(height: 300) // Give the chart a specific height
            
            Spacer()
        }
        .padding()
    }
}

// prepare all units to display in Swift Chart
struct AcademicUnit: Identifiable {
    // 1. Must have an 'id' property for Identifiable conformance
    let id = UUID()
    
    // 2. The category or label for the chart (X-axis)
    let unitCode: String
    
    // 3. The quantifiable metric (Y-axis)
    let mark: Double
}

class AcademicTrendViewController: UIViewController {
    
    // MARK: - Local variables
    var allUnits: [Unit] = []
    var UnitData: [AcademicUnit] = []
    
    // MARK: - Outlets
    @IBOutlet weak var chartContainerView: UIView!
    @IBOutlet weak var emptyUnitsLabel: UILabel!
    

    override func viewDidLoad() {
        super.viewDidLoad()
        
        chartContainerView.backgroundColor = .systemGray6
        
        // get all units from firestore
        getAllUnits()

        // Do any additional setup after loading the view.
    }
    

    // MARK: - Helpers
    
    func getAllUnits() {
        Task {
            do {
                allUnits = try await FirebaseController.shared.getAllUnits()
                print ("All units: \(allUnits)")
                await MainActor.run {
                    buildChart()
                }
            } catch {
                print("Error getting all units: \(error)")
            }
        }
    }
    
    func buildChart() {
        guard !self.allUnits.isEmpty else {
            emptyUnitsLabel.isHidden = false
            chartContainerView.isHidden = true
            return
        }
        
        
        // 1. Transform the raw 'Unit' data into the 'AcademicUnit' data required by the chart
        let chartData: [AcademicUnit] = allUnits.map { unit in
            AcademicUnit(unitCode: unit.unitCode, mark: Double(unit.mark ?? "0") ?? 0.0)
        }
        
        // If there's no data, skip embedding the chart
        guard !chartData.isEmpty else {
            print("No academic unit data to display.")
            return
        }
        
        // 2. Instantiate the SwiftUI Chart View with the prepared data
        let chartView = UnitGradesChart(units: chartData)
        
        // 3. Create the UIHostingController
        let hostingController = UIHostingController(rootView: chartView)
        
        // 4. Set up the child-parent relationship
        addChild(hostingController)
        
        // 5. Add the view and set its frame
        hostingController.view.frame = chartContainerView.bounds
        chartContainerView.addSubview(hostingController.view)
        
        // 6. Finalize the child-parent relationship
        hostingController.didMove(toParent: self)
        
        // 7. Add Auto Layout constraints to ensure the hosted view resizes correctly
        hostingController.view.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            hostingController.view.topAnchor.constraint(equalTo: chartContainerView.topAnchor),
            hostingController.view.bottomAnchor.constraint(equalTo: chartContainerView.bottomAnchor),
            hostingController.view.leadingAnchor.constraint(equalTo: chartContainerView.leadingAnchor),
            hostingController.view.trailingAnchor.constraint(equalTo: chartContainerView.trailingAnchor)
        ])
        
        // Clear the background now that the chart is loaded
        chartContainerView.backgroundColor = .clear
    }
    
    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */

}

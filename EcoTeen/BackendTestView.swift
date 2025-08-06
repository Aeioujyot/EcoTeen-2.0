//
//  BackendTestView.swift
//  EcoTeen
//
//  Test view to verify backend connectivity
//

import SwiftUI

struct BackendTestView: View {
    @StateObject private var viewModel = CarbonFootprintViewModel()
    @State private var testStatus = "Ready to test"
    @State private var isLoading = false
    @State private var testResult: String = ""
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text("Backend Connection Test")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .padding(.top)
                
                Text("This will submit test data to the Django backend")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                
                VStack(alignment: .leading, spacing: 10) {
                    Text("Backend URL:")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("http://127.0.0.1:8000/api/submit/")
                        .font(.system(.body, design: .monospaced))
                        .padding(8)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(8)
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                
                VStack(alignment: .leading, spacing: 10) {
                    Text("Status:")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(testStatus)
                        .font(.body)
                        .foregroundColor(statusColor)
                        .padding(8)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(statusColor.opacity(0.1))
                        .cornerRadius(8)
                }
                .padding(.horizontal)
                
                if !testResult.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Response:")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        ScrollView {
                            Text(testResult)
                                .font(.system(.caption, design: .monospaced))
                                .padding(8)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .frame(maxHeight: 200)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(8)
                    }
                    .padding(.horizontal)
                }
                
                Spacer()
                
                Button(action: performBackendTest) {
                    HStack {
                        if isLoading {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                .scaleEffect(0.8)
                        } else {
                            Image(systemName: "network")
                            Text("Test Backend Connection")
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(
                        LinearGradient(
                            gradient: Gradient(colors: [Color.green, Color.teal]),
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .foregroundColor(.white)
                    .cornerRadius(15)
                    .disabled(isLoading)
                }
                .padding()
            }
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    private var statusColor: Color {
        if testStatus.contains("Success") {
            return .green
        } else if testStatus.contains("Failed") || testStatus.contains("Error") {
            return .red
        } else if testStatus.contains("Testing") {
            return .orange
        } else {
            return .primary
        }
    }
    
    private func performBackendTest() {
        isLoading = true
        testStatus = "Testing connection..."
        testResult = ""
        
        // Create test data
        viewModel.footprintData = CarbonFootprintData(
            carMiles: 15.0,
            busMiles: 5.0,
            screenTimeHours: 4.0,
            totalFoodKg: 1.2,
            meatKg: 0.36,
            plasticBottlesBagsCups: 3,
            plasticUtensils: 2,
            showerMinutes: 8.0
        )
        
        // Calculate footprint
        viewModel.calculateFootprint()
        
        // Try to sync to backend
        viewModel.syncToBackend()
        
        // Monitor sync status
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            checkSyncStatus()
        }
    }
    
    private func checkSyncStatus() {
        switch viewModel.backendSyncStatus {
        case .idle:
            // Still waiting, check again
            if isLoading {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    checkSyncStatus()
                }
            }
        case .syncing:
            testStatus = "Syncing to backend..."
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                checkSyncStatus()
            }
        case .success:
            testStatus = "✅ Success! Data submitted to backend"
            testResult = """
            Successfully submitted carbon footprint data to backend.
            
            Check Django logs for submission details.
            Total emissions calculated: \(String(format: "%.2f", viewModel.currentResult?.dailyEmissions ?? 0)) kg CO₂
            
            You can verify the submission at:
            http://127.0.0.1:8000/api/analytics/
            """
            isLoading = false
        case .failure(let error):
            testStatus = "❌ Failed: \(error)"
            testResult = """
            Backend submission failed.
            
            Error: \(error)
            
            Make sure:
            1. Django server is running on localhost:8000
            2. The API endpoint is accessible
            3. Check Django logs for any errors
            """
            isLoading = false
        }
    }
}

// Preview
struct BackendTestView_Previews: PreviewProvider {
    static var previews: some View {
        BackendTestView()
    }
}
//
//  ProfileView.swift
//  EcoTeen
//
//  Created by Abhijyot Chadha on 8/1/25.
//

import SwiftUI

struct ProfileView: View {
    @StateObject private var profileViewModel = ProfileViewModel()
    @StateObject private var networkManager = NetworkManager.shared
    @State private var showingSaveAlert = false
    @State private var isSyncingToBackend = false
    @State private var showingLogoutAlert = false
    @Environment(\.horizontalSizeClass) var horizontalSizeClass
    @Environment(\.colorScheme) var colorScheme
    @AppStorage("preferredColorScheme") private var preferredColorScheme = 0
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 25) {
                    // Header Section
                    VStack(spacing: 15) {
                        ZStack {
                            Circle()
                                .foregroundColor(Color.green.opacity(0.2))
                                .frame(width: 120, height: 120)
                            
                            Image(systemName: "person.circle.fill")
                                .font(.system(size: 80))
                                .foregroundColor(.green)
                        }
                        
                        Text("My Profile")
                            .font(.largeTitle)
                            .bold()
                            .foregroundColor(Color("PrimaryText"))
                        
                        Text("Keep your info updated for a personalized experience")
                            .font(.subheadline)
                            .foregroundColor(Color("SecondaryText"))
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 20)
                    
                    // Appearance Settings Section
                    VStack(alignment: .leading, spacing: 20) {
                        HStack {
                            Image(systemName: "moon.circle.fill")
                                .foregroundColor(.indigo)
                                .font(.title3)
                            Text("Appearance")
                                .font(.headline)
                                .bold()
                                .foregroundColor(Color("PrimaryText"))
                        }
                        
                        VStack(spacing: 15) {
                            HStack {
                                Text("Theme")
                                    .font(.subheadline)
                                    .foregroundColor(Color("PrimaryText"))
                                Spacer()
                                Picker("", selection: $preferredColorScheme) {
                                    Label("System", systemImage: "iphone")
                                        .tag(0)
                                    Label("Light", systemImage: "sun.max.fill")
                                        .tag(1)
                                    Label("Dark", systemImage: "moon.fill")
                                        .tag(2)
                                }
                                .pickerStyle(.menu)
                                .tint(.green)
                            }
                        }
                    }
                    .padding()
                    .background(Color("CardBackground"))
                    .cornerRadius(16)
                    
                    // Personal Information Section
                    VStack(alignment: .leading, spacing: 20) {
                        HStack {
                            Image(systemName: "person.fill")
                                .foregroundColor(.green)
                                .font(.title3)
                            Text("Personal Info")
                                .font(.headline)
                                .bold()
                        }
                        
                        VStack(spacing: 15) {
                            ProfileInputField(
                                icon: "person.fill",
                                iconColor: .green,
                                placeholder: "Your Name",
                                text: $profileViewModel.profile.name
                            )
                            
                            ProfileInputField(
                                icon: "birthday.cake",
                                iconColor: .teal,
                                placeholder: "Age",
                                text: $profileViewModel.profile.age,
                                keyboardType: .numberPad
                            )
                            
                            ProfileInputField(
                                icon: "graduationcap.fill",
                                iconColor: .green,
                                placeholder: "Grade (e.g., 10th Grade)",
                                text: $profileViewModel.profile.grade
                            )
                        }
                    }
                    .padding()
                    .background(Color("CardBackground"))
                    .cornerRadius(16)
                    
                    // School Information Section
                    VStack(alignment: .leading, spacing: 20) {
                        HStack {
                            Image(systemName: "building.2.fill")
                                .foregroundColor(.teal)
                                .font(.title3)
                            Text("School Info")
                                .font(.headline)
                                .bold()
                        }
                        
                        ProfileInputField(
                            icon: "building.2.fill",
                            iconColor: .teal,
                            placeholder: "School Name",
                            text: $profileViewModel.profile.school
                        )
                    }
                    .padding()
                    .background(Color("CardBackground"))
                    .cornerRadius(16)
                    
                    // Contact Information Section
                    VStack(alignment: .leading, spacing: 20) {
                        HStack {
                            Image(systemName: "envelope.fill")
                                .foregroundColor(.green)
                                .font(.title3)
                            Text("Contact Info")
                                .font(.headline)
                                .bold()
                        }
                        
                        ProfileInputField(
                            icon: "envelope.fill",
                            iconColor: .green,
                            placeholder: "Email Address",
                            text: $profileViewModel.profile.email,
                            keyboardType: .emailAddress,
                            autocapitalization: .never
                        )
                    }
                    .padding()
                    .background(Color("CardBackground"))
                    .cornerRadius(16)
                    
                    // Account Section (if authenticated)
                    if networkManager.isAuthenticated {
                        VStack(alignment: .leading, spacing: 20) {
                            HStack {
                                Image(systemName: "icloud.fill")
                                    .foregroundColor(.blue)
                                    .font(.title3)
                                Text("Account")
                                    .font(.headline)
                                    .bold()
                            }
                            
                            VStack(spacing: 15) {
                                HStack {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.green)
                                    Text("Data syncing to cloud")
                                        .font(.subheadline)
                                    Spacer()
                                }
                                
                                Button("Sign Out") {
                                    showingLogoutAlert = true
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.red.opacity(0.1))
                                .foregroundColor(.red)
                                .cornerRadius(12)
                            }
                        }
                        .padding()
                        .background(Color("CardBackground"))
                        .cornerRadius(16)
                    }
                    
                    // Save Button
                    Button(action: saveProfile) {
                        HStack {
                            if isSyncingToBackend {
                                ProgressView()
                                    .scaleEffect(0.8)
                                    .foregroundColor(.white)
                            } else {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.title3)
                            }
                            Text(networkManager.isAuthenticated ? "Save & Sync Profile" : "Save Profile")
                                .font(.headline)
                                .bold()
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            LinearGradient(
                                colors: [Color.green, Color.teal],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .foregroundColor(.white)
                        .cornerRadius(16)
                    }
                    .disabled(isSyncingToBackend)
                    .padding(.top, 10)
                    
                    Spacer(minLength: 30)
                }
                .padding(.horizontal, 20)
            }
            .navigationBarHidden(true)
            .background(Color("BackgroundColor").ignoresSafeArea())
            .alert("Profile Saved! 🎉", isPresented: $showingSaveAlert) {
                Button("Awesome!", role: .cancel) { }
            } message: {
                Text("Your profile has been updated successfully!")
            }
            .alert("Sign Out", isPresented: $showingLogoutAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Sign Out", role: .destructive) {
                    networkManager.logout()
                }
            } message: {
                Text("Are you sure you want to sign out? Your local data will remain on this device.")
            }
        }
    }
    
    private func saveProfile() {
        profileViewModel.saveProfile()
        
        // Sync to backend if authenticated
        if networkManager.isAuthenticated {
            isSyncingToBackend = true
            
            Task {
                do {
                    try await networkManager.updateProfile(profileViewModel.profile)
                    
                    await MainActor.run {
                        isSyncingToBackend = false
                        showingSaveAlert = true
                    }
                } catch {
                    await MainActor.run {
                        isSyncingToBackend = false
                        showingSaveAlert = true // Still show success for local save
                    }
                }
            }
        } else {
            showingSaveAlert = true
        }
        
        hideKeyboard()
    }
    
    private func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

struct ProfileInputField: View {
    let icon: String
    let iconColor: Color
    let placeholder: String
    @Binding var text: String
    var keyboardType: UIKeyboardType = .default
    var autocapitalization: TextInputAutocapitalization = .words
    
    var body: some View {
        HStack(spacing: 15) {
            ZStack {
                Circle()
                    .foregroundColor(iconColor.opacity(0.1))
                    .frame(width: 40, height: 40)
                
                Image(systemName: icon)
                    .foregroundColor(iconColor)
                    .font(.system(size: 18))
            }
            
            TextField(placeholder, text: $text)
                .font(.body)
                .textInputAutocapitalization(autocapitalization)
                .keyboardType(keyboardType)
        }
        .padding()
        .background(Color("CardBackground"))
        .cornerRadius(12)
    }
}
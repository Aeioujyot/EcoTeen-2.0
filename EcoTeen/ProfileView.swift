//
//  ProfileView.swift
//  EcoTeen
//
//  Created by Abhijyot Chadha on 8/1/25.
//

import SwiftUI

struct ProfileView: View {
    @StateObject private var profileViewModel = ProfileViewModel()
    @State private var showingSaveAlert = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 25) {
                    // Header Section
                    VStack(spacing: 15) {
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [Color.green.opacity(0.3), Color.teal.opacity(0.2)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 120, height: 120)
                            
                            Image(systemName: "person.circle.fill")
                                .font(.system(size: 80))
                                .foregroundColor(.green)
                        }
                        
                        Text("My Profile")
                            .font(.largeTitle)
                            .bold()
                        
                        Text("Keep your info updated for a personalized experience")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 20)
                    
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
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color.gray.opacity(0.05))
                            .stroke(Color.green.opacity(0.2), lineWidth: 1)
                    )
                    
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
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color.gray.opacity(0.05))
                            .stroke(Color.teal.opacity(0.2), lineWidth: 1)
                    )
                    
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
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color.gray.opacity(0.05))
                            .stroke(Color.green.opacity(0.2), lineWidth: 1)
                    )
                    
                    // Save Button
                    Button(action: saveProfile) {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.title3)
                            Text("Save Profile")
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
                    .padding(.top, 10)
                    
                    Spacer(minLength: 30)
                }
                .padding(.horizontal, 20)
            }
            .navigationBarHidden(true)
            .alert("Profile Saved! 🎉", isPresented: $showingSaveAlert) {
                Button("Awesome!", role: .cancel) { }
            } message: {
                Text("Your profile has been updated successfully!")
            }
        }
    }
    
    private func saveProfile() {
        profileViewModel.saveProfile()
        showingSaveAlert = true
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
                    .fill(iconColor.opacity(0.1))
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
        .background(Color.white.opacity(0.8))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
        )
    }
}
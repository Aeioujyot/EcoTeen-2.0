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
                                .frame(width: DeviceScale.isPad ? 180 : 120, height: DeviceScale.isPad ? 180 : 120)
                            
                            Image(systemName: "person.circle.fill")
                                .font(.system(size: DeviceScale.isPad ? 120 : 80))
                                .foregroundColor(.green)
                        }
                        
                        Text("My Profile")
                            .font(.system(size: DeviceScale.largeTitleSize, weight: .bold))
                            .foregroundColor(Color("PrimaryText"))
                        
                        Text("Keep your info updated for a personalized experience")
                            .font(.system(size: DeviceScale.bodySize))
                            .foregroundColor(Color("SecondaryText"))
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 20)
                    
                    // Appearance Settings Section
                    VStack(alignment: .leading, spacing: 20) {
                        HStack {
                            Image(systemName: "moon.circle.fill")
                                .foregroundColor(.indigo)
                                .font(.system(size: DeviceScale.isPad ? 26 : 20))
                            Text("Appearance")
                                .font(.system(size: DeviceScale.headlineSize, weight: .bold))
                                .foregroundColor(Color("PrimaryText"))
                        }
                        
                        VStack(spacing: 15) {
                            HStack {
                                Text("Theme")
                                    .font(.system(size: DeviceScale.bodySize))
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
                    .padding(DeviceScale.mediumPadding)
                    .background(Color("CardBackground"))
                    .cornerRadius(DeviceScale.isPad ? 20 : 16)
                    
                    // Personal Information Section
                    VStack(alignment: .leading, spacing: 20) {
                        HStack {
                            Image(systemName: "person.fill")
                                .foregroundColor(.green)
                                .font(.system(size: DeviceScale.isPad ? 26 : 20))
                            Text("Personal Info")
                                .font(.system(size: DeviceScale.headlineSize, weight: .bold))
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
                    .padding(DeviceScale.mediumPadding)
                    .background(Color("CardBackground"))
                    .cornerRadius(DeviceScale.isPad ? 20 : 16)
                    
                    // School Information Section
                    VStack(alignment: .leading, spacing: 20) {
                        HStack {
                            Image(systemName: "building.2.fill")
                                .foregroundColor(.teal)
                                .font(.system(size: DeviceScale.isPad ? 26 : 20))
                            Text("School Info")
                                .font(.system(size: DeviceScale.headlineSize, weight: .bold))
                        }
                        
                        ProfileInputField(
                            icon: "building.2.fill",
                            iconColor: .teal,
                            placeholder: "School Name",
                            text: $profileViewModel.profile.school
                        )
                    }
                    .padding(DeviceScale.mediumPadding)
                    .background(Color("CardBackground"))
                    .cornerRadius(DeviceScale.isPad ? 20 : 16)
                    
                    // Contact Information Section
                    VStack(alignment: .leading, spacing: 20) {
                        HStack {
                            Image(systemName: "envelope.fill")
                                .foregroundColor(.green)
                                .font(.system(size: DeviceScale.isPad ? 26 : 20))
                            Text("Contact Info")
                                .font(.system(size: DeviceScale.headlineSize, weight: .bold))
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
                    .padding(DeviceScale.mediumPadding)
                    .background(Color("CardBackground"))
                    .cornerRadius(DeviceScale.isPad ? 20 : 16)
                    
                    
                    // Save Button
                    Button(action: saveProfile) {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: DeviceScale.isPad ? 26 : 20))
                            Text("Save Profile")
                                .font(.system(size: DeviceScale.headlineSize, weight: .bold))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(DeviceScale.mediumPadding)
                        .background(
                            LinearGradient(
                                colors: [Color.green, Color.teal],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .foregroundColor(.white)
                        .cornerRadius(DeviceScale.isPad ? 20 : 16)
                    }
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
        }
        .navigationViewStyle(StackNavigationViewStyle())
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
                    .foregroundColor(iconColor.opacity(0.1))
                    .frame(width: DeviceScale.isPad ? 60 : 40, height: DeviceScale.isPad ? 60 : 40)
                
                Image(systemName: icon)
                    .foregroundColor(iconColor)
                    .font(.system(size: DeviceScale.isPad ? 26 : 18))
            }
            
            TextField(placeholder, text: $text)
                .font(.system(size: DeviceScale.bodySize))
                .textInputAutocapitalization(autocapitalization)
                .keyboardType(keyboardType)
        }
        .padding(DeviceScale.mediumPadding)
        .background(Color("CardBackground"))
        .cornerRadius(DeviceScale.isPad ? 16 : 12)
    }
}
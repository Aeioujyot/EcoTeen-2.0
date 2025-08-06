//
//  AuthenticationView.swift
//  EcoTeen
//
//  Created by Abhijyot Chadha on 8/1/25.
//

import SwiftUI

struct AuthenticationView: View {
    @StateObject private var networkManager = NetworkManager.shared
    @State private var showingRegistration = false
    @Binding var selectedTab: Int
    
    var body: some View {
        if networkManager.isAuthenticated {
            ContentView(initialSelectedTab: selectedTab)
        } else {
            if showingRegistration {
                RegistrationView(showingRegistration: $showingRegistration)
            } else {
                LoginView(showingRegistration: $showingRegistration)
            }
        }
    }
}

struct LoginView: View {
    @StateObject private var networkManager = NetworkManager.shared
    @Binding var showingRegistration: Bool
    
    @State private var username = ""
    @State private var password = ""
    @State private var showingAlert = false
    @State private var alertMessage = ""
    @State private var isLoading = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 30) {
                    // Header
                    VStack(spacing: 15) {
                        Image(systemName: "leaf.circle.fill")
                            .font(.system(size: 80))
                            .foregroundColor(.green)
                        
                        Text("Welcome Back!")
                            .font(.largeTitle)
                            .bold()
                        
                        Text("Continue your eco-friendly journey")
                            .font(.headline)
                            .foregroundColor(Color("SecondaryText"))
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 40)
                    
                    // Login Form
                    VStack(spacing: 20) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Username")
                                .font(.headline)
                                .foregroundColor(.green)
                            
                            TextField("Enter your username", text: $username)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                        }
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Password")
                                .font(.headline)
                                .foregroundColor(.green)
                            
                            SecureField("Enter your password", text: $password)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                        }
                        
                        Button(action: login) {
                            HStack {
                                if isLoading {
                                    ProgressView()
                                        .scaleEffect(0.8)
                                        .foregroundColor(.white)
                                } else {
                                    Image(systemName: "arrow.right.circle.fill")
                                        .font(.title3)
                                    Text("Sign In")
                                        .font(.headline)
                                        .bold()
                                }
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
                            .cornerRadius(15)
                        }
                        .disabled(isLoading || username.isEmpty || password.isEmpty)
                    }
                    .padding(.horizontal, 30)
                    
                    // Registration Link
                    VStack(spacing: 15) {
                        Text("Don't have an account?")
                            .foregroundColor(Color("SecondaryText"))
                        
                        Button(action: {
                            showingRegistration = true
                        }) {
                            Text("Create Account")
                                .font(.headline)
                                .foregroundColor(.green)
                                .padding(.horizontal, 30)
                                .padding(.vertical, 10)
                                .border(Color.green, width: 2)
                        }
                    }
                    
                    Spacer()
                }
            }
            .navigationBarHidden(true)
        }
        .alert("Login Error", isPresented: $showingAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(alertMessage)
        }
    }
    
    private func login() {
        isLoading = true
        
        Task {
            do {
                let _ = try await networkManager.login(username: username, password: password)
                // Success - NetworkManager will handle UI updates
            } catch {
                await MainActor.run {
                    alertMessage = error.localizedDescription
                    showingAlert = true
                    isLoading = false
                }
            }
        }
    }
}

struct RegistrationView: View {
    @StateObject private var networkManager = NetworkManager.shared
    @Binding var showingRegistration: Bool
    
    @State private var username = ""
    @State private var email = ""
    @State private var firstName = ""
    @State private var lastName = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var showingAlert = false
    @State private var alertMessage = ""
    @State private var isLoading = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 25) {
                    // Header
                    VStack(spacing: 15) {
                        Image(systemName: "person.crop.circle.badge.plus")
                            .font(.system(size: 60))
                            .foregroundColor(.teal)
                        
                        Text("Join EcoTeen!")
                            .font(.largeTitle)
                            .bold()
                        
                        Text("Start tracking your carbon footprint today")
                            .font(.subheadline)
                            .foregroundColor(Color("SecondaryText"))
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 20)
                    
                    // Registration Form
                    VStack(spacing: 15) {
                        Group {
                            AuthTextField(title: "Username", text: $username, placeholder: "Choose a username")
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                            
                            AuthTextField(title: "Email", text: $email, placeholder: "your.email@example.com")
                                .keyboardType(.emailAddress)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                            
                            AuthTextField(title: "First Name", text: $firstName, placeholder: "Your first name")
                            
                            AuthTextField(title: "Last Name", text: $lastName, placeholder: "Your last name")
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Password")
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.teal)
                                
                                SecureField("Create a secure password", text: $password)
                                    .textFieldStyle(RoundedBorderTextFieldStyle())
                            }
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Confirm Password")
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.teal)
                                
                                SecureField("Confirm your password", text: $confirmPassword)
                                    .textFieldStyle(RoundedBorderTextFieldStyle())
                                    .border(passwordsMatch ? Color.clear : Color.red.opacity(0.5), width: 1)
                            }
                        }
                        
                        if !passwordsMatch && !confirmPassword.isEmpty {
                            Text("Passwords don't match")
                                .font(.caption)
                                .foregroundColor(.red)
                        }
                        
                        Button(action: register) {
                            HStack {
                                if isLoading {
                                    ProgressView()
                                        .scaleEffect(0.8)
                                        .foregroundColor(.white)
                                } else {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.title3)
                                    Text("Create Account")
                                        .font(.headline)
                                        .bold()
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                LinearGradient(
                                    colors: [Color.teal, Color.green],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .foregroundColor(.white)
                            .cornerRadius(15)
                        }
                        .disabled(!isFormValid || isLoading)
                        .padding(.top, 10)
                    }
                    .padding(.horizontal, 30)
                    
                    // Back to Login
                    Button(action: {
                        showingRegistration = false
                    }) {
                        HStack {
                            Image(systemName: "arrow.left")
                            Text("Back to Login")
                        }
                        .foregroundColor(.teal)
                    }
                    
                    Spacer(minLength: 20)
                }
            }
            .navigationBarHidden(true)
        }
        .alert("Registration Error", isPresented: $showingAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(alertMessage)
        }
    }
    
    private var passwordsMatch: Bool {
        password == confirmPassword
    }
    
    private var isFormValid: Bool {
        !username.isEmpty && !email.isEmpty && !firstName.isEmpty && 
        !lastName.isEmpty && !password.isEmpty && passwordsMatch && password.count >= 8
    }
    
    private func register() {
        isLoading = true
        
        Task {
            do {
                let _ = try await networkManager.register(
                    username: username,
                    email: email,
                    firstName: firstName,
                    lastName: lastName,
                    password: password
                )
                // Success - NetworkManager will handle UI updates
            } catch {
                await MainActor.run {
                    alertMessage = error.localizedDescription
                    showingAlert = true
                    isLoading = false
                }
            }
        }
    }
}

struct AuthTextField: View {
    let title: String
    @Binding var text: String
    let placeholder: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(.teal)
            
            TextField(placeholder, text: $text)
                .textFieldStyle(RoundedBorderTextFieldStyle())
        }
    }
}

#Preview {
    AuthenticationView(selectedTab: .constant(0))
}
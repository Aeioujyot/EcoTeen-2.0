# EcoTeen iOS - Backend Integration Guide

## ✅ What's Been Integrated

The iOS app now fully integrates with the Django backend to sync user data to the cloud.

### 🔐 **Authentication System**
- **Login/Registration Views**: Users can create accounts or sign in
- **Token-based Authentication**: Secure API communication
- **Auto-login**: Remembers authenticated users
- **Logout Functionality**: Sign out from profile page

### 📊 **Data Synchronization** 
- **Carbon Footprint Sync**: Calculations automatically sync to backend
- **Profile Sync**: User profile data syncs to cloud
- **Offline Support**: App works offline, syncs when connection available
- **Real-time Status**: Shows sync status (syncing, success, failed)

### 🎛️ **Backend Features for You**
- **Django Admin**: View all user data at `http://localhost:8000/admin/`
- **User Analytics**: See average emissions, trends, engagement
- **Data Export**: All user data accessible via admin interface

## 🚀 **How to Test the Integration**

### 1. Start the Django Backend
```bash
cd /Users/abhijyot/projects/ecoteen_portal/ecoteen_backend
source ../.venv/bin/activate
python manage.py runserver
```

### 2. Run the iOS App
- Open the Xcode project
- Build and run on simulator or device
- **First Launch**: You'll see the authentication screen

### 3. Test User Flow
1. **Register New User**: 
   - Tap "Create Account"
   - Fill in details (username, email, name, password)
   - Tap "Create Account"

2. **Use the App**:
   - Fill out your profile (name, age, grade, school)
   - Calculate your carbon footprint
   - Watch for "Synced to cloud successfully" messages

3. **Check Backend Data**:
   - Go to `http://localhost:8000/admin/`
   - Login: `admin` / `admin123`
   - View "Carbon footprint datas" to see user submissions
   - View "User profiles" to see user information

## 🔧 **Key Integration Components**

### **NetworkManager.swift**
- Handles all API communication
- Token-based authentication
- Error handling and offline support

### **AuthenticationView.swift** 
- Login and registration screens
- Form validation and user feedback
- Automatic transition to main app

### **Updated ViewModels**
- **CarbonFootprintViewModel**: Auto-syncs calculations to backend
- **ProfileView**: Syncs profile data to cloud
- Real-time sync status indicators

## 🎯 **User Experience**

### **For Users:**
- **Seamless**: App works exactly the same, just with cloud backup
- **Visual Feedback**: See when data syncs successfully
- **Offline First**: All features work offline
- **Account Benefits**: Data persists across devices (future feature)

### **For You (Admin):**
- **Real-time Data**: See user submissions immediately
- **Analytics**: Average emissions, user trends, engagement metrics
- **User Management**: View profiles, carbon footprint history
- **Data Export**: Export user data for analysis

## 📱 **What Users See**

### **First Time Users:**
1. Welcome screen with login/register options
2. Quick registration (username, email, password)
3. Profile setup (name, grade, school)
4. Normal app usage with cloud sync

### **Returning Users:**
1. Automatic login (remembers authentication)
2. All data synced between local and cloud
3. Profile shows "Data syncing to cloud" status
4. Carbon footprint calculations show sync status

### **Offline Users:**
1. App works completely offline
2. Data saves locally
3. Auto-syncs when connection returns
4. Clear status messages about sync state

## 🔍 **Backend Analytics You Can View**

### **In Django Admin:**
- **User Profiles**: Names, ages, schools, grades
- **Carbon Footprints**: Daily calculations with color-coded emissions
- **User Statistics**: Averages, trends, best/worst days
- **Engagement**: Registration dates, calculation frequency

### **Analytics Available:**
- Average daily emissions across all users
- Most common impact levels (Excellent, Good, etc.)
- User engagement trends
- School-based analytics (if users enter school names)
- Age group analysis

## 🛠️ **Configuration Notes**

### **Network Configuration:**
- Backend URL: `http://localhost:8000/api/`
- Authentication: Token-based
- CORS: Enabled for iOS app communication

### **Data Security:**
- All API calls use HTTPS in production
- User passwords are hashed
- Token-based authentication
- User data isolation (users only see their own data)

## ✨ **Next Steps**

The integration is complete and ready for testing! Users can now:
1. ✅ Register and login
2. ✅ Sync carbon footprint calculations to cloud  
3. ✅ Sync profile data to backend
4. ✅ Use app offline with automatic sync when online
5. ✅ View sync status in real-time

You can monitor all user activity through the Django admin interface and analyze carbon footprint trends across your user base.
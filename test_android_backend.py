#!/usr/bin/env python3
"""
Test script to help debug Android backend connectivity
"""
import json
import requests
import time

def test_android_backend_connectivity():
    print("Testing Android Backend Connectivity")
    print("=" * 50)
    
    # Test data matching Android request format
    test_data = {
        "car_miles": 10.0,
        "bus_miles": 5.0,
        "screen_time_hours": 3.0,
        "total_food_kg": 1.2,
        "meat_kg": 0.36,
        "plastic_bottles_bags_cups": 2,
        "plastic_utensils": 1,
        "shower_minutes": 8.0,
        "age_group": "16-18",
        "device_id": "android_test_123"
    }
    
    # Test different URLs that Android might be trying
    test_urls = [
        "http://127.0.0.1:8000/api/submit/",  # iOS URL
        "http://10.0.2.2:8000/api/submit/",   # Android emulator URL (if accessible from host)
        "http://localhost:8000/api/submit/",  # Localhost
    ]
    
    for url in test_urls:
        print(f"\nTesting URL: {url}")
        try:
            response = requests.post(
                url,
                json=test_data,
                headers={"Content-Type": "application/json"},
                timeout=5
            )
            
            print(f"  Status Code: {response.status_code}")
            print(f"  Response: {response.text[:200]}...")
            
            if response.status_code == 201:
                print("  ✅ SUCCESS - Backend is reachable!")
                data = response.json()
                print(f"  Submission ID: {data.get('submission_id')}")
                print(f"  Emissions: {data.get('total_daily_emissions')}")
                break
            else:
                print(f"  ❌ Failed with status {response.status_code}")
                
        except requests.exceptions.ConnectionError:
            print("  ❌ Connection refused - server not reachable")
        except requests.exceptions.Timeout:
            print("  ❌ Timeout - server too slow")
        except Exception as e:
            print(f"  ❌ Error: {e}")
    
    # Check what's in the backend database
    print(f"\n" + "=" * 50)
    print("Checking backend database...")
    
    try:
        # Test the analytics endpoint to see stored data
        analytics_response = requests.get("http://127.0.0.1:8000/api/analytics/", timeout=5)
        if analytics_response.status_code == 200:
            analytics_data = analytics_response.json()
            print(f"Total submissions in backend: {analytics_data.get('total_submissions', 0)}")
        else:
            print(f"Analytics endpoint returned: {analytics_response.status_code}")
    except Exception as e:
        print(f"Could not check analytics: {e}")
    
    print(f"\n" + "=" * 50)
    print("Android Debugging Tips:")
    print("1. Check Android Studio Logcat for 'EcoTeen:' messages")
    print("2. If using physical device, change NetworkConfig.kt to use your computer's IP")
    print("3. If using emulator, 10.0.2.2 should work, 127.0.0.1 won't")
    print("4. Make sure Django server is running: python manage.py runserver")
    print("5. Check that CORS_ALLOW_ALL_ORIGINS = True in Django settings")

if __name__ == "__main__":
    test_android_backend_connectivity()
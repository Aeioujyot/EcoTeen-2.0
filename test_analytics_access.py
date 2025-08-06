#!/usr/bin/env python3
"""
Test script to verify analytics dashboard access restriction
"""
import requests
import sys

def test_analytics_access():
    base_url = "http://127.0.0.1:8000"
    
    print("Testing EcoTeen Analytics Dashboard Access Restriction")
    print("=" * 60)
    
    # Test 1: Root URL should redirect to admin
    try:
        response = requests.get(f"{base_url}/", allow_redirects=False)
        if response.status_code == 302:
            print("✅ Root URL correctly redirects to admin login")
        else:
            print(f"❌ Root URL unexpected status: {response.status_code}")
    except requests.exceptions.ConnectionError:
        print("❌ Server not running. Please start the Django server first.")
        print("   Run: python /Users/abhijyot/projects/ecoteen_portal/ecoteen_backend/manage.py runserver")
        return
    
    # Test 2: Analytics dashboard should require authentication
    try:
        response = requests.get(f"{base_url}/analytics/", allow_redirects=False)
        if response.status_code == 302:
            print("✅ Analytics dashboard correctly redirects to login (protected)")
        elif response.status_code == 403:
            print("✅ Analytics dashboard correctly returns 403 Forbidden (protected)")
        else:
            print(f"❌ Analytics dashboard unexpected status: {response.status_code}")
    except requests.exceptions.RequestException as e:
        print(f"❌ Error testing analytics: {e}")
    
    # Test 3: Data view should require authentication
    try:
        response = requests.get(f"{base_url}/data/", allow_redirects=False)
        if response.status_code == 302:
            print("✅ Data view correctly redirects to login (protected)")
        elif response.status_code == 403:
            print("✅ Data view correctly returns 403 Forbidden (protected)")
        else:
            print(f"❌ Data view unexpected status: {response.status_code}")
    except requests.exceptions.RequestException as e:
        print(f"❌ Error testing data view: {e}")
    
    # Test 4: API endpoints should still be public
    try:
        response = requests.get(f"{base_url}/api/health/")
        if response.status_code == 200:
            print("✅ API health endpoint is still public (as expected)")
        else:
            print(f"❌ API health endpoint unexpected status: {response.status_code}")
    except requests.exceptions.RequestException as e:
        print(f"❌ Error testing API health: {e}")
    
    print("\n" + "=" * 60)
    print("Access restriction test complete!")
    print("\nTo access the analytics dashboard:")
    print("1. Go to http://127.0.0.1:8000/admin/")
    print("2. Login with your superuser credentials")
    print("3. Then visit http://127.0.0.1:8000/analytics/")

if __name__ == "__main__":
    test_analytics_access()
#!/usr/bin/env python3
"""
Script to clear all carbon footprint data from the Django backend
"""
import os
import sys
import django

# Add the Django project path
sys.path.append('/Users/abhijyot/projects/ecoteen_portal/ecoteen_backend')
os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'ecoteen_backend.settings')

# Setup Django
django.setup()

from api.models import AnonymousCarbonFootprint, DailyAnalytics, WeeklyAnalytics

def clear_all_data():
    """Clear all carbon footprint and analytics data from the backend"""
    
    print("Clearing all backend data...")
    
    # Delete all anonymous carbon footprint submissions
    footprint_count = AnonymousCarbonFootprint.objects.count()
    AnonymousCarbonFootprint.objects.all().delete()
    print(f"✅ Deleted {footprint_count} carbon footprint submissions")
    
    # Delete all daily analytics
    daily_count = DailyAnalytics.objects.count()
    DailyAnalytics.objects.all().delete()
    print(f"✅ Deleted {daily_count} daily analytics records")
    
    # Delete all weekly analytics
    weekly_count = WeeklyAnalytics.objects.count()
    WeeklyAnalytics.objects.all().delete()
    print(f"✅ Deleted {weekly_count} weekly analytics records")
    
    print("\n✅ All backend data has been cleared successfully!")
    
    # Verify the data is cleared
    print("\nVerifying data is cleared:")
    print(f"  Carbon footprints remaining: {AnonymousCarbonFootprint.objects.count()}")
    print(f"  Daily analytics remaining: {DailyAnalytics.objects.count()}")
    print(f"  Weekly analytics remaining: {WeeklyAnalytics.objects.count()}")

if __name__ == "__main__":
    clear_all_data()
from django.contrib import admin
from django.contrib.auth.admin import UserAdmin
from .models import User


@admin.register(User)
class CustomUserAdmin(UserAdmin):
    list_display = ['email', 'username', 'display_name', 'role', 'is_email_verified', 'is_active']
    list_filter = ['role', 'is_email_verified', 'is_active', 'is_staff']
    search_fields = ['email', 'username', 'display_name']
    ordering = ['email']
    fieldsets = UserAdmin.fieldsets + (
        ('VitaLink', {
            'fields': ('phone_number', 'display_name', 'photo_url', 'is_email_verified', 'role', 'last_login_at'),
        }),
    )

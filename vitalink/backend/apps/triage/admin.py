from django.contrib import admin
from .models import TriageResult


@admin.register(TriageResult)
class TriageResultAdmin(admin.ModelAdmin):
    list_display = ['user', 'niveau', 'created_at', 'mode_saisie']
    list_filter = ['niveau', 'mode_saisie']
    search_fields = ['user__email', 'symptomes']

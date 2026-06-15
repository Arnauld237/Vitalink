from django.contrib import admin
from .models import SOSAlert, UserPresence


@admin.register(SOSAlert)
class SOSAlertAdmin(admin.ModelAdmin):
    list_display = ['patient_prenom', 'statut', 'declenche_a', 'pris_en_charge_a', 'geohash']
    list_filter = ['statut']
    search_fields = ['patient_prenom', 'patient__email']
    readonly_fields = ['declenche_a']


@admin.register(UserPresence)
class UserPresenceAdmin(admin.ModelAdmin):
    list_display = ['user', 'role_sante', 'est_disponible', 'derniere_maj']
    list_filter = ['role_sante', 'est_disponible']

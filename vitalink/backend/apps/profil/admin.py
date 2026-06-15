from django.contrib import admin
from .models import Profil


@admin.register(Profil)
class ProfilAdmin(admin.ModelAdmin):
    list_display = ['nom_complet', 'user', 'groupe_sanguin', 'sexe', 'date_naissance']
    list_filter = ['groupe_sanguin', 'sexe', 'has_diabete', 'has_hypertension']
    search_fields = ['prenom', 'nom', 'user__email']

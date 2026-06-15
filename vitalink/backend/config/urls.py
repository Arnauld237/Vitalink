"""
URL configuration for config project.
"""
from django.contrib import admin
from django.urls import path, include
from django.conf import settings
from django.conf.urls.static import static

urlpatterns = [
    path('admin/', admin.site.urls),
    
    # API v1
    path('api/v1/', include('apps.accounts.urls')),
    path('api/v1/', include('apps.profil.urls')),
    path('api/v1/', include('apps.sos.urls')),
    path('api/v1/', include('apps.triage.urls')),
    path('api/v1/', include('apps.suivi.urls')),
    path('api/v1/', include('apps.prevention.urls')),
    path('api/v1/', include('apps.plan_soins.urls')),
    path('api/v1/', include('apps.carte.urls')),
    path('api/v1/', include('apps.teleconsultation.urls')),
    path('api/v1/', include('apps.dashboard.urls')),
]

# Servir les fichiers média en développement
if settings.DEBUG:
    urlpatterns += static(settings.MEDIA_URL, document_root=settings.MEDIA_ROOT)

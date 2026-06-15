from django.urls import path
from . import views

urlpatterns = [
    path('profiles/me/', views.ProfilMeView.as_view(), name='profil-me'),
    path('profiles/create/', views.ProfilCreateView.as_view(), name='profil-create'),
    path('profiles/exists/', views.ProfilExistsView.as_view(), name='profil-exists'),
    path('profiles/<uuid:pk>/', views.ProfilDetailView.as_view(), name='profil-detail'),
    path('profiles/me/delete/', views.ProfilDeleteView.as_view(), name='profil-delete'),
]

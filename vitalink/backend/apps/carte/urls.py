from django.urls import path
from . import views

urlpatterns = [
    path('carte/structures/', views.HealthStructureListView.as_view(), name='structure-list'),
    path('carte/structures/nearby/', views.HealthStructureNearbyView.as_view(), name='structure-nearby'),
    path('carte/structures/<uuid:pk>/', views.HealthStructureDetailView.as_view(), name='structure-detail'),
]

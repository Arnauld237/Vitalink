from django.urls import path
from . import views

urlpatterns = [
    path('teleconsultation/sessions/', views.ConsultationSessionListCreateView.as_view(), name='session-list'),
    path('teleconsultation/sessions/<uuid:pk>/', views.ConsultationSessionDetailView.as_view(), name='session-detail'),
]

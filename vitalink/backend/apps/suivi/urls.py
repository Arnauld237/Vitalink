from django.urls import path
from . import views

urlpatterns = [
    path('suivi/medications/', views.MedicationListCreateView.as_view(), name='medication-list'),
    path('suivi/medications/today/', views.MedicationTodayView.as_view(), name='medication-today'),
    path('suivi/medications/<uuid:pk>/', views.MedicationDetailView.as_view(), name='medication-detail'),
    path('suivi/vitals/', views.VitalSignListCreateView.as_view(), name='vital-list'),
    path('suivi/vitals/last/<str:type_mesure>/', views.VitalSignLastView.as_view(), name='vital-last'),
    path('suivi/appointments/', views.AppointmentListCreateView.as_view(), name='appointment-list'),
    path('suivi/appointments/<uuid:pk>/', views.AppointmentDetailView.as_view(), name='appointment-detail'),
]

from django.urls import path
from . import views

urlpatterns = [
    path('prevention/alerts/', views.EpidemicAlertListView.as_view(), name='alert-list'),
    path('prevention/vaccinations/', views.VaccinationRecordListCreateView.as_view(), name='vaccination-list'),
    path('prevention/vaccinations/<uuid:pk>/', views.VaccinationRecordDetailView.as_view(), name='vaccination-detail'),
    path('prevention/tips/', views.PreventionTipListView.as_view(), name='tip-list'),
]

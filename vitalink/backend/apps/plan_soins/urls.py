from django.urls import path
from . import views

urlpatterns = [
    path('plans-de-soins/', views.CarePlanListCreateView.as_view(), name='careplan-list'),
    path('plans-de-soins/<uuid:pk>/', views.CarePlanDetailView.as_view(), name='careplan-detail'),
    path('plans-de-soins/<uuid:care_plan_pk>/medications/',
         views.PrescribedMedicationCreateView.as_view(), name='careplan-medication-add'),
]

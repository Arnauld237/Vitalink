from django.urls import path
from . import views

urlpatterns = [
    path('triage/analyse/', views.TriageAnalyseView.as_view(), name='triage-analyse'),
    path('triage/history/', views.TriageHistoryView.as_view(), name='triage-history'),
    path('triage/last/', views.TriageLastResultView.as_view(), name='triage-last'),
]

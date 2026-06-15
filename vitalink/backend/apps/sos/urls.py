from django.urls import path
from . import views

urlpatterns = [
    # Alertes
    path('sos/alerts/', views.SOSAlertListCreateView.as_view(), name='sos-alert-list'),
    path('sos/alerts/nearby/', views.SOSAlertNearbyView.as_view(), name='sos-alert-nearby'),
    path('sos/alerts/<uuid:pk>/', views.SOSAlertDetailView.as_view(), name='sos-alert-detail'),
    path('sos/alerts/<uuid:pk>/accept/', views.SOSAlertAcceptView.as_view(), name='sos-alert-accept'),
    path('sos/alerts/<uuid:pk>/respond/', views.SOSAlertRespondView.as_view(), name='sos-alert-respond'),
    path('sos/alerts/<uuid:pk>/notify/', views.SOSAlertNotifyView.as_view(), name='sos-alert-notify'),
    
    # Présence
    path('sos/presence/', views.SOSPresenceView.as_view(), name='sos-presence'),
    path('sos/presence/nearby/', views.SOSPresenceNearbyView.as_view(), name='sos-presence-nearby'),
    
    # SMS
    path('sos/send-sms/', views.SOSSendSMSView.as_view(), name='sos-send-sms'),
]

from django.utils import timezone
from rest_framework import generics, permissions
from rest_framework.response import Response

from apps.sos.models import SOSAlert
from apps.triage.models import TriageResult
from apps.suivi.models import VitalSign, MedicalAppointment


class DashboardStatsView(generics.GenericAPIView):
    """Vue agrégée pour le tableau de bord santé publique."""
    permission_classes = [permissions.IsAuthenticated]

    def get(self, request):
        today = timezone.now()
        first_of_month = today.replace(day=1, hour=0, minute=0, second=0)

        # Statistiques utilisateur
        user = request.user

        # Comptages
        consultations_count = MedicalAppointment.objects.filter(
            user=user, created_at__gte=first_of_month
        ).count()

        sos_alerts_count = SOSAlert.objects.filter(
            patient=user, declenche_a__gte=first_of_month
        ).count()

        triage_count = TriageResult.objects.filter(
            user=user, created_at__gte=first_of_month
        ).count()

        upcoming_appointments = MedicalAppointment.objects.filter(
            user=user, date_rendez_vous__gte=today, est_termine=False
        ).count()

        # Dernières mesures
        latest_vitals = {}
        for vtype in ['glycemie', 'tension', 'poids', 'temperature']:
            v = VitalSign.objects.filter(
                user=user, type_mesure=vtype
            ).first()
            if v:
                latest_vitals[vtype] = {
                    'valeur': v.valeur,
                    'unite': v.unite,
                    'date_prise': v.date_prise,
                }

        return Response({
            'utilisateurs_actifs': 1,  # Sera agrégé pour les admins
            'consultations_mois': consultations_count,
            'alertes_sos_mois': sos_alerts_count,
            'triages_mois': triage_count,
            'rdv_a_venir': upcoming_appointments,
            'dernieres_mesures': latest_vitals,
        })

import uuid
from django.db import models
from django.conf import settings
from django.utils.translation import gettext_lazy as _


class SOSAlert(models.Model):
    """Alerte SOS déclenchée par un patient."""
    
    STATUS_CHOICES = [
        ('actif', _('Actif')),
        ('pris_en_charge', _('Pris en charge')),
        ('resolu', _('Résolu')),
        ('annule', _('Annulé')),
    ]
    
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    patient = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='sos_alerts',
    )
    patient_prenom = models.CharField(_("Prénom du patient"), max_length=100)
    patient_groupe_sanguin = models.CharField(_("Groupe sanguin"), max_length=3, blank=True, default='O+')
    patient_allergies = models.JSONField(_("Allergies"), default=list, blank=True)
    patient_traitements = models.JSONField(_("Traitements"), default=list, blank=True)
    
    latitude = models.FloatField()
    longitude = models.FloatField()
    geohash = models.CharField(max_length=20, db_index=True)
    rayon = models.IntegerField(_("Rayon d'alerte (m)"), default=50)
    
    statut = models.CharField(_("Statut"), max_length=20, choices=STATUS_CHOICES, default='actif')
    declenche_a = models.DateTimeField(auto_now_add=True)
    pris_en_charge_a = models.DateTimeField(null=True, blank=True)
    pris_en_charge_par = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.SET_NULL,
        null=True, blank=True,
        related_name='sos_prises_en_charge',
    )
    repondants = models.JSONField(_("Répondants"), default=list, blank=True)
    pass_qr_code_data = models.TextField(blank=True, null=True)

    class Meta:
        verbose_name = _("Alerte SOS")
        verbose_name_plural = _("Alertes SOS")
        ordering = ['-declenche_a']
        indexes = [
            models.Index(fields=['statut', 'geohash']),
        ]

    def __str__(self):
        return f"SOS {self.patient_prenom} - {self.get_statut_display()} ({self.declenche_a})"


class UserPresence(models.Model):
    """Présence en temps réel d'un utilisateur."""
    
    user = models.OneToOneField(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='presence',
    )
    latitude = models.FloatField()
    longitude = models.FloatField()
    geohash = models.CharField(max_length=20, db_index=True)
    derniere_maj = models.DateTimeField(auto_now=True)
    est_disponible = models.BooleanField(_("Disponible pour aider"), default=True)
    ROLE_SANTE_CHOICES = [
        ('patient', _('Patient')),
        ('agent_sante', _('Agent de santé')),
        ('secouriste', _('Secouriste')),
    ]
    role_sante = models.CharField(_("Rôle santé"), max_length=20, choices=ROLE_SANTE_CHOICES, default='patient')

    class Meta:
        verbose_name = _("Présence utilisateur")
        verbose_name_plural = _("Présences utilisateurs")
        indexes = [
            models.Index(fields=['geohash', 'est_disponible']),
        ]

    def __str__(self):
        return f"{self.user} - {self.role_sante}"

import uuid
from django.db import models
from django.conf import settings
from django.utils.translation import gettext_lazy as _


class TriageResult(models.Model):
    """Résultat de triage médical IA."""
    
    NIVEAU_CHOICES = [
        ('benin', _('Bénin')),
        ('modere', _('Modéré')),
        ('urgent', _('Urgent')),
    ]
    
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    user = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='triage_results',
    )
    symptomes = models.TextField(_("Symptômes décrits"))
    niveau = models.CharField(_("Niveau d'urgence"), max_length=10, choices=NIVEAU_CHOICES)
    resume = models.TextField(_("Résumé de l'évaluation"))
    conseils_immediats = models.JSONField(_("Conseils immédiats"), default=list, blank=True)
    facteurs_risque = models.JSONField(_("Facteurs de risque"), default=list, blank=True)
    profil_patient = models.JSONField(_("Profil patient au moment du triage"), default=dict, blank=True)
    mode_saisie = models.CharField(_("Mode de saisie"), max_length=20, default='texte')
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        verbose_name = _("Résultat de triage")
        verbose_name_plural = _("Résultats de triage")
        ordering = ['-created_at']

    def __str__(self):
        return f"Triage {self.niveau} - {self.created_at}"

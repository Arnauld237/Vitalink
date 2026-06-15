import uuid
from django.db import models
from django.conf import settings


class CarePlan(models.Model):
    """Plan de soins médical."""
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    user = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.CASCADE,
        related_name='care_plans',
    )
    motif = models.TextField(help_text="Motif de la consultation")
    diagnostic = models.TextField(help_text="Diagnostic provisoire ou confirmé")
    conseils = models.TextField(blank=True, default='', help_text="Conseils hygiéno-diététiques")
    medecin = models.CharField(max_length=200)
    specialite_medecin = models.CharField(max_length=200, blank=True, default='')
    date_consultation = models.DateField()
    prochain_rdv = models.DateTimeField(null=True, blank=True)
    lieu_rdv = models.CharField(max_length=300, blank=True, default='')
    signaux_alarme = models.TextField(blank=True, default='')
    actif = models.BooleanField(default=True)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        verbose_name = 'Plan de soins'
        verbose_name_plural = 'Plans de soins'
        ordering = ['-date_consultation']

    def __str__(self):
        return f"Plan de soins - {self.medecin} ({self.date_consultation})"


class PrescribedMedication(models.Model):
    """Médicament prescrit dans un plan de soins."""
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    care_plan = models.ForeignKey(
        CarePlan, on_delete=models.CASCADE,
        related_name='medications',
    )
    nom = models.CharField(max_length=200)
    dosage = models.CharField(max_length=100)
    frequence = models.CharField(max_length=200)
    duree = models.CharField(max_length=100, help_text="Ex: 7 jours")
    ordre = models.IntegerField(default=0)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        verbose_name = 'Médicament prescrit'
        verbose_name_plural = 'Médicaments prescrits'
        ordering = ['ordre', 'nom']

    def __str__(self):
        return f"{self.nom} ({self.dosage})"
